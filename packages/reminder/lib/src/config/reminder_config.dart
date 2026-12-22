/// 提醒配置
///
/// 定义提醒相关的配置常量
library;

export 'permission_config.dart';
export 'background_task_config.dart';

/// 提醒类型字符串标识符（与 enum ReminderType 的 id 字段对应）
///
/// 注意：此类仅用于 ReminderDefaults 内部以字符串 key 索引默认配置，
/// 对外请使用 [ReminderType] 枚举（定义于 src/models/reminder_type.dart）。
class ReminderTypeIds {
  ReminderTypeIds._();

  /// 吃药提醒
  static const String medicine = 'medicine';

  /// 久坐提醒
  static const String sit = 'sit';

  /// 睡眠提醒
  static const String sleep = 'sleep';

  /// 经期提醒
  static const String period = 'period';

  /// 护眼提醒
  static const String eye = 'eye';

  /// 饮水提醒
  static const String water = 'water';

  /// 所有提醒类型
  static const List<String> allTypes = [
    medicine,
    sit,
    sleep,
    period,
    eye,
    water,
  ];
}

/// 提醒默认配置
class ReminderDefaults {
  ReminderDefaults._();

  /// 默认提醒间隔 (分钟)
  static const Map<String, int> defaultIntervals = {
    ReminderTypeIds.medicine: 120, // 2小时
    ReminderTypeIds.sit: 45, // 45分钟
    ReminderTypeIds.sleep: 1440, // 24小时 (一天一次)
    ReminderTypeIds.period: 1440, // 24小时 (一天一次)
    ReminderTypeIds.eye: 30, // 30分钟
    ReminderTypeIds.water: 60, // 1小时
  };

  /// 默认提醒标题
  static const Map<String, String> defaultTitles = {
    ReminderTypeIds.medicine: '吃药提醒',
    ReminderTypeIds.sit: '久坐提醒',
    ReminderTypeIds.sleep: '睡眠提醒',
    ReminderTypeIds.period: '经期提醒',
    ReminderTypeIds.eye: '护眼提醒',
    ReminderTypeIds.water: '饮水提醒',
  };

  /// 默认提醒消息
  static const Map<String, String> defaultMessages = {
    ReminderTypeIds.medicine: '该吃药了，别忘了按时服药哦！',
    ReminderTypeIds.sit: '您已经坐了很久了，起来活动一下吧！',
    ReminderTypeIds.sleep: '该休息了，早点睡觉才能保持健康！',
    ReminderTypeIds.period: '经期提醒时间到了，请注意身体！',
    ReminderTypeIds.eye: '眼睛该休息了，看看远处放松一下！',
    ReminderTypeIds.water: '该喝水了，保持充足的水分摄入！',
  };

  /// 默认提醒声音
  static const Map<String, String> defaultSounds = {
    ReminderTypeIds.medicine: 'medicine_alert.mp3',
    ReminderTypeIds.sit: 'sit_alert.mp3',
    ReminderTypeIds.sleep: 'sleep_alert.mp3',
    ReminderTypeIds.period: 'period_alert.mp3',
    ReminderTypeIds.eye: 'eye_alert.mp3',
    ReminderTypeIds.water: 'water_alert.mp3',
  };

  /// 默认震动模式
  static const Map<String, List<int>> defaultVibrationPatterns = {
    ReminderTypeIds.medicine: [500, 200, 500, 200, 500],
    ReminderTypeIds.sit: [300, 100, 300, 100, 300],
    ReminderTypeIds.sleep: [1000, 500, 1000],
    ReminderTypeIds.period: [500, 200, 500, 200, 500, 200, 500],
    ReminderTypeIds.eye: [200, 100, 200, 100, 200],
    ReminderTypeIds.water: [400, 200, 400],
  };

  /// 提醒时间范围 (小时)
  static const Map<String, Map<String, int>> defaultTimeRanges = {
    ReminderTypeIds.medicine: {'start': 7, 'end': 22},
    ReminderTypeIds.sit: {'start': 8, 'end': 22},
    ReminderTypeIds.sleep: {'start': 21, 'end': 23},
    ReminderTypeIds.period: {'start': 8, 'end': 22},
    ReminderTypeIds.eye: {'start': 8, 'end': 22},
    ReminderTypeIds.water: {'start': 7, 'end': 23},
  };
}

/// 通知配置
class NotificationConfig {
  NotificationConfig._();

  /// 通知渠道ID
  static const String channelId = 'qingcheng_reminder';

  /// 通知渠道名称
  static const String channelName = '清诚提醒';

  /// 通知渠道描述
  static const String channelDescription = '健康提醒通知';

  /// 通知渠道重要性
  static const int channelImportance = 3; // DEFAULT

  /// 通知优先级
  static const int notificationPriority = 1; // HIGH

  /// 通知图标
  static const String notificationIcon = '@mipmap/ic_launcher';

  /// 通知颜色 (ARGB)
  static const int notificationColor = 0xFF4CAF50; // 绿色
}

/// 方法通道名称
class MethodChannelConfig {
  MethodChannelConfig._();

  /// 主方法通道
  static const String channelName = 'qingcheng_reminder';

  /// 方法名称
  static const String initialize = 'initialize';
  static const String requestPermissions = 'requestPermissions';
  static const String scheduleReminder = 'scheduleReminder';
  static const String cancelReminder = 'cancelReminder';
  static const String getAllReminders = 'getAllReminders';
  static const String getPlatformVersion = 'getPlatformVersion';
}
