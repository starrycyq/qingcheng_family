import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:design/design.dart';
import 'package:capability/capability.dart';
import 'package:ipc/ipc.dart';
import 'brain_config.dart';

/// BrainPage 全流程装配控制器
///
/// app 的 State 创建一个 controller，controller 持有 State 引用，
/// 负责 IPC 连接、消息历史持久化、能力标签解析执行、QBrainPage 装配。
///
/// app 只需提供 [brainConfig]、[buildContext]、[registerCapabilities]，其余全自动。
class BrainPageController<T extends ChangeNotifier> {
  BrainPageController(this._state);

  /// 持有 State 引用（用于 setState / context / mounted）
  final State<StatefulWidget> _state;

  /// 消息历史（短期记忆——最近对话，UI 可见）
  final List<QBrainChatMessage> _messages = [];

  /// 长期记忆（AI 压缩的摘要——持久化，不进 UI，发 ask 时拼进上下文）
  String _longTermMemory = '';

  /// 是否正在思考
  bool _isThinking = false;

  /// IPC 客户端
  late final IpcClient _ipcClient;

  /// SharedPreferences key
  String get _storageKey => '${brainConfig.appId}_brain_messages';
  String get _longTermKey => '${brainConfig.appId}_brain_longterm';

  /// token 预算（短期记忆上限，超出先 AI 压缩再拼接）
  static const _tokenBudget = 6000; // 约 4000 汉字
  static const _compressThreshold = 4500; // 低于此值不压缩

  /// Brain 配置（由 app 提供）
  BrainConfig get brainConfig => _brainConfig;
  late final BrainConfig _brainConfig;

  /// 构建传给 brain 的 context（由 app 提供）
  Map<String, dynamic> Function(T)? buildContext;

  /// 注册能力（由 app 提供）
  List<CapabilityHandler> Function(T)? registerCapabilities;

  /// app 的 state
  T get appState => _appState!;
  T? _appState;

  /// 初始化（在 State.initState 中调用）
  Future<void> init() async {
    _ipcClient = IpcClient(
      appId: _brainConfig.appId,
      packageName: _brainConfig.packageName,
    );
    await _loadHistory();
  }

  /// 设置 brain 配置（在 init 前调用）
  void configure(BrainConfig config) {
    _brainConfig = config;
  }

  /// 设置 app state（在 init 前调用）
  void setAppState(T state) {
    _appState = state;
  }

  /// 从 SharedPreferences 加载历史消息 + 长期记忆
  Future<void> _loadHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      // 长期记忆（AI 压缩摘要）
      _longTermMemory = prefs.getString(_longTermKey) ?? '';
      // 短期记忆（最近消息）
      final json = prefs.getString(_storageKey);
      if (json != null) {
        final list = jsonDecode(json) as List<dynamic>;
        _messages.addAll(
          list.map((e) => QBrainChatMessage(
            content: e['content'] as String,
            isUser: e['isUser'] as bool,
          )),
        );
      }
    } catch (e) {
      debugPrint('[BrainPageController] 加载历史失败: $e');
    }
    _state.setState(() {});
  }

  /// 保存历史消息 + 长期记忆到 SharedPreferences
  Future<void> _saveHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_longTermKey, _longTermMemory);
      final json = jsonEncode(_messages.map((m) => {
          'content': m.content,
          'isUser': m.isUser,
        }).toList());
      await prefs.setString(_storageKey, json);
    } catch (e) {
      debugPrint('[BrainPageController] 保存历史失败: $e');
    }
  }

  /// 估算 token 数（中文≈1.5 token/字，英文≈0.25 token/字符，近似）
  int _estimateTokens(String text) {
    int cn = 0, en = 0;
    for (final c in text.runes) {
      if (c > 0x4E00) cn++;
      else en++;
    }
    return (cn * 1.5 + en * 0.25).round();
  }

  /// 短期记忆总 token（长期记忆 + 最近消息）
  int get _totalTokens {
    final longTerm = _estimateTokens(_longTermMemory);
    final recent = _messages.fold<int>(0, (s, m) => s + _estimateTokens(m.content));
    return longTerm + recent;
  }

  /// AI 压缩：超出 token 预算时，让 brain 总结旧消息 → 存长期记忆
  ///
  /// 压缩在 sendMessage 开头同步执行（发 ask 前），不竞态。
  /// 压缩后：旧消息清出短期记忆，摘要进长期记忆，UI 不显示摘要。
  Future<void> _compressIfNeeded() async {
    if (_totalTokens < _compressThreshold) return;
    if (_messages.length < 4) return; // 太少不值得压缩

    debugPrint('[BrainPageController] token=${_totalTokens} 超阈值，开始 AI 压缩');
    // 取前一半消息让 AI 总结
    final cut = _messages.length ~/ 2;
    final toCompress = _messages.take(cut).toList();
    final recent = _messages.skip(cut).toList();

    // 拼压缩请求文本
    final buf = StringBuffer();
    for (final m in toCompress) {
      buf.write('${m.isUser ? "用户" : "AI"}：${m.content}\n');
    }
    debugPrint('[BrainPageController] 压缩 ${toCompress.length} 条旧消息');

    // 调 brain 压缩（复用 ask，brain 返回摘要）
    try {
      final resp = await _ipcClient.call(
        'brain',
        'ask',
        params: {
          'question': '请把以下历史对话压缩成简洁的摘要（保留关键信息：用户偏好、已记录的数据、待办事项）。只输出摘要文本：\n$buf',
          'app_id': _brainConfig.packageName,
          'system_prompt': '你是一个对话摘要助手。把历史对话压缩成要点摘要，保留用户偏好和关键数据。',
          'history': const [],
        },
        timeout: const Duration(seconds: 30),
      );
      if (resp.success && resp.data is Map) {
        final summary = (resp.data['answer'] as String?)?.trim() ?? '';
        if (summary.isNotEmpty) {
          // 旧消息出短期记忆，摘要进长期记忆
          _messages
            ..clear()
            ..addAll(recent);
          _longTermMemory = _longTermMemory.isEmpty
            ? '【历史摘要】$summary'
            : '$_longTermMemory\n\n【历史摘要】$summary';
          _state.setState(() {});
          await _saveHistory();
          debugPrint('[BrainPageController] AI 压缩完成，长期记忆 ${_longTermMemory.length} 字');
        }
      }
    } catch (e) {
      debugPrint('[BrainPageController] AI 压缩失败: $e');
    }
  }

  /// 组装 system prompt：app 手写角色文本 + 共享包自动生成的能力机制段
  ///
  /// 机制段（标签说明 + 铁律）由 capabilities 声明自动生成——
  /// 每个 app 不用再手抄样板文字，声明能力即得正确机制。
  String _buildSystemPrompt() {
    final appId = _brainConfig.appId;
    final caps = _brainConfig.capabilities;
    if (caps.isEmpty) return _brainConfig.systemPrompt;
    final buf = StringBuffer(_brainConfig.systemPrompt);
    buf.write('\n\n【能力标记】你可以直接帮用户执行操作。需要执行时，在回复的最末尾（最后一行）加上能力标记，只输出标签文本本身（如 [$appId:${caps.first.action}:参数]），不要向用户解释标签含义，系统会自动执行：');
    for (final c in caps) {
      final tag = '[$appId:${c.action}]';
      buf.write('- $tag ${c.description}');
      if (c.paramHint != null && c.paramHint!.isNotEmpty) {
          buf.write('（参数：${c.paramHint}）');
        }
        buf.write('\n');
      }
      buf.write('【铁律】帮用户执行任何操作后，必须在回复末尾加上对应的能力标记，否则系统不会真正执行。');
      return buf.toString();
  }

  /// 发送消息给 brain
  Future<String> sendMessage(String msg) async {
    final state = appState;
    final userMsg = QBrainChatMessage(content: msg, isUser: true);
    _state.setState(() {
      _messages.add(userMsg);
      _isThinking = true;
    });

    String response;
    try {
      // 发 ask 前先压缩（token 超阈值时 AI 压缩旧消息→存长期记忆）
      await _compressIfNeeded();
      final state = appState;
      final context = buildContext!(state);
      // 共享包统一打包三件套：能力说明 + 对话记忆 + 实时数据 → brain 纯网关转发
      final history = _messages
          .map((m) => {'role': m.isUser ? 'user' : 'assistant', 'content': m.content})
          .toList();
      debugPrint('[BrainPageController] 调用 brain ${_brainConfig.appId}.ask: $msg');
      final ipcResponse = await _ipcClient.call(
        'brain',
        'ask',
        params: {
          'question': msg,
          'app_id': _brainConfig.packageName,
          'context': context,
          'system_prompt': _buildSystemPrompt(),
          'history': history,
          'long_term_memory': _longTermMemory,
        },
        timeout: const Duration(seconds: 30),
      );
      debugPrint('[BrainPageController] IPC 返回: success=${ipcResponse.success}');

      if (ipcResponse.success && ipcResponse.data is Map) {
        response = ipcResponse.data['answer'] as String? ?? 'AI 返回了空结果';
        response = await _executeLocalCapabilities(response, state);
      } else {
        response = ipcResponse.error ?? 'AI 调用失败，请确保已配置 API Key。';
      }
    } catch (e) {
      debugPrint('[BrainPageController] IPC 失败: $e');
      response = 'AI 大脑暂不可用，请打开清诚 AI 应用配置 API Key。';
    }

    _state.setState(() {
      _isThinking = false;
      _messages.add(QBrainChatMessage(content: response, isUser: false));
      _compressIfNeeded();
      _saveHistory();
    });

    return response;
  }

  /// 解析 [app:action:param] 能力标签，本地执行
  ///
  /// 共享包统一处理：每个标签独立提取参数（支持小数），
  /// 执行后把结果从回复里清掉。
  Future<String> _executeLocalCapabilities(String response, T state) async {
    final ids = CapabilityIdentifier.parseAll(response);
    if (ids.isEmpty) return response;

    final registry = CapabilityRegistry.instance;
    final appId = _brainConfig.appId;

    for (final handler in registerCapabilities!(state)) {
      registry.register(handler);
    }

    final executedTags = <String>{};
    for (final id in ids) {
      if (id.app != appId) continue;
      if (executedTags.contains(id.action)) continue; // 同能力多条只执行一次
      executedTags.add(id.action);
      try {
        // 标签参数通用传递（rawParam），各 app 的能力处理器按自己的 schema 解释
        // （health 的 record_water 解析 ml、record_medicine 解析 药名|时间,...）
        final result = await registry.invokeCapability(
          CapabilityIdentifier(app: appId, action: id.action, description: ''),
          {'rawParam': id.param},
        );
        // 执行结果回填（AI 能得知成败，不会谎报）
        if (result.success) {
          debugPrint('[BrainPageController] 能力执行成功 ${id.action}');
        } else {
          debugPrint('[BrainPageController] 能力执行失败 ${id.action}: ${result.error}');
        }
      } catch (e) {
        debugPrint('[BrainPageController] 能力执行异常 ${id.action}: $e');
      }
    }

    // 清理已执行的标签（只清本 app 的，参数段宽松匹配 | , 等特殊字符）
    // 注意：不能用 r'\[${appId}...'——raw string 不支持 ${} 插值
    return response
        .replaceAll(RegExp(r'\[' + appId + r':\w+(?::[^\]]+)?\]'), '')
        .replaceAll(RegExp(r'\[\w+\] 结果:.*'), '')
        .trim();
  }

  /// 构建 QBrainPage
  Widget buildBrainPage(BuildContext context) {
    final theme = QThemeProvider.of(context);
    return Scaffold(
      backgroundColor: theme.backgroundColor,
      body: QBrainPage(
        appTitle: _brainConfig.displayName.isNotEmpty
            ? _brainConfig.displayName
            : 'AI 助手',
        onClose: () => Navigator.of(context).pop(),
        capabilities: _brainConfig.capabilities
            .map((c) => QBrainCapability(
                  name: c.description,
                  description: c.description,
                  icon: c.icon,
                ))
            .toList(),
        chatMessages: _messages,
        onSendMessage: (msg) => sendMessage(msg),
        onCapabilityTap: (cap) => sendMessage(cap.name),
        suggestedActions: _brainConfig.suggestedActions,
        chatPlaceholder: _brainConfig.chatPlaceholder,
        isThinking: _isThinking,
      ),
    );
  }
}
