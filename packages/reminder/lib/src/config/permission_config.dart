/// 权限配置
///
/// 定义Android和iOS平台的权限配置
library;

/// Android权限配置
class AndroidPermissionConfig {
  AndroidPermissionConfig._();

  // ==================== 必需权限 ====================

  /// 通知权限 (Android 13+)
  static const String postNotifications = 'android.permission.POST_NOTIFICATIONS';

  /// 震动权限
  static const String vibrate = 'android.permission.VIBRATE';

  /// 精确闹钟权限 (Android 12+)
  static const String scheduleExactAlarm = 'android.permission.SCHEDULE_EXACT_ALARM';

  /// 使用精确闹钟权限 (Android 13+)
  static const String useExactAlarm = 'android.permission.USE_EXACT_ALARM';

  /// 前台服务权限
  static const String foregroundService = 'android.permission.FOREGROUND_SERVICE';

  /// 健康类型前台服务权限 (Android 14+)
  static const String foregroundServiceHealth = 'android.permission.FOREGROUND_SERVICE_HEALTH';

  /// 特殊用途前台服务权限 (Android 14+)
  static const String foregroundServiceSpecialUse = 'android.permission.FOREGROUND_SERVICE_SPECIAL_USE';

  /// 开机启动权限
  static const String receiveBootCompleted = 'android.permission.RECEIVE_BOOT_COMPLETED';

  /// 唤醒锁权限
  static const String wakeLock = 'android.permission.WAKE_LOCK';

  /// 完全唤醒锁权限
  static const String fullWakeLock = 'android.permission.FULL_WAKE_LOCK';

  /// 电池优化豁免权限
  static const String requestIgnoreBatteryOptimizations = 'android.permission.REQUEST_IGNORE_BATTERY_OPTIMIZATIONS';

  /// 勿扰模式访问权限
  static const String accessNotificationPolicy = 'android.permission.ACCESS_NOTIFICATION_POLICY';

  /// 音频设置修改权限
  static const String modifyAudioSettings = 'android.permission.MODIFY_AUDIO_SETTINGS';

  // ==================== 可选权限 ====================

  /// 蓝牙连接权限
  static const String bluetoothConnect = 'android.permission.BLUETOOTH_CONNECT';

  /// 读取外部存储权限
  static const String readExternalStorage = 'android.permission.READ_EXTERNAL_STORAGE';

  // ==================== 权限列表 ====================

  /// 所有必需权限
  static const List<String> requiredPermissions = [
    postNotifications,
    vibrate,
    scheduleExactAlarm,
    useExactAlarm,
    foregroundService,
    foregroundServiceHealth,
    foregroundServiceSpecialUse,
    receiveBootCompleted,
    wakeLock,
    fullWakeLock,
    requestIgnoreBatteryOptimizations,
    accessNotificationPolicy,
    modifyAudioSettings,
  ];

  /// 所有可选权限
  static const List<String> optionalPermissions = [
    bluetoothConnect,
    readExternalStorage,
  ];

  /// 运行时权限 (需要用户授权)
  static const List<String> runtimePermissions = [
    postNotifications,
    scheduleExactAlarm,
    useExactAlarm,
    requestIgnoreBatteryOptimizations,
    accessNotificationPolicy,
    bluetoothConnect,
    readExternalStorage,
  ];

  /// 自动授予的权限
  static const List<String> autoGrantedPermissions = [
    vibrate,
    foregroundService,
    foregroundServiceHealth,
    foregroundServiceSpecialUse,
    receiveBootCompleted,
    wakeLock,
    fullWakeLock,
    modifyAudioSettings,
  ];
}

/// iOS权限配置
class iOSPermissionConfig {
  iOSPermissionConfig._();

  // ==================== 后台模式 ====================

  /// 后台获取
  static const String backgroundFetch = 'fetch';

  /// 后台处理
  static const String backgroundProcessing = 'processing';

  /// 远程通知
  static const String remoteNotification = 'remote-notification';

  /// 后台音频
  static const String backgroundAudio = 'audio';

  // ==================== 权限描述 ====================

  /// 通知权限描述
  static const String notificationUsageDescription = '用于发送健康提醒通知，包括吃药、久坐、睡眠、经期、护眼和饮水提醒，帮助您保持健康的生活习惯。';

  /// 提醒事项权限描述
  static const String remindersUsageDescription = '用于设置健康提醒任务，确保您不会错过重要的健康提醒时间。';

  /// 震动权限描述
  static const String vibrationUsageDescription = '用于健康提醒震动反馈，在不打扰他人的情况下提醒您。';

  /// 用户通知权限描述
  static const String userNotificationsUsageDescription = '用于发送健康提醒通知，帮助您按时完成健康任务。';

  // ==================== 后台任务标识符 ====================

  /// 吃药提醒任务ID
  static const String medicineTaskId = 'com.qingcheng.family.reminder.task.medicine';

  /// 久坐提醒任务ID
  static const String sitTaskId = 'com.qingcheng.family.reminder.task.sit';

  /// 睡眠提醒任务ID
  static const String sleepTaskId = 'com.qingcheng.family.reminder.task.sleep';

  /// 经期提醒任务ID
  static const String periodTaskId = 'com.qingcheng.family.reminder.task.period';

  /// 护眼提醒任务ID
  static const String eyeTaskId = 'com.qingcheng.family.reminder.task.eye';

  /// 饮水提醒任务ID
  static const String waterTaskId = 'com.qingcheng.family.reminder.task.water';

  /// 后台刷新任务ID
  static const String backgroundRefreshTaskId = 'com.qingcheng.family.reminder.refresh';

  // ==================== 配置值 ====================

  /// 后台获取最小间隔 (秒)
  static const int minimumBackgroundFetchInterval = 900; // 15分钟

  /// 后台任务超时时间 (秒)
  static const int backgroundTaskTimeout = 30;

  /// 所有后台任务标识符
  static const List<String> backgroundTaskIdentifiers = [
    medicineTaskId,
    sitTaskId,
    sleepTaskId,
    periodTaskId,
    eyeTaskId,
    waterTaskId,
    backgroundRefreshTaskId,
  ];

  /// 所有后台模式
  static const List<String> backgroundModes = [
    backgroundFetch,
    backgroundProcessing,
    remoteNotification,
    backgroundAudio,
  ];
}

/// 权限配置统一接口
class PermissionConfig {
  PermissionConfig._();

  /// 获取平台所需的权限列表
  static List<String> getRequiredPermissions(String platform) {
    switch (platform.toLowerCase()) {
      case 'android':
        return AndroidPermissionConfig.requiredPermissions;
      case 'ios':
        return iOSPermissionConfig.backgroundModes;
      default:
        return [];
    }
  }

  /// 获取可选权限列表
  static List<String> getOptionalPermissions(String platform) {
    switch (platform.toLowerCase()) {
      case 'android':
        return AndroidPermissionConfig.optionalPermissions;
      case 'ios':
        return [];
      default:
        return [];
    }
  }

  /// 检查权限是否为运行时权限
  static bool isRuntimePermission(String platform, String permission) {
    switch (platform.toLowerCase()) {
      case 'android':
        return AndroidPermissionConfig.runtimePermissions.contains(permission);
      case 'ios':
        return true; // iOS所有权限都需要运行时请求
      default:
        return false;
    }
  }
}