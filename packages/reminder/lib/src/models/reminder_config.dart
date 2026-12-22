import 'reminder_type.dart';

/// 提醒配置数据模型
///
/// 存储提醒的所有配置信息，包括时间、重复、声音、震动等
class ReminderConfig {
  /// 提醒类型
  final ReminderType type;

  /// 是否启用
  final bool enabled;

  /// 提醒时间（小时，0-23）
  final int hour;

  /// 提醒时间（分钟，0-59）
  final int minute;

  /// 重复类型
  final ReminderRepeatType repeatType;

  /// 自定义间隔（分钟）
  final int? customIntervalMinutes;

  /// 通知标题
  final String title;

  /// 通知内容
  final String body;

  /// 是否启用声音
  final bool soundEnabled;

  /// 声音文件路径或名称
  final String? soundPath;

  /// 是否启用震动
  final bool vibrationEnabled;

  /// 震动模式（毫秒数组）
  final List<int>? vibrationPattern;

  /// 提醒优先级
  final ReminderPriority priority;

  /// 通知渠道ID（Android专用）
  final String? channelId;

  /// 通知渠道名称（Android专用）
  final String? channelName;

  /// 通知渠道描述（Android专用）
  final String? channelDescription;

  /// 是否在锁屏显示
  final bool showOnLockScreen;

  /// 是否在通知栏显示
  final bool showInNotificationCenter;

  /// 提醒开始日期
  final DateTime? startDate;

  /// 提醒结束日期
  final DateTime? endDate;

  /// 星期几启用（1-7代表周一到周日，用于周重复）
  final List<int>? weekDays;

  /// 每月几号（用于月重复）
  final int? dayOfMonth;

  /// 自定义数据
  final Map<String, dynamic>? customData;

  const ReminderConfig({
    required this.type,
    this.enabled = true,
    this.hour = 8,
    this.minute = 0,
    this.repeatType = ReminderRepeatType.DAILY,
    this.customIntervalMinutes,
    this.title = '',
    this.body = '',
    this.soundEnabled = true,
    this.soundPath,
    this.vibrationEnabled = true,
    this.vibrationPattern,
    this.priority = ReminderPriority.DEFAULT,
    this.channelId,
    this.channelName,
    this.channelDescription,
    this.showOnLockScreen = true,
    this.showInNotificationCenter = true,
    this.startDate,
    this.endDate,
    this.weekDays,
    this.dayOfMonth,
    this.customData,
  });

  /// 从JSON创建配置
  factory ReminderConfig.fromJson(Map<String, dynamic> json) {
    return ReminderConfig(
      type: ReminderType.fromId(json['type'] as String) ?? ReminderType.MEDICINE,
      enabled: json['enabled'] as bool? ?? true,
      hour: json['hour'] as int? ?? 8,
      minute: json['minute'] as int? ?? 0,
      repeatType: ReminderRepeatType.values.firstWhere(
        (e) => e.name == json['repeatType'],
        orElse: () => ReminderRepeatType.DAILY,
      ),
      customIntervalMinutes: json['customIntervalMinutes'] as int?,
      title: json['title'] as String? ?? '',
      body: json['body'] as String? ?? '',
      soundEnabled: json['soundEnabled'] as bool? ?? true,
      soundPath: json['soundPath'] as String?,
      vibrationEnabled: json['vibrationEnabled'] as bool? ?? true,
      vibrationPattern: (json['vibrationPattern'] as List?)
          ?.map((e) => e as int)
          .toList(),
      priority: ReminderPriority.values.firstWhere(
        (e) => e.name == json['priority'],
        orElse: () => ReminderPriority.DEFAULT,
      ),
      channelId: json['channelId'] as String?,
      channelName: json['channelName'] as String?,
      channelDescription: json['channelDescription'] as String?,
      showOnLockScreen: json['showOnLockScreen'] as bool? ?? true,
      showInNotificationCenter: json['showInNotificationCenter'] as bool? ?? true,
      startDate: json['startDate'] != null
          ? DateTime.parse(json['startDate'] as String)
          : null,
      endDate: json['endDate'] != null
          ? DateTime.parse(json['endDate'] as String)
          : null,
      weekDays: (json['weekDays'] as List?)?.map((e) => e as int).toList(),
      dayOfMonth: json['dayOfMonth'] as int?,
      customData: json['customData'] as Map<String, dynamic>?,
    );
  }

  /// 转换为JSON
  Map<String, dynamic> toJson() {
    return {
      'type': type.id,
      'enabled': enabled,
      'hour': hour,
      'minute': minute,
      'repeatType': repeatType.name,
      'customIntervalMinutes': customIntervalMinutes,
      'title': title,
      'body': body,
      'soundEnabled': soundEnabled,
      'soundPath': soundPath,
      'vibrationEnabled': vibrationEnabled,
      'vibrationPattern': vibrationPattern,
      'priority': priority.name,
      'channelId': channelId,
      'channelName': channelName,
      'channelDescription': channelDescription,
      'showOnLockScreen': showOnLockScreen,
      'showInNotificationCenter': showInNotificationCenter,
      'startDate': startDate?.toIso8601String(),
      'endDate': endDate?.toIso8601String(),
      'weekDays': weekDays,
      'dayOfMonth': dayOfMonth,
      'customData': customData,
    };
  }

  /// 复制并修改配置
  ReminderConfig copyWith({
    ReminderType? type,
    bool? enabled,
    int? hour,
    int? minute,
    ReminderRepeatType? repeatType,
    int? customIntervalMinutes,
    String? title,
    String? body,
    bool? soundEnabled,
    String? soundPath,
    bool? vibrationEnabled,
    List<int>? vibrationPattern,
    ReminderPriority? priority,
    String? channelId,
    String? channelName,
    String? channelDescription,
    bool? showOnLockScreen,
    bool? showInNotificationCenter,
    DateTime? startDate,
    DateTime? endDate,
    List<int>? weekDays,
    int? dayOfMonth,
    Map<String, dynamic>? customData,
  }) {
    return ReminderConfig(
      type: type ?? this.type,
      enabled: enabled ?? this.enabled,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
      repeatType: repeatType ?? this.repeatType,
      customIntervalMinutes: customIntervalMinutes ?? this.customIntervalMinutes,
      title: title ?? this.title,
      body: body ?? this.body,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      soundPath: soundPath ?? this.soundPath,
      vibrationEnabled: vibrationEnabled ?? this.vibrationEnabled,
      vibrationPattern: vibrationPattern ?? this.vibrationPattern,
      priority: priority ?? this.priority,
      channelId: channelId ?? this.channelId,
      channelName: channelName ?? this.channelName,
      channelDescription: channelDescription ?? this.channelDescription,
      showOnLockScreen: showOnLockScreen ?? this.showOnLockScreen,
      showInNotificationCenter:
          showInNotificationCenter ?? this.showInNotificationCenter,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      weekDays: weekDays ?? this.weekDays,
      dayOfMonth: dayOfMonth ?? this.dayOfMonth,
      customData: customData ?? this.customData,
    );
  }

  /// 创建默认配置
  factory ReminderConfig.defaultFor(ReminderType type) {
    return ReminderConfig(
      type: type,
      title: type.defaultTitle,
      body: type.defaultBody,
      channelId: '${type.id}_channel',
      channelName: type.displayName,
      channelDescription: type.description,
    );
  }

  /// 获取默认的震动模式
  static List<int> getDefaultVibrationPattern(ReminderType type) {
    switch (type) {
      case ReminderType.MEDICINE:
        return [0, 500, 200, 500, 200, 500]; // 三次短震动
      case ReminderType.SIT:
        return [0, 1000]; // 一次长震动
      case ReminderType.SLEEP:
        return [0, 300, 100, 300, 100, 300, 100, 300]; // 连续短震动
      case ReminderType.PERIOD:
        return [0, 800, 200, 800]; // 两次中长震动
      case ReminderType.EYE:
        return [0, 400, 200, 400]; // 两次短震动
      case ReminderType.WATER:
        return [0, 300, 100, 300, 100, 300]; // 三次短震动
    }
  }

  @override
  String toString() {
    return 'ReminderConfig(type: $type, enabled: $enabled, time: ${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}, repeatType: $repeatType)';
  }
}