import 'package:flutter/material.dart';
import 'package:ai_sdk/ai_sdk.dart';
import 'package:capability/capability.dart';
import 'package:ipc/ipc.dart';
import 'package:flutter/foundation.dart';
import '../config/brain_config_file.dart';
import '../database/database_service.dart';

class BrainState extends ChangeNotifier {
  final QingChengAI ai;
  final CapabilityRegistry registry;
  final DatabaseService _db = DatabaseService.instance;

  QingChengAI get _ai => ai;
  CapabilityRegistry get _registry => registry;

  final List<AiMessage> _messages = [];
  List<AiMessage> get messages => List.unmodifiable(_messages);

  bool _isGenerating = false;
  bool get isGenerating => _isGenerating;

  AiConfig? _currentConfig;
  AiConfig? get currentConfig => _currentConfig;

  final Map<String, AiConfig> _savedConfigs = {};
  Map<String, AiConfig> get savedConfigs => Map.unmodifiable(_savedConfigs);

  String? _currentSessionId;
  String? get currentSessionId => _currentSessionId;

  List<CapabilityIdentifier> get capabilities => registry.allIdentifiers;

  List<Map<String, dynamic>> _sessions = [];
  List<Map<String, dynamic>> get sessions => List.unmodifiable(_sessions);

  BrainState(this.ai, this.registry);

  Future<void> initialize() async {
    await _db.initialize();
    // 配置从文件读取（agent 交付的 ai_config.json），不再回退数据库
    final fileConfig = await BrainConfigFile.load();
    if (fileConfig != null) {
      _currentConfig = fileConfig;
      _savedConfigs[fileConfig.provider.displayName] = fileConfig;
    }
    _refreshSessions();
  }

  Future<void> setConfig(AiConfig config) async {
    _currentConfig = config;
    _savedConfigs[config.provider.displayName] = config;
    // 持久化到文件（重启后不丢）
    await BrainConfigFile.save(config);
    notifyListeners();
  }

  Future<void> createNewSession({String title = '新对话'}) async {
    if (_currentConfig == null) return;

    final session = await _db.createSession(
      config: _currentConfig!,
      title: title,
      systemPrompt: _currentConfig!.systemPrompt,
    );

    _currentSessionId = session['id'] as String;
    _messages.clear();
    await _refreshSessions();

    // 如果有系统提示词，添加为第一条消息
    if (_currentConfig!.systemPrompt != null &&
        _currentConfig!.systemPrompt!.isNotEmpty) {
      _messages.add(
        AiMessage(
          role: AiRole.system,
          content: _currentConfig!.systemPrompt!,
          timestamp: DateTime.now(),
        ),
      );
    }

    notifyListeners();
  }

  Future<void> loadSession(String sessionId) async {
    final messages = await _db.loadMessages(sessionId);
    _messages.clear();
    _messages.addAll(messages);
    _currentSessionId = sessionId;
    _refreshSessions();
    notifyListeners();
  }

  Future<void> _refreshSessions() async {
    try {
      _sessions = await _db.getSessions();
    } catch (e) {
      debugPrint('[BrainState] 刷新会话列表失败: $e');
    }
  }

  Future<void> renameSession(String sessionId, String newTitle) async {
    await _db.updateSessionTitle(sessionId, newTitle);
    await _refreshSessions();
    notifyListeners();
  }

  Future<void> deleteSession(String sessionId) async {
    await _db.deleteSession(sessionId);
    // 如果删除的是当前会话，切换到最新会话或清空
    if (_currentSessionId == sessionId) {
      await _refreshSessions();
      if (_sessions.isNotEmpty) {
        await loadSession(_sessions.first['id'] as String);
      } else {
        _currentSessionId = null;
        _messages.clear();
        notifyListeners();
      }
    } else {
      await _refreshSessions();
      notifyListeners();
    }
  }

  Future<void> sendMessage(String content) async {
    if (_currentConfig == null || _isGenerating) return;

    // 如果没有活跃会话，自动创建
    if (_currentSessionId == null) {
      await createNewSession();
    }

    _isGenerating = true;
    notifyListeners();

    final userMessage = AiMessage(
      role: AiRole.user,
      content: content,
      timestamp: DateTime.now(),
    );
    _messages.add(userMessage);
    await _db.saveMessage(_currentSessionId!, userMessage);

    // 在添加占位符前截取历史消息快照，避免 sublist 拷贝
    final history = List<AiMessage>.from(_messages);

    final placeholder = AiMessage(
      role: AiRole.assistant,
      content: '',
      timestamp: DateTime.now(),
      isStreaming: true,
    );
    _messages.add(placeholder);
    notifyListeners();

    try {
      // 注入发现的应用能力到 system prompt（让 AI 知道能调用谁）
      final discovery = IpcDiscovery(appId: 'brain', packageName: 'com.qingcheng.brain');
      final apps = await discovery.discoverAll();
      final capPrompt = await discovery.generateCapabilityPrompt();
      if (capPrompt != '暂无可用能力。' && _currentConfig!.systemPrompt != null) {
        _currentConfig = _currentConfig!.copyWith(
          systemPrompt: '${_currentConfig!.systemPrompt}\n\n$capPrompt',
        );
      } else if (capPrompt != '暂无可用能力。') {
        _currentConfig = _currentConfig!.copyWith(systemPrompt: capPrompt);
      }

      String fullResponse = '';
      final stream = _ai.chatStream(_currentConfig!, history);

      await for (final chunk in stream) {
        fullResponse += chunk.content;
        _messages[_messages.length - 1] = _messages.last.copyWith(
          content: fullResponse,
        );
        notifyListeners();
      }

      final parsedCapabilities = ParsedCapability.parseAll(fullResponse);
      if (parsedCapabilities.isNotEmpty) {
        for (final cap in parsedCapabilities) {
          try {
            final id = CapabilityIdentifier(
              app: cap.app,
              action: cap.action,
              description: '',
            );
            final result = await _registry.invokeCapability(
              id,
              cap.params ?? {},
            );
            fullResponse +=
                '\n\n[$cap] 结果: ${result.data ?? result.error ?? "已执行"}';
          } catch (e) {
            fullResponse += '\n\n[$cap] 执行失败: $e';
          }
        }
        _messages[_messages.length - 1] = _messages.last.copyWith(
          content: fullResponse,
        );
      }

      final finalMessage = _messages.last.copyWith(isStreaming: false);
      _messages[_messages.length - 1] = finalMessage;
      await _db.saveMessage(_currentSessionId!, finalMessage);

      // 更新会话标题（如果是第一条用户消息）
      if (_messages.where((m) => m.role == AiRole.user).length == 1) {
        final title = content.length > 20
            ? '${content.substring(0, 20)}...'
            : content;
        await _db.updateSessionTitle(_currentSessionId!, title);
      }
    } catch (e) {
      final errorMessage = _messages.last.copyWith(
        content: '出错了: $e',
        isStreaming: false,
      );
      _messages[_messages.length - 1] = errorMessage;
      await _db.saveMessage(_currentSessionId!, errorMessage);
    }

    _isGenerating = false;
    notifyListeners();
  }

  Future<void> sendMessageWithLoop(String content) async {
    if (_currentConfig == null || _isGenerating) return;

    if (_currentSessionId == null) {
      await createNewSession();
    }

    _isGenerating = true;
    notifyListeners();

    final userMessage = AiMessage(
      role: AiRole.user,
      content: content,
      timestamp: DateTime.now(),
    );
    _messages.add(userMessage);
    await _db.saveMessage(_currentSessionId!, userMessage);
    notifyListeners();

    // 在添加占位符前截取历史消息快照
    final history = List<AiMessage>.from(_messages);

    try {
      final loop = _ai.createExecutionLoop(
        config: _currentConfig!,
        onCapabilityCall: (cap) async {
          final id = CapabilityIdentifier(
            app: cap.app,
            action: cap.action,
            description: '',
          );
          final result = await _registry.invokeCapability(id, cap.params ?? {});
          return result.data?.toString() ?? result.error ?? '已执行';
        },
      );

      final result = await loop.execute(content, history: history);

      final assistantMessage = AiMessage(
        role: AiRole.assistant,
        content: result.userOutput,
        timestamp: DateTime.now(),
      );
      _messages.add(assistantMessage);
      await _db.saveMessage(_currentSessionId!, assistantMessage);
    } catch (e) {
      final errorMessage = AiMessage(
        role: AiRole.assistant,
        content: '执行闭环出错: $e',
        timestamp: DateTime.now(),
      );
      _messages.add(errorMessage);
      await _db.saveMessage(_currentSessionId!, errorMessage);
    }

    _isGenerating = false;
    notifyListeners();
  }

  void clearChat() {
    _messages.clear();
    _currentSessionId = null;
    notifyListeners();
  }

  void stopGenerating() {
    _isGenerating = false;
    _ai
        .getProvider(_currentConfig?.provider ?? AiProviderType.deepseek)
        .cancel();
    notifyListeners();
  }

  @override
  void dispose() {
    // 注意: DatabaseService 是单例,不应在此 dispose
    // 单例的生命周期由应用管理,而非单个使用者
    super.dispose();
  }
}
