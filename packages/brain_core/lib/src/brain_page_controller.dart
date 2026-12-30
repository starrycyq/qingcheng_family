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

  /// 短期记忆：最近对话消息（UI 可见）
  final List<QBrainChatMessage> _messages = [];

  /// 长期记忆：AI 维护的用户画像（偏好/目标/持续情况，不进 UI）
  String _userProfile = '';

  /// 短期记忆压缩摘要（旧消息压缩结果，不进 UI）
  String _conversationSummary = '';

  /// 是否正在思考
  bool _isThinking = false;

  /// IPC 客户端
  late final IpcClient _ipcClient;

  /// SharedPreferences key
  String get _storageKey => '${brainConfig.appId}_brain_messages';
  String get _profileKey => '${brainConfig.appId}_brain_user_profile';
  String get _summaryKey => '${brainConfig.appId}_brain_summary';

  /// token 预算（短期记忆上限）
  static const _tokenBudget = 6000;
  static const _compressThreshold = 4500;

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

  /// 从 SharedPreferences 加载历史消息 + 长期记忆 + 摘要
  Future<void> _loadHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _userProfile = prefs.getString(_profileKey) ?? '';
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

  /// 保存历史消息 + 长期记忆 + 摘要到 SharedPreferences
  Future<void> _saveHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_profileKey, _userProfile);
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

  /// AI 主动记忆：让 AI 更新用户画像（长期记忆）
  ///
  /// 每次 ask 后调用——AI 根据本次对话更新用户画像
  /// （偏好/健康目标/持续情况），保持对用户情况的持续记忆。
  Future<void> _updateUserProfile(String userMsg, String aiReply) async {
    final buf = StringBuffer();
    if (_userProfile.isNotEmpty) buf.write('当前用户画像：\n$_userProfile\n\n');
    buf.write('用户刚说：$userMsg\n');
    buf.write('AI回复摘要：${aiReply.substring(0, aiReply.length > 300 ? 300 : aiReply.length)}\n');
    buf.write('\n请更新用户画像（只保留稳定的偏好/目标/持续情况，忽略一次性话题）。只输出更新后的画像：');

    try {
      final resp = await _ipcClient.call(
        'brain',
        'update_profile',
        params: {
          'context': buf.toString(),
          'app_id': _brainConfig.packageName,
        },
        timeout: const Duration(seconds: 15),
      );
      if (resp.success && resp.data is Map) {
        final profile = (resp.data['profile'] as String?)?.trim() ?? '';
        if (profile.isNotEmpty) {
          _userProfile = profile;
          await _saveHistory();
          debugPrint('[BrainPageController] 用户画像已更新（${profile.length} 字）');
        }
      }
    } catch (e) {
      debugPrint('[BrainPageController] 更新画像失败: $e');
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
          'user_profile': _userProfile,
          'conversation_summary': _conversationSummary,
        },
        timeout: const Duration(seconds: 30),
      );
      debugPrint('[BrainPageController] IPC 返回: success=${ipcResponse.success}');

      if (ipcResponse.success && ipcResponse.data is Map) {
        response = ipcResponse.data['answer'] as String? ?? 'AI 返回了空结果';
        response = await _executeLocalCapabilities(response, state);
        // AI 主动记忆：根据本次对话更新用户画像
        await _updateUserProfile(msg, response);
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
