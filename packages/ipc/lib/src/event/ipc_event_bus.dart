/// IPC 事件总线 - 跨进程事件通知
///
/// 基于 SharedPreferences 的事件发布/订阅。
/// 适用于不需要返回值的轻量级通知场景。
library;

import 'dart:async';

import '../message/ipc_message.dart';
import '../message/ipc_message_queue.dart';

/// 事件订阅回调
typedef IpcEventCallback = void Function(IpcEvent event);

/// IPC 事件总线
///
/// ```dart
/// final bus = IpcEventBus(appId: 'health');
///
/// // 订阅事件
/// bus.on('expense_added').listen((event) {
///   print('收到消费记录: ${event.data}');
/// });
///
/// // 发布事件
/// bus.emit(IpcEvent(type: 'water_recorded', sourceApp: 'health', data: {'amount': 250}));
/// ```
class IpcEventBus {
  IpcEventBus({required this.appId});

  final String appId;

  final _queue = IpcMessageQueue();
  final Map<String, StreamController<IpcEvent>> _controllers = {};

  Timer? _pollTimer;
  bool _started = false;

  /// 各事件类型的最后已读时间戳
  final Map<String, int> _lastReadTimestamps = {};

  /// 轮询间隔
  static const _pollInterval = Duration(seconds: 1);

  /// 发布事件到所有家族应用
  ///
  /// 事件必须广播写入每个家族应用的 ContentProvider：订阅方各自轮询
  /// 自己的 Provider，只写本应用会导致跨进程事件永远收不到。
  Future<void> emit(IpcEvent event) async {
    await _queue.broadcastEvent(event.type, {
      'type': event.type,
      'sourceApp': event.sourceApp,
      'data': event.data,
      'timestamp_ms': event.timestamp.millisecondsSinceEpoch,
      'timestamp': event.timestamp.toIso8601String(),
    });
  }

  /// 订阅指定类型的事件
  ///
  /// 首次订阅时会自动启动轮询。
  Stream<IpcEvent> on(String type) {
    _ensurePolling();
    return _controllers
        .putIfAbsent(type, () => StreamController<IpcEvent>.broadcast())
        .stream;
  }

  /// 取消指定类型的事件订阅
  void cancel(String type) {
    final controller = _controllers.remove(type);
    controller?.close();
    _lastReadTimestamps.remove(type);
  }

  /// 取消所有订阅
  void cancelAll() {
    for (final controller in _controllers.values) {
      controller.close();
    }
    _controllers.clear();
    _lastReadTimestamps.clear();
    _stopPolling();
  }

  /// 确保轮询已启动
  void _ensurePolling() {
    if (_started) return;
    _started = true;
    _pollTimer = Timer.periodic(_pollInterval, (_) => _pollEvents());
  }

  /// 停止轮询
  void _stopPolling() {
    _started = false;
    _pollTimer?.cancel();
    _pollTimer = null;
  }

  /// 轮询所有订阅类型的新事件
  Future<void> _pollEvents() async {
    if (_controllers.isEmpty) {
      _stopPolling();
      return;
    }

    for (final type in _controllers.keys.toList()) {
      final controller = _controllers[type];
      if (controller == null || controller.isClosed) continue;

      final afterTs = _lastReadTimestamps[type] ?? 0;
      final events = await _queue.pollEvents(type, afterTimestamp: afterTs);

      for (final eventJson in events) {
        final event = IpcEvent(
          type: eventJson['type'] as String,
          sourceApp: eventJson['sourceApp'] as String,
          data: Map<String, dynamic>.from(eventJson['data'] as Map? ?? {}),
        );
        controller.add(event);
        _lastReadTimestamps[type] = eventJson['timestamp_ms'] as int? ?? 0;
      }
    }
  }
}
