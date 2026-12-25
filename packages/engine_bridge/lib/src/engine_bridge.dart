import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';

class EngineBridge {
  static const MethodChannel _channel = MethodChannel(
    'com.qingcheng.engine_bridge',
  );

  /// 原生 → Dart 的事件回调通道（onPageReady / onPageClosed / onHostChanged）
  static const MethodChannel _callbackChannel = MethodChannel(
    'com.qingcheng.engine_bridge_callback',
  );

  static final EngineBridge _instance = EngineBridge._internal();
  factory EngineBridge() => _instance;
  EngineBridge._internal();

  static bool _isInitialized = false;
  static bool _isHost = false;
  static String? _hostAppId;

  static bool get isInitialized => _isInitialized;
  static bool get isHost => _isHost;
  static String? get hostAppId => _hostAppId;

  Future<void> initialize({bool asHost = false, String? appId}) async {
    if (_isInitialized) return;

    // 注册原生 → Dart 事件回调，否则 pageReady/pageClosed/hostChanged
    // 事件永远不会到达 Dart 侧（事件通道是断的）
    _callbackChannel.setMethodCallHandler(handleMethodCall);

    try {
      final result = await _channel.invokeMethod<Map<dynamic, dynamic>>(
        'initialize',
        {'asHost': asHost, 'appId': appId},
      );

      _isHost = result?['isHost'] as bool? ?? false;
      _hostAppId = result?['hostAppId'] as String?;
      _isInitialized = true;
    } on MissingPluginException {
      // 桌面端无原生实现，降级为纯 Dart 模式
      debugPrint(
        '[EngineBridge] Native plugin not available, running in desktop mode',
      );
      _isHost = asHost;
      _hostAppId = appId;
      _isInitialized = true;
    } on PlatformException catch (e) {
      debugPrint('[EngineBridge] Initialize failed: ${e.message}');
      _isInitialized = false;
    }
  }

  Future<bool> isEngineAvailable() async {
    if (!_isInitialized) return false;

    try {
      final result = await _channel.invokeMethod<bool>('isEngineAvailable');
      return result ?? false;
    } on MissingPluginException {
      return _isInitialized;
    } on PlatformException {
      return false;
    }
  }

  Future<bool> registerAsHost() async {
    try {
      final result = await _channel.invokeMethod<bool>('registerAsHost');
      if (result == true) {
        _isHost = true;
      }
      return result ?? false;
    } on MissingPluginException {
      _isHost = true;
      return true;
    } on PlatformException {
      return false;
    }
  }

  Future<Map<String, dynamic>?> getHostInfo() async {
    try {
      final result = await _channel.invokeMethod<Map<dynamic, dynamic>>(
        'getHostInfo',
      );
      return result?.cast<String, dynamic>();
    } on MissingPluginException {
      return {'hostAppId': _hostAppId, 'isHost': _isHost};
    } on PlatformException {
      return null;
    }
  }

  Future<bool> requestAiPage({
    required String sourceAppId,
    String? mode,
    String? context,
  }) async {
    try {
      final result = await _channel.invokeMethod<bool>('requestAiPage', {
        'sourceAppId': sourceAppId,
        'mode': mode,
        'context': context,
      });
      return result ?? false;
    } on MissingPluginException {
      return true;
    } on PlatformException {
      return false;
    }
  }

  Future<void> closeAiPage() async {
    try {
      await _channel.invokeMethod('closeAiPage');
    } on MissingPluginException {
      // 桌面端无原生实现
    } on PlatformException {
      // ignore
    }
  }

  Stream<EngineBridgeEvent> get eventStream {
    return _eventChannelController.stream;
  }

  static final StreamController<EngineBridgeEvent> _eventChannelController =
      StreamController<EngineBridgeEvent>.broadcast();

  static Future<void> handleMethodCall(MethodCall call) async {
    switch (call.method) {
      case 'onPageReady':
        _eventChannelController.add(
          EngineBridgeEvent(
            type: EngineBridgeEventType.pageReady,
            data: call.arguments as Map<String, dynamic>?,
          ),
        );
        break;
      case 'onPageClosed':
        _eventChannelController.add(
          EngineBridgeEvent(type: EngineBridgeEventType.pageClosed),
        );
        break;
      case 'onHostChanged':
        _eventChannelController.add(
          EngineBridgeEvent(
            type: EngineBridgeEventType.hostChanged,
            data: call.arguments as Map<String, dynamic>?,
          ),
        );
        break;
    }
  }
}

enum EngineBridgeEventType { pageReady, pageClosed, hostChanged }

class EngineBridgeEvent {
  final EngineBridgeEventType type;
  final Map<String, dynamic>? data;

  EngineBridgeEvent({required this.type, this.data});
}
