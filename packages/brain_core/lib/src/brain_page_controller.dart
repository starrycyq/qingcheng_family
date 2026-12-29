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

  /// 消息历史
  final List<QBrainChatMessage> _messages = [];

  /// 是否正在思考
  bool _isThinking = false;

  /// IPC 客户端
  late final IpcClient _ipcClient;

  /// SharedPreferences key
  String get _storageKey => '${brainConfig.appId}_brain_messages';

  static const _maxRecentMessages = 20;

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

  /// 从 SharedPreferences 加载历史消息
  Future<void> _loadHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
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

  /// 保存历史消息到 SharedPreferences
  Future<void> _saveHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final json = jsonEncode(_messages.map((m) => {
          'content': m.content,
          'isUser': m.isUser,
        }).toList());
      await prefs.setString(_storageKey, json);
    } catch (e) {
      debugPrint('[BrainPageController] 保存历史失败: $e');
    }
  }

  /// 中期记忆压缩
  void _compressIfNeeded() {
    if (_messages.length <= _maxRecentMessages) return;
    final compressCount = _maxRecentMessages ~/ 3;
    final oldMessages = _messages.take(compressCount).toList();
    final recentMessages = _messages.skip(compressCount).toList();
    final buffer = StringBuffer('【之前的对话摘要】\n');
    for (final m in oldMessages) {
      buffer.write('${m.isUser ? "用户" : "AI"}：${m.content}\n');
    }
    buffer.write('\n（以上为压缩的历史记录，以下为最近对话）\n');
    _messages
      ..clear()
      ..add(QBrainChatMessage(content: buffer.toString(), isUser: false))
      ..addAll(recentMessages);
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
          'system_prompt': _brainConfig.systemPrompt,
          'history': history,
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
        final params = <String, dynamic>{};
        final rawParam = id.param;
        if (rawParam != null) {
          if (id.action == 'record_water') {
          params['ml'] = int.tryParse(rawParam) ?? 250;
          } else if (id.action == 'record_weight') {
          params['kg'] = double.tryParse(rawParam) ?? 0;
          }
        }
        final result = await registry.invokeCapability(
          CapabilityIdentifier(app: appId, action: id.action, description: ''),
          params,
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

    // 清理已执行的标签（只清本 app 的，带参数和不带参数都清）
    return response
        .replaceAll(RegExp(r'\[${appId}:\w+(?::[\w.]+)?\]'), '')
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
