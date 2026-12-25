import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:storage/storage.dart';
import '../models/reminder_config.dart';
import '../models/reminder_type.dart';
import '../notifications/local_notifications.dart';
import '../permissions/reminder_permissions.dart';
import '../scheduler/background_scheduler.dart';
import '../utils/reminder_utils.dart';

/// 提醒服务
///
/// 提供六大健康提醒服务的统一接口
/// 整合权限管理、本地通知、后台调度功能
class ReminderService {
  ReminderService._();

  /// 单例实例
  static final ReminderService _instance = ReminderService._();
  
  /// 获取单例实例
  static ReminderService get instance => _instance;

  /// 提醒配置缓存
  final Map<ReminderType, ReminderConfig> _configCache = {};

  /// 是否已初始化
  bool _initialized = false;

  /// 通知点击流控制器
  final StreamController<String?> _notificationClickController = 
      StreamController<String?>.broadcast();

  /// 通知点击事件流
  Stream<String?> get onNotificationClick => _notificationClickController.stream;

  /// 初始化提醒服务
  ///
  /// 必须在使用其他方法前调用
  /// [requestPermissionsOnInit] 是否在初始化时请求权限（默认true）
  /// 返回是否初始化成功
  Future<bool> initialize({bool requestPermissionsOnInit = true}) async {
    if (_initialized) {
      return true;
    }

    debugPrint('开始初始化提醒服务...');

    try {
      // 初始化本地通知
      final notificationInitialized = await LocalNotifications.instance.initialize(
        onNotificationClick: (payload) {
          _notificationClickController.add(payload);
        },
      );

      if (!notificationInitialized) {
        debugPrint('本地通知初始化失败');
        return false;
      }

      // 初始化后台调度器
      final schedulerInitialized = await BackgroundScheduler.instance.initialize();

      if (!schedulerInitialized) {
        debugPrint('后台调度器初始化失败');
        // 继续执行，允许使用基本通知功能
      }

      // 请求权限
      if (requestPermissionsOnInit) {
        await requestAllPermissions();
      }

      // 加载配置（优先恢复已保存配置）
      await _loadDefaultConfigs();

      _initialized = true;
      debugPrint('提醒服务初始化成功');
      return true;
    } catch (e) {
      debugPrint('提醒服务初始化失败: $e');
      return false;
    }
  }

  /// 加载默认配置
  ///
  /// 优先从家族存储恢复上次保存的配置（重启后不回退默认值），
  /// 缺失的类型才用默认值补齐。
  Future<void> _loadDefaultConfigs() async {
    for (final type in ReminderType.values) {
      final raw = QingChengStorage.instance.getFamilyData<String>(
        'reminder_config_${type.id}',
      );
      if (raw != null) {
        try {
          _configCache[type] =
              ReminderConfig.fromJson(jsonDecode(raw) as Map<String, dynamic>);
        } catch (e) {
          debugPrint('[ReminderService] 恢复配置失败 ${type.id}: $e');
          _configCache[type] = ReminderConfig.defaultFor(type);
        }
      } else {
        _configCache[type] = ReminderConfig.defaultFor(type);
      }
    }
  }

  /// 持久化配置到家族存储
  Future<void> _persistConfig(ReminderConfig config) async {
    try {
      await QingChengStorage.instance.setFamilyData(
        'reminder_config_${config.type.id}',
        jsonEncode(config.toJson()),
      );
    } catch (e) {
      debugPrint('[ReminderService] 配置持久化失败: $e');
    }
  }

  /// 请求所有必需权限
  Future<bool> requestAllPermissions() async {
    return await ReminderPermissions.instance.requestAllPermissions();
  }

  /// 检查所有必需权限
  Future<bool> hasAllPermissions() async {
    return await ReminderPermissions.instance.hasAllRequiredPermissions();
  }

  /// 获取提醒配置
  ///
  /// [type] 提醒类型
  ReminderConfig getConfig(ReminderType type) {
    return _configCache[type] ?? ReminderConfig.defaultFor(type);
  }

  /// 更新提醒配置
  ///
  /// [config] 新的配置
  Future<bool> updateConfig(ReminderConfig config) async {
    _configCache[config.type] = config;
    await _persistConfig(config);

    // 如果已启用，更新后台任务
    if (config.enabled) {
      return await BackgroundScheduler.instance.updateReminderTask(config);
    } else {
      // 如果禁用，取消后台任务
      await BackgroundScheduler.instance.cancelTasksByType(config.type);
    }

    return true;
  }

  /// 吃药提醒
  ///
  /// [config] 提醒配置（可选，使用默认配置）
  /// 返回是否设置成功
  Future<bool> medicineReminder({ReminderConfig? config}) async {
    var reminderConfig = config ?? _createDefaultConfig(ReminderType.MEDICINE);
    
    if (reminderConfig.type != ReminderType.MEDICINE) {
      debugPrint('警告: 配置类型不匹配，已自动修正为MEDICINE');
      reminderConfig = reminderConfig.copyWith(type: ReminderType.MEDICINE);
    }

    return await _setupReminder(reminderConfig);
  }

  /// 久坐提醒
  ///
  /// [config] 提醒配置（可选，使用默认配置）
  /// [intervalMinutes] 间隔分钟数（可选，默认60分钟）
  /// 返回是否设置成功
  Future<bool> sitReminder({ReminderConfig? config, int intervalMinutes = 60}) async {
    var reminderConfig = config ?? _createDefaultConfig(ReminderType.SIT);
    
    // 对于久坐提醒，使用自定义间隔
    if (config == null) {
      reminderConfig = reminderConfig.copyWith(
        repeatType: ReminderRepeatType.CUSTOM_INTERVAL,
        customIntervalMinutes: intervalMinutes,
      );
    }

    return await _setupReminder(reminderConfig);
  }

  /// 睡眠提醒
  ///
  /// [config] 提醒配置（可选，使用默认配置）
  /// [hour] 提醒小时（可选）
  /// [minute] 提醒分钟（可选）
  /// 返回是否设置成功
  Future<bool> sleepReminder({ReminderConfig? config, int? hour, int? minute}) async {
    var reminderConfig = config ?? _createDefaultConfig(ReminderType.SLEEP);
    
    if (hour != null || minute != null) {
      reminderConfig = reminderConfig.copyWith(
        hour: hour ?? reminderConfig.hour,
        minute: minute ?? reminderConfig.minute,
      );
    }

    return await _setupReminder(reminderConfig);
  }

  /// 经期提醒
  ///
  /// [config] 提醒配置（可选，使用默认配置）
  /// [cycleDays] 经期周期天数（可选）
  /// 返回是否设置成功
  Future<bool> periodReminder({ReminderConfig? config, int? cycleDays}) async {
    var reminderConfig = config ?? _createDefaultConfig(ReminderType.PERIOD);
    
    // 经期提醒通常需要自定义数据来跟踪周期
    if (cycleDays != null) {
      reminderConfig = reminderConfig.copyWith(
        customData: {'cycleDays': cycleDays},
      );
    }

    return await _setupReminder(reminderConfig);
  }

  /// 护眼提醒
  ///
  /// [config] 提醒配置（可选，使用默认配置）
  /// [intervalMinutes] 间隔分钟数（可选，默认45分钟）
  /// 返回是否设置成功
  Future<bool> eyeReminder({ReminderConfig? config, int intervalMinutes = 45}) async {
    var reminderConfig = config ?? _createDefaultConfig(ReminderType.EYE);
    
    // 对于护眼提醒，使用自定义间隔
    if (config == null) {
      reminderConfig = reminderConfig.copyWith(
        repeatType: ReminderRepeatType.CUSTOM_INTERVAL,
        customIntervalMinutes: intervalMinutes,
      );
    }

    return await _setupReminder(reminderConfig);
  }

  /// 饮水提醒
  ///
  /// [config] 提醒配置（可选，使用默认配置）
  /// [intervalMinutes] 间隔分钟数（可选，默认120分钟）
  /// 返回是否设置成功
  Future<bool> waterReminder({ReminderConfig? config, int intervalMinutes = 120}) async {
    var reminderConfig = config ?? _createDefaultConfig(ReminderType.WATER);
    
    // 对于饮水提醒，使用自定义间隔
    if (config == null) {
      reminderConfig = reminderConfig.copyWith(
        repeatType: ReminderRepeatType.CUSTOM_INTERVAL,
        customIntervalMinutes: intervalMinutes,
      );
    }

    return await _setupReminder(reminderConfig);
  }

  /// 设置提醒（内部方法）
  Future<bool> _setupReminder(ReminderConfig config) async {
    // 检查权限
    if (!await hasAllPermissions()) {
      final granted = await requestAllPermissions();
      if (!granted) {
        debugPrint('权限不足，无法设置提醒');
        return false;
      }
    }

    // 保存配置
    _configCache[config.type] = config;
    await _persistConfig(config);

    // 注册后台任务
    if (config.enabled) {
      return await BackgroundScheduler.instance.registerReminderTask(config);
    } else {
      await BackgroundScheduler.instance.cancelTasksByType(config.type);
      return true;
    }
  }

  /// 创建默认配置
  ReminderConfig _createDefaultConfig(ReminderType type) {
    return ReminderUtils.getDefaultConfig(type);
  }

  /// 立即发送测试通知
  ///
  /// [type] 提醒类型
  /// [title] 标题（可选）
  /// [body] 内容（可选）
  Future<bool> sendTestNotification(
    ReminderType type, {
    String? title,
    String? body,
  }) async {
    final config = getConfig(type);
    
    return await LocalNotifications.instance.showNotification(
      id: type.index + 1,
      title: title ?? (config.title.isNotEmpty ? config.title : type.defaultTitle),
      body: body ?? (config.body.isNotEmpty ? config.body : type.defaultBody),
      config: config,
      payload: jsonEncode({'type': type.id}),
    );
  }

  /// 取消指定类型的提醒
  ///
  /// [type] 提醒类型
  Future<void> cancelReminder(ReminderType type) async {
    // 取消后台任务
    await BackgroundScheduler.instance.cancelTasksByType(type);
    
    // 取消通知
    await LocalNotifications.instance.cancelNotification(type.index + 1);
    
    // 更新配置为禁用状态
    final config = getConfig(type);
    _configCache[type] = config.copyWith(enabled: false);
  }

  /// 取消所有提醒
  Future<void> cancelAllReminders() async {
    for (final type in ReminderType.values) {
      await cancelReminder(type);
    }
  }

  /// 启用指定类型的提醒
  ///
  /// [type] 提醒类型
  Future<bool> enableReminder(ReminderType type) async {
    final config = getConfig(type);
    return await updateConfig(config.copyWith(enabled: true));
  }

  /// 禁用指定类型的提醒
  ///
  /// [type] 提醒类型
  Future<bool> disableReminder(ReminderType type) async {
    final config = getConfig(type);
    return await updateConfig(config.copyWith(enabled: false));
  }

  /// 检查提醒是否启用
  ///
  /// [type] 提醒类型
  bool isReminderEnabled(ReminderType type) {
    return getConfig(type).enabled;
  }

  /// 获取下次提醒时间
  ///
  /// [type] 提醒类型
  DateTime? getNextReminderTime(ReminderType type) {
    return ReminderUtils.calculateNextReminderTime(getConfig(type));
  }

  /// 获取距离下次提醒的时间
  ///
  /// [type] 提醒类型
  Duration? getTimeUntilNextReminder(ReminderType type) {
    return ReminderUtils.calculateTimeUntilNextReminder(getConfig(type));
  }

  /// 获取所有提醒状态
  Map<ReminderType, bool> getAllReminderStatus() {
    final status = <ReminderType, bool>{};
    for (final type in ReminderType.values) {
      status[type] = isReminderEnabled(type);
    }
    return status;
  }

  /// 释放资源
  void dispose() {
    _notificationClickController.close();
    _configCache.clear();
    _initialized = false;
  }

  /// 检查服务是否已初始化
  bool get isInitialized => _initialized;
}