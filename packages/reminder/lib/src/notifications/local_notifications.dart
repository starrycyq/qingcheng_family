import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;
import '../models/reminder_config.dart';
import '../models/reminder_type.dart';
import '../permissions/reminder_permissions.dart';

/// 本地通知管理器
///
/// 负责管理和发送本地通知
/// 支持即时通知、定时通知、重复通知
/// 支持自定义声音、震动模式、通知渠道
class LocalNotifications {
  LocalNotifications._();

  /// 单例实例
  static final LocalNotifications _instance = LocalNotifications._();
  
  /// 获取单例实例
  static LocalNotifications get instance => _instance;

  /// Flutter本地通知插件实例
  final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();

  /// 是否已初始化
  bool _initialized = false;

  /// 通知点击回调
  Function(String? payload)? onNotificationClicked;

  /// 初始化本地通知
  ///
  /// [onNotificationClick] 通知点击回调
  /// 返回是否初始化成功
  Future<bool> initialize({
    Function(String? payload)? onNotificationClick,
  }) async {
    if (_initialized) {
      return true;
    }

    if (kIsWeb) {
      debugPrint('Web平台不支持本地通知');
      return false;
    }

    // 初始化时区数据
    tz_data.initializeTimeZones();

    // Android初始化设置
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');

    // iOS初始化设置
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    // macOS初始化设置
    const macosSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    // Linux初始化设置
    const linuxSettings = LinuxInitializationSettings(
      defaultActionName: 'click',
    );

    final initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
      macOS: macosSettings,
      linux: linuxSettings,
    );

    // 设置通知点击回调
    onNotificationClicked = onNotificationClick;

    try {
      await _notifications.initialize(
        initSettings,
        onDidReceiveNotificationResponse: _onNotificationResponse,
      );

      _initialized = true;
      debugPrint('本地通知初始化成功');
      return true;
    } catch (e) {
      debugPrint('本地通知初始化失败: $e');
      return false;
    }
  }

  /// 处理通知响应
  void _onNotificationResponse(NotificationResponse response) {
    if (onNotificationClicked != null) {
      onNotificationClicked!(response.payload);
    }
  }

  /// 请求通知权限
  ///
  /// iOS和Android 13+需要请求通知权限
  Future<bool> requestPermissions() async {
    if (kIsWeb) {
      return false;
    }

    bool granted = false;

    if (Platform.isAndroid) {
      final androidPlugin = _notifications.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      granted = await androidPlugin?.requestNotificationsPermission() ?? false;
    } else if (Platform.isIOS) {
      final iosPlugin = _notifications.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();
      granted = await iosPlugin?.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          ) ??
          false;
    } else if (Platform.isMacOS) {
      final macosPlugin = _notifications.resolvePlatformSpecificImplementation<
          MacOSFlutterLocalNotificationsPlugin>();
      granted = await macosPlugin?.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          ) ??
          false;
    } else if (Platform.isWindows) {
      // Windows不需要权限
      granted = true;
    }

    return granted;
  }

  /// 创建通知渠道（Android专用）
  ///
  /// [id] 渠道ID
  /// [name] 渠道名称
  /// [description] 渠道描述
  /// [importance] 重要性
  /// [soundPath] 自定义声音路径
  /// [vibrationPattern] 震动模式
  Future<void> createNotificationChannel({
    required String id,
    required String name,
    required String description,
    Importance importance = Importance.high,
    String? soundPath,
    Int64List? vibrationPattern,
  }) async {
    if (!Platform.isAndroid) {
      return;
    }

    final androidPlugin = _notifications.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    final channel = AndroidNotificationChannel(
      id,
      name,
      description: description,
      importance: importance,
      playSound: soundPath != null,
      sound: soundPath != null ? RawResourceAndroidNotificationSound(soundPath) : null,
      vibrationPattern: vibrationPattern,
      enableVibration: vibrationPattern != null,
    );

    await androidPlugin?.createNotificationChannel(channel);
  }

  /// 发送即时通知
  ///
  /// [id] 通知ID
  /// [title] 标题
  /// [body] 内容
  /// [config] 提醒配置
  /// [payload] 负载数据
  Future<bool> showNotification({
    required int id,
    required String title,
    required String body,
    ReminderConfig? config,
    String? payload,
  }) async {
    if (!_initialized) {
      debugPrint('本地通知未初始化');
      return false;
    }

    try {
      final androidDetails = AndroidNotificationDetails(
        config?.channelId ?? 'default_channel',
        config?.channelName ?? '默认通知',
        channelDescription: config?.channelDescription ?? '默认通知渠道',
        importance: _getImportance(config?.priority ?? ReminderPriority.DEFAULT),
        priority: _getPriority(config?.priority ?? ReminderPriority.DEFAULT),
        playSound: config?.soundEnabled ?? true,
        sound: config?.soundPath != null
            ? RawResourceAndroidNotificationSound(config!.soundPath!)
            : null,
        vibrationPattern: config?.vibrationPattern != null
            ? Int64List.fromList(config!.vibrationPattern!)
            : null,
        enableVibration: config?.vibrationEnabled ?? true,
        visibility: NotificationVisibility.public,
        showWhen: true,
        enableLights: true,
      );

      const iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

      final details = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await _notifications.show(id, title, body, details, payload: payload);
      return true;
    } catch (e) {
      debugPrint('发送通知失败: $e');
      return false;
    }
  }

  /// 发送定时通知
  ///
  /// [id] 通知ID
  /// [title] 标题
  /// [body] 内容
  /// [scheduledTime] 计划时间
  /// [config] 提醒配置
  /// [payload] 负载数据
  Future<bool> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledTime,
    ReminderConfig? config,
    String? payload,
  }) async {
    if (!_initialized) {
      debugPrint('本地通知未初始化');
      return false;
    }

    try {
      final androidDetails = AndroidNotificationDetails(
        config?.channelId ?? 'default_channel',
        config?.channelName ?? '默认通知',
        channelDescription: config?.channelDescription ?? '默认通知渠道',
        importance: _getImportance(config?.priority ?? ReminderPriority.DEFAULT),
        priority: _getPriority(config?.priority ?? ReminderPriority.DEFAULT),
        playSound: config?.soundEnabled ?? true,
        sound: config?.soundPath != null
            ? RawResourceAndroidNotificationSound(config!.soundPath!)
            : null,
        vibrationPattern: config?.vibrationPattern != null
            ? Int64List.fromList(config!.vibrationPattern!)
            : null,
        enableVibration: config?.vibrationEnabled ?? true,
        visibility: NotificationVisibility.public,
        showWhen: true,
        enableLights: true,
      );

      const iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

      final details = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await _notifications.zonedSchedule(
        id,
        title,
        body,
        tz.TZDateTime.from(scheduledTime, tz.local),
        details,
        payload: payload,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );

      return true;
    } catch (e) {
      debugPrint('发送定时通知失败: $e');
      return false;
    }
  }

  /// 发送重复通知
  ///
  /// [id] 通知ID
  /// [title] 标题
  /// [body] 内容
  /// [repeatInterval] 重复间隔
  /// [config] 提醒配置
  /// [payload] 负载数据
  Future<bool> showRepeatingNotification({
    required int id,
    required String title,
    required String body,
    required RepeatInterval repeatInterval,
    ReminderConfig? config,
    String? payload,
  }) async {
    if (!_initialized) {
      debugPrint('本地通知未初始化');
      return false;
    }

    try {
      final androidDetails = AndroidNotificationDetails(
        config?.channelId ?? 'default_channel',
        config?.channelName ?? '默认通知',
        channelDescription: config?.channelDescription ?? '默认通知渠道',
        importance: _getImportance(config?.priority ?? ReminderPriority.DEFAULT),
        priority: _getPriority(config?.priority ?? ReminderPriority.DEFAULT),
        playSound: config?.soundEnabled ?? true,
        sound: config?.soundPath != null
            ? RawResourceAndroidNotificationSound(config!.soundPath!)
            : null,
        vibrationPattern: config?.vibrationPattern != null
            ? Int64List.fromList(config!.vibrationPattern!)
            : null,
        enableVibration: config?.vibrationEnabled ?? true,
        visibility: NotificationVisibility.public,
        showWhen: true,
        enableLights: true,
      );

      const iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

      final details = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await _notifications.periodicallyShow(
        id,
        title,
        body,
        repeatInterval,
        details,
        payload: payload,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );

      return true;
    } catch (e) {
      debugPrint('发送重复通知失败: $e');
      return false;
    }
  }

  /// 取消通知
  ///
  /// [id] 通知ID
  Future<void> cancelNotification(int id) async {
    await _notifications.cancel(id);
  }

  /// 取消所有通知
  Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }

  /// 获取待处理通知列表
  Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    return await _notifications.pendingNotificationRequests();
  }

  /// 获取指定通知是否已安排
  Future<bool> isNotificationScheduled(int id) async {
    final pending = await getPendingNotifications();
    return pending.any((n) => n.id == id);
  }

  /// 将优先级转换为Android通知优先级
  Priority _getPriority(ReminderPriority priority) {
    switch (priority) {
      case ReminderPriority.LOW:
        return Priority.low;
      case ReminderPriority.DEFAULT:
        return Priority.defaultPriority;
      case ReminderPriority.HIGH:
        return Priority.high;
      case ReminderPriority.MAX:
        return Priority.max;
    }
  }

  /// 将优先级转换为Android通知重要性
  Importance _getImportance(ReminderPriority priority) {
    switch (priority) {
      case ReminderPriority.LOW:
        return Importance.low;
      case ReminderPriority.DEFAULT:
        return Importance.defaultImportance;
      case ReminderPriority.HIGH:
        return Importance.high;
      case ReminderPriority.MAX:
        return Importance.max;
    }
  }

  /// 将重复类型转换为通知重复间隔
  RepeatInterval _getRepeatInterval(ReminderRepeatType repeatType) {
    switch (repeatType) {
      case ReminderRepeatType.NONE:
        return RepeatInterval.everyMinute; // 不会使用
      case ReminderRepeatType.DAILY:
        return RepeatInterval.daily;
      case ReminderRepeatType.WEEKLY:
        return RepeatInterval.weekly;
      case ReminderRepeatType.MONTHLY:
        // 不支持月重复，使用日重复代替
        return RepeatInterval.daily;
      case ReminderRepeatType.CUSTOM_INTERVAL:
        // 自定义间隔通过定时通知实现
        return RepeatInterval.everyMinute;
    }
  }
}