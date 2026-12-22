import 'package:flutter/services.dart';

/// 原生桥接通道
///
/// 统一管理 MethodChannel，桌面端自动降级为模拟数据。
class NativeChannel {
  static const String _channelName = 'com.qingcheng.native';
  static const MethodChannel _channel = MethodChannel(_channelName);

  /// 是否在原生平台（Android/iOS）
  static bool get isNativePlatform => true;

  /// 调用原生方法，桌面端返回 null
  static Future<T?> invoke<T>(String method, [Map<String, dynamic>? args]) async {
    try {
      return await _channel.invokeMethod<T>(method, args);
    } on MissingPluginException {
      // 桌面端无原生实现，返回 null 让调用方使用 fallback
      return null;
    } on PlatformException {
      return null;
    }
  }
}