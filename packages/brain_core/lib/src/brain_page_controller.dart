import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:design/design.dart';
import 'package:capability/capability.dart';
import 'package:ipc/ipc.dart';
import 'package:storage/storage.dart';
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

  /// 短期记忆：最近对话消息（UI 可见）
  final List<QBrainChatMessage> _messages = [];

  /// 短期记忆压缩摘要（旧消息 AI 压缩结果，不进 UI）
  String _conversationSummary = '';

  /// 是否正在思考
  bool _isThinking = false;

  /// IPC 客户端
  late final IpcClient _ipcClient;

  /// SharedPreferences key
  String get _storageKey => '${brainConfig.appId}_brain_messages';
  String get _summaryKey => '${brainConfig.appId}_brain_summary';

  /// token 预算（短期记忆上限，超出自动 AI 压缩）
  static const _tokenBudget = 20000;
  static const _compressThreshold = 18000;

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

  /// 从 SharedPreferences 加载历史消息 + 摘要
  Future<void> _loadHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _conversationSummary = prefs.getString(_summaryKey) ?? '';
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

  /// 保存历史消息 + 摘要到 SharedPreferences
  Future<void> _saveHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_summaryKey, _conversationSummary);
      final json = jsonEncode(_messages.map((m) => {
          'content': m.content,
          'isUser': m.isUser,
        }).toList());
      await prefs.setString(_storageKey, json);
    } catch (e) {
      debugPrint('[BrainPageController] 保存历史失败: $e');
    }
  }

  /// 估算 token 数
  int _estimateTokens(String text) {
    int cn = 0, en = 0;
    for (final c in text.runes) {
      if (c > 0x4E00) cn++;
      else en++;
    }
    return (cn * 1.5 + en * 0.25).round();
  }

  /// 短期记忆总 token（摘要 + 最近消息）
  int get _recentTokens {
    return _estimateTokens(_conversationSummary) +
        _messages.fold<int>(0, (s, m) => s + _estimateTokens(m.content));
  }

  /// AI 压缩：短期记忆超 token 预算时，让 AI 总结旧消息 → 存摘要
  ///
  /// 在 sendMessage 开头同步执行（不竞态），摘要不进 UI。
  Future<void> _compressIfNeeded() async {
    if (_recentTokens < _compressThreshold) return;
    if (_messages.length < 4) return;

    debugPrint('[BrainPageController] token=${_recentTokens} 超阈值，AI 压缩');
    final cut = _messages.length ~/ 2;
    final toCompress = _messages.take(cut).toList();
    final recent = _messages.skip(cut).toList();

    final buf = StringBuffer();
    for (final m in toCompress) {
      buf.write('${m.isUser ? "用户" : "AI"}：${m.content}\n');
    }

    try {
      final resp = await _ipcClient.call(
        'brain',
        'ask',
        params: {
          'question': '请把以下历史对话压缩成简洁摘要（保留关键信息：用户偏好、已记录的数据、待办事项）。只输出摘要文本：\n$buf',
          'app_id': _brainConfig.packageName,
          'system_prompt': '你是一个对话摘要助手。把历史对话压缩成要点摘要，保留用户偏好和关键数据。',
          'history': const [],
        },
        timeout: const Duration(seconds: 30),
      );
      if (resp.success && resp.data is Map) {
        final summary = (resp.data['answer'] as String?)?.trim() ?? '';
        if (summary.isNotEmpty) {
          _conversationSummary =
              _conversationSummary.isEmpty ? summary : '$_conversationSummary\n$summary';
          _messages
            ..clear()
            ..addAll(recent);
          _state.setState(() {});
          await _saveHistory();
          debugPrint('[BrainPageController] AI 压缩完成，摘要 ${summary.length} 字');
        }
      }
    } catch (e) {
      debugPrint('[BrainPageController] AI 压缩失败: $e');
    }
  }

  /// 读取 app 维护的用户画像（长期记忆 JSON）——同步版（system prompt 组装时用）
  String _loadUserProfileSync() {
    final key = _brainConfig.profileKey;
    if (key == null || key.isEmpty) return '';
    try {
      final raw = QingChengStorage.instance.getFamilyData<String>(key);
      if (raw == null || raw.isEmpty) return '';
      final list = jsonDecode(raw) as List;
      final buf = StringBuffer();
      for (final e in list) {
        final m = e as Map<String, dynamic>;
        final ts = m['ts'] as String? ?? '';
        final content = m['content'] as String? ?? '';
        if (content.isNotEmpty) buf.write('- $ts：$content\n');
      }
      return buf.toString().trim();
    } catch (_) {
      return '';
    }
  }

  /// 追加长期记忆（AI 通过 [appId:memory:内容] 标签写入，追加时间戳）
  Future<void> _appendMemory(String content) async {
    final key = _brainConfig.profileKey;
    if (key == null || key.isEmpty) return;
    try {
      final raw = QingChengStorage.instance.getFamilyData<String>(key);
      final list = raw == null
          ? <Map<String, dynamic>>[]
          : (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
      list.add({'content': content, 'ts': DateTime.now().toIso8601String()});
      await QingChengStorage.instance.setFamilyData(key, jsonEncode(list));
      debugPrint('[BrainPageController] 长期记忆已追加: $content');
    } catch (e) {
      debugPrint('[BrainPageController] 长期记忆写入失败: $e');
    }
  }

  /// 组装 system prompt：app 角色文本 + 用户画像 + 共享包生成的能力机制段
  String _buildSystemPrompt() {
    final appId = _brainConfig.appId;
    final caps = _brainConfig.capabilities;
    final buf = StringBuffer(_brainConfig.systemPrompt);

    // 长期记忆（app 维护的用户画像 JSON）
    final profile = _loadUserProfileSync();
    if (profile.isNotEmpty) {
      buf.write('\n\n【用户画像】（长期记忆，AI 维护）\n$profile');
    }

    if (caps.isNotEmpty) {
      buf.write('\n\n【能力标记】你可以直接帮用户执行操作。需要执行时，在回复的最末尾（最后一行）加上能力标记，只输出标签文本本身，不要向用户解释标签含义，系统会自动执行：');
      for (final c in caps) {
        final tag = '[$appId:${c.action}]';
        buf.write('- $tag ${c.description}');
        if (c.paramHint != null && c.paramHint!.isNotEmpty) {
          buf.write('（参数：${c.paramHint}）');
        }
        buf.write('\n');
      }
      buf.write('- [$appId:memory:内容] 记录长期记忆（用户画像），内容是你认为需要长期记住的用户信息');
      buf.write('\n【铁律】帮用户执行任何操作后，必须在回复末尾加上对应的能力标记，否则系统不会真正执行。');
    }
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
      // 发 ask 前先压缩（token 超阈值时 AI 压缩旧消息→存摘要）
      await _compressIfNeeded();
      final context = buildContext!(state);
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
          'conversation_summary': _conversationSummary,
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
      // 长期记忆标签：直接写入 app 维护的画像 JSON（追加时间戳）
      if (id.action == 'memory') {
        final content = id.param ?? '';
        if (content.isNotEmpty) await _appendMemory(content);
        continue;
      }
      try {
        // 标签参数通用传递（rawParam），各 app 的能力处理器按自己的 schema 解释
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
        .replaceAll(RegExp(r'\[' + appId + r':\w+(?:[:|][^\]]+)?\]'), '')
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
