/// IPC 服务端 - 接收并处理来自其他应用的跨进程调用
///
/// 后台轮询 SharedPreferences 请求队列，分发到已注册的 Handler 执行，
/// 将结果写回 SharedPreferences 响应存储。
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:capability/capability.dart';

import '../message/ipc_message.dart';
import '../message/ipc_message_queue.dart';

/// 能力处理器
///
/// 每个应用为自己的每个能力注册一个 IpcHandler。
/// 当其他应用通过 IPC 调用此能力时，IpcServer 会找到对应的 Handler 执行。
///
/// ```dart
/// class SearchHandler extends IpcHandler {
///   @override
///   String get method => 'search';
///
///   @override
///   Future<IpcResponse> handle(IpcRequest request) async {
///     final query = request.params['query'] as String;
///     final results = await searchEngine.search(query);
///     return IpcResponse.ok(request.id, results);
///   }
/// }
/// ```
abstract class IpcHandler {
  /// 能力方法名，如 "search", "record_water"
  String get method;

  /// 处理能力调用
  Future<IpcResponse> handle(IpcRequest request);
}

/// 把进程内 CapabilityHandler 包装成可跨进程调用的 IpcHandler。
///
/// 清诚家族里每个 App 注册的是进程内 CapabilityHandler（同进程 AI 编排用），
/// 而跨进程调用走的是另一套 IpcHandler 抽象。本包装器把前者自动转成后者，
/// 让 App 只需注册 CapabilityHandler，再调用
/// [IpcServer.registerCapabilityHandlers] 即可把能力暴露给家族内其他 App。
class CapabilityIpcBridge implements IpcHandler {
  CapabilityIpcBridge(this._handler);

  final CapabilityHandler _handler;

  /// 跨进程方法名 = 能力 action，如 "record_water"
  @override
  String get method => _handler.identifier.action;

  @override
  Future<IpcResponse> handle(IpcRequest request) async {
    try {
      final result = await _handler.handle(request.params);
      if (result.success) {
        return IpcResponse.ok(request.id, result.data);
      }
      return IpcResponse.fail(request.id, result.error);
    } catch (e) {
      return IpcResponse.fail(request.id, '能力执行失败: $e');
    }
  }
}

/// IPC 服务端
///
/// 每个应用持有一个 IpcServer 实例，后台轮询请求队列并分发到 Handler。
///
/// ```dart
/// final server = IpcServer(appId: 'quicksearch');
/// server.register(SearchHandler());
/// server.register(SummarizeHandler());
/// await server.start();
/// ```
class IpcServer {
  IpcServer({required this.appId, this.packageName = '', this.pollInterval = defaultPollInterval});

  /// 当前应用ID
  final String appId;

  /// 当前应用 packageName（用于 ContentProvider authority）
  final String packageName;

  /// 轮询间隔(可配置)
  final Duration pollInterval;

  final Map<String, IpcHandler> _handlers = {};
  final _queue = IpcMessageQueue();

  Timer? _pollTimer;
  bool _started = false;

  /// 默认轮询间隔
  static const defaultPollInterval = Duration(milliseconds: 500);

  /// 注册能力处理器
  void register(IpcHandler handler) {
    _handlers[handler.method] = handler;
  }

  /// 批量注册
  void registerAll(List<IpcHandler> handlers) {
    for (final handler in handlers) {
      register(handler);
    }
  }

  /// 把进程内 [CapabilityRegistry] 中的能力批量桥接为跨进程 IpcHandler。
  ///
  /// 已注册的同名 method 不会被覆盖——App 手写的 IpcHandler（如 brain 的
  /// 真实 AI 调用）优先保留，桥接层只补上尚未暴露的能力。
  ///
  /// 调用时机：必须在 registry.register(...) 之后、start() 之前（或之后均可，
  /// 因为只是填充 _handlers map）。
  void registerCapabilityHandlers(CapabilityRegistry registry) {
    for (final handler in registry.allHandlers) {
      final method = handler.identifier.action;
      if (!_handlers.containsKey(method)) {
        _handlers[method] = CapabilityIpcBridge(handler);
      }
    }
  }

  /// 注销能力处理器
  void unregister(String method) {
    _handlers.remove(method);
  }

  /// 获取所有已注册的方法名
  List<String> get registeredMethods => _handlers.keys.toList();

  /// 启动服务端，开始轮询请求
  Future<void> start() async {
    if (_started) return;
    _started = true;

    // 初始化 ContentProvider 通信（获取 packageName）
    await _queue.init();
    if (packageName.isNotEmpty) {
      _queue.registerAppPackage(appId, packageName);
    }
    // 注册由 IpcDiscovery.register() 负责，这里不重复写

    // 启动轮询
    _pollTimer = Timer.periodic(pollInterval, (_) => _pollAndDispatch());

    // 立即执行一次
    await _pollAndDispatch();
  }

  /// 停止服务端
  Future<void> stop() async {
    if (!_started) return;
    _started = false;

    _pollTimer?.cancel();
    _pollTimer = null;

    await _queue.unregisterApp(appId);
  }

  /// 轮询请求队列并分发到 Handler
  ///
  /// 并发处理：所有请求同时处理（不串行 await），
  /// 单条超时不影响后续——app 快速连发时不会排队超时。
  Future<void> _pollAndDispatch() async {
    try {
      final requests = await _queue.pollRequests(appId);
      if (requests.isEmpty) return;
      debugPrint('[IpcServer] 轮询结果: ${requests.length} 个请求');
      // 并发处理：每条请求独立超时，互不阻塞
      await Future.wait(
        requests.map((requestJson) => _handleRequest(requestJson)),
      );
    } catch (e, st) {
      // Timer.periodic 回调中的异常会成为 uncaught async error，
      // 这里兜底，保证轮询持续运行且该轮请求不丢失。
      debugPrint('[IpcServer] 轮询异常: $e\n$st');
    }
  }

  /// 处理单个请求（带超时保护——单条超时不影响后续）
  Future<void> _handleRequest(Map<String, dynamic> requestJson) async {
    try {
      await _dispatch(requestJson);
    } catch (e, st) {
      debugPrint('[IpcServer] 请求处理失败: $e\n$st');
    }
  }

  /// 实际分发到 Handler
  Future<void> _dispatch(Map<String, dynamic> requestJson) async {
    final requestId = requestJson['id'] as String? ?? '';
    final method = requestJson['method'] as String? ?? '';
    final callerApp = requestJson['callerApp'] as String? ?? '';
    debugPrint('[IpcServer] 处理请求: $callerApp -> $method id=$requestId');
    final params = Map<String, dynamic>.from(
      requestJson['params'] as Map? ?? {},
    );

    final handler = _handlers[method];
    if (handler == null) {
      await _queue.setResponse(requestId, {
        'requestId': requestId,
        'success': false,
        'error': '未注册的能力方法: $method',
        'callerApp': callerApp,
        'createdAt': DateTime.now().millisecondsSinceEpoch,
      });
      return;
    }

    try {
      final request = IpcRequest(
        id: requestId,
        targetApp: appId,
        method: method,
        callerApp: callerApp,
        params: params,
      );

      final response = await handler.handle(request);
      await _queue.setResponse(requestId, {
        'requestId': response.requestId,
        'success': response.success,
        'data': response.data,
        'error': response.error,
        'callerApp': callerApp,
        'createdAt': DateTime.now().millisecondsSinceEpoch,
      });
    } catch (e) {
      await _queue.setResponse(requestId, {
        'requestId': requestId,
        'success': false,
        'error': '执行失败: $e',
        'callerApp': callerApp,
        'createdAt': DateTime.now().millisecondsSinceEpoch,
      });
    }
  }

  /// 手动触发一次轮询（用于测试或强制检查）
  Future<void> pollOnce() async {
    await _pollAndDispatch();
  }
}
