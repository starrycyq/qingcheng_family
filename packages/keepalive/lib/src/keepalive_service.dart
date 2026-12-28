import 'package:flutter/services.dart';

/// 进程保活服务
///
/// 通过 Android 前台服务（ForegroundService）保持进程常驻，
/// 防止系统 Doze/待机杀掉 brain 进程导致 IPC 轮询停摆。
///
/// brain 的 main() 启动时调用：
/// ```dart
/// await KeepaliveService.start();
/// ```
class KeepaliveService {
  KeepaliveService._();

  static const _channel = MethodChannel('com.qingcheng.keepalive/service');

  /// 启动前台服务保活
  ///
  /// [notificationTitle] 常驻通知标题（用户可见）
  /// [notificationText] 常驻通知内容
  static Future<bool> start({
    String notificationTitle = '清诚 AI',
    String notificationText = '正在运行，点击打开',
  }) async {
    try {
      final result = await _channel.invokeMethod<bool>('startForeground', {
        'title': notificationTitle,
        'text': notificationText,
      });
      return result ?? false;
    } on PlatformException catch (e) {
      return false;
    }
  }

  /// 停止前台服务
  static Future<bool> stop() async {
    try {
      final result = await _channel.invokeMethod<bool>('stopForeground');
      return result ?? false;
    } on PlatformException {
      return false;
    }
  }
}
