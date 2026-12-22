import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../config/prompts.dart';
import '../models/generation_state.dart';
import '../models/business_error.dart';
import '../models/history_item.dart';
import '../services/llm_service.dart';
import '../services/history_service.dart';

class BusinessProvider extends ChangeNotifier {
  LLMService? _llmService;
  String _apiKey = '';
  String _baseUrl = 'https://api.deepseek.com/v1'; // 默认 DeepSeek
  String _modelName = 'deepseek-chat';
  bool _useDemoMode = true;

  // 流程状态
  FlowStep _currentStep = FlowStep.communicator;
  GenerationStatus _status = GenerationStatus.idle;
  MasterMode _currentMode = MasterMode.all.first;
  String _errorMessage = '';

  // 各步骤的内容
  final List<Map<String, String>> _communicatorMessages = []; // 沟通师对话（user + assistant）
  String _communicatorOutput = ''; // 沟通师最终总结
  List<Map<String, String>> _masterMessages = []; // 大师完整消息历史
  String _masterOutput = ''; // 大师生成的内容
  List<Map<String, String>> _editorMessages = []; // 精修师完整消息历史
  String _editorOutput = ''; // 精修后的内容

  // Getters
  FlowStep get currentStep => _currentStep;
  GenerationStatus get status => _status;
  MasterMode get currentMode => _currentMode;
  String get errorMessage => _errorMessage;
  bool get useDemoMode => _useDemoMode;
  bool get isGenerating => _status == GenerationStatus.generating;
  String get apiKey => _apiKey;
  String get baseUrl => _baseUrl;
  String get modelName => _modelName;

  List<Map<String, String>> get communicatorMessages => List.unmodifiable(_communicatorMessages);
  String get communicatorOutput => _communicatorOutput;
  String get masterOutput => _masterOutput;
  String get editorOutput => _editorOutput;

  /// 当前应该展示的内容
  String get currentOutput {
    switch (_currentStep) {
      case FlowStep.communicator:
        return _communicatorOutput;
      case FlowStep.master:
        return _masterOutput;
      case FlowStep.editor:
        return _editorOutput;
    }
  }

  /// 是否可以进入下一步
  bool get canProceed {
    switch (_currentStep) {
      case FlowStep.communicator:
        return _communicatorOutput.isNotEmpty && !isGenerating;
      case FlowStep.master:
        return _masterOutput.isNotEmpty && !isGenerating;
      case FlowStep.editor:
        return false; // 最后一步
    }
  }

  /// 获取步骤标题
  String get stepTitle {
    switch (_currentStep) {
      case FlowStep.communicator:
        return '沟通师 - 梳理需求';
      case FlowStep.master:
        return '${_currentMode.name} - 疯狂输出';
      case FlowStep.editor:
        return '精修师 - 打磨文案';
    }
  }

  /// 初始化设置
  Future<void> initializeSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _apiKey = prefs.getString('api_key') ?? '';
      _baseUrl = prefs.getString('base_url') ?? 'https://api.deepseek.com/v1';
      _modelName = prefs.getString('model_name') ?? 'deepseek-chat';
      _useDemoMode = _apiKey.isEmpty;

      if (!_useDemoMode) {
        _llmService = LLMService(
          apiKey: _apiKey,
          baseUrl: _baseUrl,
          model: _modelName,
        );
      }

      notifyListeners();
    } catch (e) {
      _useDemoMode = true;
      notifyListeners();
    }
  }

  /// 保存设置
  Future<void> saveSettings({
    required String apiKey,
    required String baseUrl,
    required String modelName,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('api_key', apiKey);
    await prefs.setString('base_url', baseUrl);
    await prefs.setString('model_name', modelName);

    _apiKey = apiKey;
    _baseUrl = baseUrl;
    _modelName = modelName;
    _useDemoMode = apiKey.isEmpty;

    if (!_useDemoMode) {
      _llmService = LLMService(
        apiKey: _apiKey,
        baseUrl: _baseUrl,
        model: _modelName,
      );
    }

    notifyListeners();
  }

  /// 测试 API 连通性
  Future<ConnectivityResult> testConnectivity() async {
    if (_useDemoMode || _llmService == null) {
      return const ConnectivityResult(
        success: false,
        message: '未配置 API Key',
        model: '',
      );
    }
    return _llmService!.testConnectivity();
  }

  /// 设置大师模式
  void setMode(MasterMode mode) {
    _currentMode = mode;
    notifyListeners();
  }

  /// ==================== 流程控制 ====================

  /// 开始创作 - 进入第一步（沟通师）
  void startFlow() {
    _currentStep = FlowStep.communicator;
    _status = GenerationStatus.idle;
    _errorMessage = '';
    _communicatorMessages.clear();
    _communicatorOutput = '';
    _masterMessages.clear();
    _masterOutput = '';
    _editorMessages.clear();
    _editorOutput = '';
    notifyListeners();
  }

  /// 确认当前步骤，进入下一步
  void confirmAndNext() {
    if (!canProceed) return;

    switch (_currentStep) {
      case FlowStep.communicator:
        _currentStep = FlowStep.master;
        _status = GenerationStatus.idle;
        break;
      case FlowStep.master:
        _currentStep = FlowStep.editor;
        _status = GenerationStatus.idle;
        break;
      case FlowStep.editor:
        break;
    }
    _errorMessage = '';
    notifyListeners();
  }

  /// 返回上一步
  void goBack() {
    switch (_currentStep) {
      case FlowStep.communicator:
        break; // 第一步不能返回
      case FlowStep.master:
        _currentStep = FlowStep.communicator;
        _masterOutput = '';
        _status = GenerationStatus.idle;
        break;
      case FlowStep.editor:
        _currentStep = FlowStep.master;
        _editorOutput = '';
        _status = GenerationStatus.idle;
        break;
    }
    _errorMessage = '';
    notifyListeners();
  }

  /// ==================== 沟通师 ====================

  /// 沟通师对话
  Future<void> communicatorChat(String userMessage) async {
    if (userMessage.trim().isEmpty) return;

    _communicatorMessages.add({'role': 'user', 'content': userMessage});
    _status = GenerationStatus.generating;
    _errorMessage = '';
    _communicatorOutput = '';
    notifyListeners();

    try {
      if (_useDemoMode || _llmService == null) {
        await _simulateCommunicatorChat();
      } else {
        await _realCommunicatorChat();
      }
    } on BusinessError catch (e) {
      _handleError(e);
    } catch (e) {
      _handleError(BusinessError.fromException(
        e is Exception ? e : Exception(e.toString()),
      ));
    }
  }

  Future<void> _simulateCommunicatorChat() async {
    final responses = [
      '你好呀！我是沟通师～\n\n让我帮你梳理一下思路。\n\n你说的这个话题，我觉得可以从几个角度来看：\n\n1. **核心卖点是什么？** 你最想让用户记住的一件事是什么？\n2. **目标用户是谁？** 他们最关心什么？\n3. **你希望用户看完有什么感觉？**\n\n你先想想这几个问题，想好了我们就可以请大师来创作了！',
      '嗯，我理解了！\n\n根据你刚才说的，我觉得核心是这样的：\n\n- **关键词：** 创新、突破、改变\n- **情感基调：** 自信但不傲慢\n- **目标：** 让人想说"这东西有点意思"\n\n如果你觉得没问题，点击"确认进入下一步"，我们就请大师来帮你创作！',
    ];
    final response = responses[_communicatorMessages.length % responses.length];

    for (int i = 0; i < response.length; i++) {
      await Future.delayed(const Duration(milliseconds: 15));
      _communicatorOutput = response.substring(0, i + 1);
      notifyListeners();
    }

    _communicatorMessages.add({'role': 'assistant', 'content': response});
    _status = GenerationStatus.done;
    notifyListeners();
  }

  Future<void> _realCommunicatorChat() async {
    if (_llmService == null) return;

    final communicatorSequence = PromptConfig.communicatorSequence;
    final messages = [
      ...communicatorSequence,
      ..._communicatorMessages,
    ];

    _communicatorOutput = '';
    await for (final chunk in _llmService!.chatStream(messages: messages)) {
      _communicatorOutput += chunk;
      notifyListeners();
    }

    _communicatorMessages.add({'role': 'assistant', 'content': _communicatorOutput});
    _status = GenerationStatus.done;
    notifyListeners();
  }

  /// ==================== 大师 ====================

  /// 大师生成
  Future<void> masterGenerate() async {
    _status = GenerationStatus.generating;
    _errorMessage = '';
    _masterOutput = '';
    notifyListeners();

    try {
      if (_useDemoMode || _llmService == null) {
        await _simulateMasterGenerate();
      } else {
        await _realMasterGenerate();
      }
    } on BusinessError catch (e) {
      _handleError(e);
    } catch (e) {
      _handleError(BusinessError.fromException(
        e is Exception ? e : Exception(e.toString()),
      ));
    }
  }

  Future<void> _simulateMasterGenerate() async {
    final content = _getDemoContent();
    for (int i = 0; i < content.length; i++) {
      await Future.delayed(const Duration(milliseconds: 15));
      _masterOutput = content.substring(0, i + 1);
      notifyListeners();
    }
    _status = GenerationStatus.done;
    notifyListeners();
  }

  Future<void> _realMasterGenerate() async {
    if (_llmService == null) return;

    final prebootSequence = PromptConfig.getPrebootSequence(_currentMode.id);

    // 构建完整消息：预启动序列 + 用户需求总结
    final messages = <Map<String, String>>[
      ...prebootSequence,
      {
        'role': 'user',
        'content': PromptConfig.generateFinalPrompt(_communicatorOutput, _currentMode.id),
      },
    ];

    _masterOutput = '';
    await for (final chunk in _llmService!.chatStream(messages: messages)) {
      _masterOutput += chunk;
      notifyListeners();
    }

    _masterMessages = messages;
    _masterMessages.add({'role': 'assistant', 'content': _masterOutput});
    _status = GenerationStatus.done;

    // 保存到历史记录
    await _saveToHistory(_masterOutput);

    notifyListeners();
  }

  /// ==================== 精修师 ====================

  /// 精修文案
  Future<void> editorRefine() async {
    if (_masterOutput.isEmpty) return;

    _status = GenerationStatus.generating;
    _errorMessage = '';
    _editorOutput = '';
    notifyListeners();

    try {
      if (_useDemoMode || _llmService == null) {
        await _simulateEditorRefine();
      } else {
        await _realEditorRefine();
      }
    } on BusinessError catch (e) {
      _handleError(e);
    } catch (e) {
      _handleError(BusinessError.fromException(
        e is Exception ? e : Exception(e.toString()),
      ));
    }
  }

  Future<void> _simulateEditorRefine() async {
    final content = '【精修后】\n\n$_masterOutput\n\n---\n\n【精修要点】\n1. 优化了标题的冲击力\n2. 增强了段落间的节奏感\n3. 强化了结尾的号召力\n4. 删除了冗余表达';
    for (int i = 0; i < content.length; i++) {
      await Future.delayed(const Duration(milliseconds: 15));
      _editorOutput = content.substring(0, i + 1);
      notifyListeners();
    }
    _status = GenerationStatus.done;
    notifyListeners();
  }

  Future<void> _realEditorRefine() async {
    if (_llmService == null) return;

    final editorSequence = PromptConfig.editorSequence;
    final editorPrompt = PromptConfig.generateEditorPrompt(_masterOutput);

    final messages = <Map<String, String>>[
      ...editorSequence,
      {'role': 'user', 'content': editorPrompt},
    ];

    _editorOutput = '';
    await for (final chunk in _llmService!.chatStream(messages: messages)) {
      _editorOutput += chunk;
      notifyListeners();
    }

    _editorMessages = messages;
    _editorMessages.add({'role': 'assistant', 'content': _editorOutput});
    _status = GenerationStatus.done;
    notifyListeners();
  }

  /// ==================== 工具方法 ====================

  void _handleError(BusinessError error) {
    final buffer = StringBuffer(error.message);
    switch (error.type) {
      case BusinessErrorType.authentication:
        buffer.write('\n\n请检查 API Key 是否正确');
        break;
      case BusinessErrorType.network:
        buffer.write('\n\n请检查网络连接');
        break;
      case BusinessErrorType.timeout:
        buffer.write('\n\n请稍后再试');
        break;
      case BusinessErrorType.rateLimit:
        buffer.write('\n\n请等待一段时间后再试');
        break;
      default:
        buffer.write('\n\n请重试或切换到演示模式');
        break;
    }
    _errorMessage = buffer.toString();
    _status = GenerationStatus.error;
    notifyListeners();
  }

  String _getDemoContent() {
    switch (_currentMode.id) {
      case 'business':
        return '## ${_communicatorOutput.isNotEmpty ? "你的产品" : "话题"}\n\n### 我们不只是在做事，我们是在重新定义这个赛道\n\n---\n\n市场很大，但机会很小。\n\n**但是——** 今天，一切都将改变。\n\n---\n\n### 我们的解决方案\n\n- 独家技术壁垒\n- 10 倍效率提升\n- 降维打击竞品\n\n---\n\n**这不是产品。这是基础设施。**\n\n# 别等被淘汰，现在就加入';
      case 'emotion':
        return '**你有没有过这样的时刻？**\n\n---\n\n你努力了很久，却没有人看见。\n\n**我懂你。**\n\n---\n\n因为你也是我。\n今天，一切都不同了。\n\n---\n\n# 这次，让世界看见你';
      default:
        return '## 创作内容\n\n### 让每一个想法，都有回响\n\n---\n\n在这个喧嚣的世界里，你的声音值得被听见。\n\n- 创造连接\n- 制造共鸣\n- 改变世界\n\n---\n\n# 让世界听见你的声音';
    }
  }

  /// 重置整个流程
  void resetAll() {
    _currentStep = FlowStep.communicator;
    _status = GenerationStatus.idle;
    _errorMessage = '';
    _communicatorMessages.clear();
    _communicatorOutput = '';
    _masterMessages.clear();
    _masterOutput = '';
    _editorMessages.clear();
    _editorOutput = '';
    notifyListeners();
  }

  /// 保存到历史记录
  Future<void> _saveToHistory(String output) async {
    final item = HistoryItem(
      id: const Uuid().v4(),
      topic: _communicatorOutput,
      modeId: _currentMode.id,
      modeName: _currentMode.name,
      output: output,
      createdAt: DateTime.now(),
      wordCount: output.length,
    );
    await HistoryService.saveHistory(item);
  }
}