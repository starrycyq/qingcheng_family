/// 后台任务配置
///
/// 定义所有后台提醒任务的唯一标识符和配置
library;

/// 后台任务配置类
class BackgroundTaskConfig {
  BackgroundTaskConfig._();

  // ==================== 后台任务标识符 ====================

  /// 吃药提醒任务ID
  static const String medicineReminderTask = 'com.qingcheng.family.reminder.task.medicine';

  /// 久坐提醒任务ID
  static const String sitReminderTask = 'com.qingcheng.family.reminder.task.sit';

  /// 睡眠提醒任务ID
  static const String sleepReminderTask = 'com.qingcheng.family.reminder.task.sleep';

  /// 经期提醒任务ID
  static const String periodReminderTask = 'com.qingcheng.family.reminder.task.period';

  /// 护眼提醒任务ID
  static const String eyeReminderTask = 'com.qingcheng.family.reminder.task.eye';

  /// 饮水提醒任务ID
  static const String waterReminderTask = 'com.qingcheng.family.reminder.task.water';

  /// 后台刷新任务ID
  static const String backgroundRefreshTask = 'com.qingcheng.family.reminder.refresh';

  // ==================== 任务配置 ====================

  /// 所有后台任务ID列表
  static const List<String> allTaskIds = [
    medicineReminderTask,
    sitReminderTask,
    sleepReminderTask,
    periodReminderTask,
    eyeReminderTask,
    waterReminderTask,
    backgroundRefreshTask,
  ];

  /// 默认任务间隔（分钟）
  static const int defaultTaskIntervalMinutes = 15;

  /// 最小任务间隔（分钟）- Android WorkManager限制
  static const int minTaskIntervalMinutes = 15;

  /// 最大任务间隔（分钟）
  static const int maxTaskIntervalMinutes = 1440; // 24小时

  /// 后台获取最小间隔（秒）- iOS
  static const int minimumBackgroundFetchInterval = 900; // 15分钟

  /// 后台任务超时时间（秒）
  static const int backgroundTaskTimeout = 30;

  // ==================== 提醒类型映射 ====================

  /// 提醒类型到任务ID的映射
  static const Map<String, String> reminderTypeToTaskId = {
    'medicine': medicineReminderTask,
    'sit': sitReminderTask,
    'sleep': sleepReminderTask,
    'period': periodReminderTask,
    'eye': eyeReminderTask,
    'water': waterReminderTask,
  };

  /// 任务ID到提醒类型的映射
  static const Map<String, String> taskIdToReminderType = {
    medicineReminderTask: 'medicine',
    sitReminderTask: 'sit',
    sleepReminderTask: 'sleep',
    periodReminderTask: 'period',
    eyeReminderTask: 'eye',
    waterReminderTask: 'water',
  };

  // ==================== WorkManager配置 ====================

  /// WorkManager任务约束
  static const Map<String, dynamic> workManagerConstraints = {
    'requiresBatteryNotLow': false,
    'requiresStorageNotLow': false,
    'requiresCharging': false,
    'requiresDeviceIdle': false,
    'requiresNetworkType': 'not_required',
  };

  /// WorkManager任务配置
  static const Map<String, dynamic> workManagerConfig = {
    'initialDelay': 0,
    'constraints': workManagerConstraints,
    'backoffPolicy': 'exponential',
    'backoffDelay': 30000, // 30秒
  };

  // ==================== 辅助方法 ====================

  /// 获取提醒类型的任务ID
  static String? getTaskIdForReminderType(String reminderType) {
    return reminderTypeToTaskId[reminderType];
  }

  /// 获取任务ID的提醒类型
  static String? getReminderTypeForTaskId(String taskId) {
    return taskIdToReminderType[taskId];
  }

  /// 验证任务ID是否有效
  static bool isValidTaskId(String taskId) {
    return allTaskIds.contains(taskId);
  }

  /// 获取所有提醒任务ID（不包括刷新任务）
  static List<String> getReminderTaskIds() {
    return [
      medicineReminderTask,
      sitReminderTask,
      sleepReminderTask,
      periodReminderTask,
      eyeReminderTask,
      waterReminderTask,
    ];
  }
}