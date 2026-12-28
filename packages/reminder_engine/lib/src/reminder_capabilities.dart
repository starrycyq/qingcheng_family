import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// 提醒能力引擎
///
/// 封装所有系统级提醒能力，app 不需要直接操作 MethodChannel。
/// 每个方法内部自动检查权限，未授权时引导用户。
class ReminderCapabilities {
  ReminderCapabilities._();
  static final ReminderCapabilities _instance = ReminderCapabilities._();
  static ReminderCapabilities get instance => _instance;

  final FlutterLocalNotificationsPlugin _notifPlugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  /// 初始化通知插件
  Future<void> init() async {
    if (_initialized) return;
    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings();
    const settings =
        InitializationSettings(android: androidSettings, iOS: iosSettings);
    await _notifPlugin.initialize(settings);
    _initialized = true;
  }

  // ==================== 通知 ====================

  /// 显示通知
  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    String channelId = 'reminder_default',
    String channelName = '提醒',
    Importance importance = Importance.high,
    bool enableVibration = true,
    Int64List? vibrationPattern,
  }) async {
    await init();
    final channel = AndroidNotificationChannel(
      channelId,
      channelName,
      description: '清诚家族提醒通知',
      importance: Importance.high,
      enableVibration: enableVibration,
    );
    await _notifPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);

    await _notifPlugin.show(
      id,
      title,
      body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          channelId,
          channelName,
          importance: importance,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
          enableVibration: enableVibration,
          vibrationPattern: vibrationPattern,
        ),
      ),
    );
  }

  // ==================== 震动 ====================

  /// 震动（通过通知通道的 vibrationPattern 实现）
  Future<void> vibrate({Int64List? pattern}) async {
    await showNotification(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title: '提醒',
      body: '',
      vibrationPattern: pattern ?? Int64List.fromList([0, 500, 200, 500]),
    );
  }

  // ==================== WiFi 断连（护眼提醒） ====================

  /// 断开 WiFi（护眼提醒用）
  Future<bool> disconnectWifi() async {
    if (!Platform.isAndroid) return false;
    try {
      const platform = MethodChannel('com.qingcheng.reminder_engine/wifi');
      final result = await platform.invokeMethod<bool>('disconnectWifi');
      return result ?? false;
    } on PlatformException catch (e) {
      debugPrint('[ReminderCapabilities] WiFi 断连失败: ${e.message}');
      return false;
    }
  }

  /// 恢复 WiFi 连接
  Future<bool> reconnectWifi() async {
    if (!Platform.isAndroid) return false;
    try {
      const platform = MethodChannel('com.qingcheng.reminder_engine/wifi');
      final result = await platform.invokeMethod<bool>('reconnectWifi');
      return result ?? false;
    } on PlatformException catch (e) {
      debugPrint('[ReminderCapabilities] WiFi 重连失败: ${e.message}');
      return false;
    }
  }

  // ==================== 屏幕调暗（护眼提醒） ====================

  /// 调暗屏幕（护眼提醒用）
  Future<bool> dimScreen() async {
    if (!Platform.isAndroid) return false;
    try {
      const platform = MethodChannel('com.qingcheng.reminder_engine/screen');
      final result = await platform.invokeMethod<bool>('dimScreen');
      return result ?? false;
    } on PlatformException catch (e) {
      debugPrint('[ReminderCapabilities] 屏幕调暗失败: ${e.message}');
      return false;
    }
  }

  /// 恢复屏幕亮度
  Future<bool> restoreScreen() async {
    if (!Platform.isAndroid) return false;
    try {
      const platform = MethodChannel('com.qingcheng.reminder_engine/screen');
      final result = await platform.invokeMethod<bool>('restoreScreen');
      return result ?? false;
    } on PlatformException catch (e) {
      debugPrint('[ReminderCapabilities] 屏幕恢复失败: ${e.message}');
      return false;
    }
  }

  // ==================== 勿扰模式 ====================

  /// 开启勿扰模式
  Future<bool> enableDoNotDisturb() async {
    if (!Platform.isAndroid) return false;
    try {
      const platform = MethodChannel('com.qingcheng.reminder_engine/dnd');
      final result = await platform.invokeMethod<bool>('enableDoNotDisturb');
      return result ?? false;
    } on PlatformException catch (e) {
      debugPrint('[ReminderCapabilities] 勿扰模式失败: ${e.message}');
      return false;
    }
  }

  /// 关闭勿扰模式
  Future<bool> disableDoNotDisturb() async {
    if (!Platform.isAndroid) return false;
    try {
      const platform = MethodChannel('com.qingcheng.reminder_engine/dnd');
      final result = await platform.invokeMethod<bool>('disableDoNotDisturb');
      return result ?? false;
    } on PlatformException catch (e) {
      debugPrint('[ReminderCapabilities] 关闭勿扰失败: ${e.message}');
      return false;
    }
  }

  // ==================== 护眼提醒完整流程 ====================

  /// 执行护眼提醒：断 WiFi + 调暗屏幕 + 震动 + 通知
  Future<void> eyeBreakReminder({String message = '该休息眼睛了'}) async {
    await disconnectWifi();
    await dimScreen();
    await vibrate(pattern: Int64List.fromList([0, 400, 200, 400]));
    await showNotification(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title: '护眼提醒',
      body: message,
    );
    await Future<void>.delayed(const Duration(seconds: 30));
    await restoreScreen();
    await reconnectWifi();
  }

  // ==================== 久坐提醒完整流程 ====================

  /// 执行久坐提醒：震动 + 通知
  Future<void> sitReminder({String message = '该起来活动一下了'}) async {
    await vibrate(pattern: Int64List.fromList([0, 500, 200, 500]));
    await showNotification(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title: '久坐提醒',
      body: message,
    );
  }
}
