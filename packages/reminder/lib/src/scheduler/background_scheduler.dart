import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:workmanager/workmanager.dart';
import 'package:reminder_engine/reminder_engine.dart';
import '../models/reminder_config.dart';
import '../models/reminder_type.dart';
import '../notifications/local_notifications.dart';
import '../utils/reminder_utils.dart';

/// 后台任务回调函数类型
typedef BackgroundTaskCallback = Function(String taskId, Map<String, dynamic>? inputData);

/// 后台调度管理器
///
/// 使用workmanager实现后台任务调度
/// 支持定时任务注册、取消、状态检查
/// 处理Android/iOS平台限制
class BackgroundScheduler {
  BackgroundScheduler._();

  /// 单例实例
  static final BackgroundScheduler _instance = BackgroundScheduler._();
  
  /// 获取单例实例
  static BackgroundScheduler get instance => _instance;

  /// 是否已初始化
  bool _initialized = false;

  /// 后台任务回调
  static BackgroundTaskCallback? _taskCallback;

  /// 默认的任务回调函数
  @pragma('vm:entry-point')
  static Future<void> _defaultTaskCallback(String taskId, Map<String, dynamic>? inputData) async {
    debugPrint('后台任务执行: $taskId');
    
    // 初始化通知
    await LocalNotifications.instance.initialize();
    
    // 解析提醒配置
    if (inputData != null && inputData.containsKey('config')) {
      final configJson = jsonDecode(inputData['config'] as String) as Map<String, dynamic>;
      final config = ReminderConfig.fromJson(configJson);

      // 每月提醒：每日任务触发时校验日期，避免"每月"变成"每天"
      if (config.repeatType == ReminderRepeatType.MONTHLY) {
        final dayOfMonth = config.dayOfMonth ?? DateTime.now().day;
        if (DateTime.now().day != dayOfMonth) {
          debugPrint('[BackgroundScheduler] 每月提醒今日(${DateTime.now().day})非目标日($dayOfMonth)，跳过');
          return;
        }
      }

      // 发送通知 + 系统级能力（震动/WiFi/屏幕/勿扰）
      final caps = ReminderCapabilities.instance;
      final isEye = config.type == ReminderType.EYE;
      final isSit = config.type == ReminderType.SIT;

      if (isEye) {
        // 护眼提醒：断 WiFi + 调暗屏幕 + 震动 + 通知
        await caps.eyeBreakReminder(
          message: config.body.isNotEmpty ? config.body : '该休息眼睛了',
        );
      } else if (isSit) {
        // 久坐提醒：震动 + 通知
        await caps.sitReminder(
          message: config.body.isNotEmpty ? config.body : '该起来活动一下了',
        );
      } else {
        // 吃药/睡眠/经期：震动 + 通知
        await caps.vibrate(pattern: Int64List.fromList([0, 500, 200, 500]));
        await LocalNotifications.instance.showNotification(
          id: config.type.index + 1,
          title: config.title.isNotEmpty ? config.title : config.type.defaultTitle,
          body: config.body.isNotEmpty ? config.body : config.type.defaultBody,
          config: config,
          payload: jsonEncode({'type': config.type.id}),
        );
      }
    }
  }

  /// 后台任务执行器（workmanager回调）
  @pragma('vm:entry-point')
  static Future<void> callbackDispatcher() async {
    Workmanager().executeTask((task, inputData) async {
      debugPrint('后台任务开始执行: $task');
      
      try {
        // 调用任务回调
        if (_taskCallback != null) {
          await _taskCallback!(task, inputData);
        } else {
          await _defaultTaskCallback(task, inputData);
        }
        
        debugPrint('后台任务执行成功: $task');
        return Future.value(true);
      } catch (e) {
        debugPrint('后台任务执行失败: $task, 错误: $e');
        return Future.value(false);
      }
    });
  }

  /// 初始化后台调度器
  ///
  /// [taskCallback] 自定义任务回调（可选）
  /// 返回是否初始化成功
  Future<bool> initialize({
    BackgroundTaskCallback? taskCallback,
  }) async {
    if (_initialized) {
      return true;
    }

    if (kIsWeb) {
      debugPrint('Web平台不支持后台任务');
      return false;
    }

    if (!ReminderUtils.isBackgroundTaskSupported) {
      debugPrint('当前平台不支持后台任务');
      return false;
    }

    // 保存自定义回调
    _taskCallback = taskCallback;

    try {
      await Workmanager().initialize(
        callbackDispatcher,
        isInDebugMode: kDebugMode,
      );

      _initialized = true;
      debugPrint('后台调度器初始化成功');
      return true;
    } catch (e) {
      debugPrint('后台调度器初始化失败: $e');
      return false;
    }
  }

  /// 注册一次性后台任务
  ///
  /// [taskId] 任务ID
  /// [config] 提醒配置
  /// [delay] 延迟时间
  /// 返回是否注册成功
  Future<bool> registerOneTimeTask({
    required String taskId,
    required ReminderConfig config,
    Duration delay = Duration.zero,
  }) async {
    if (!_initialized) {
      debugPrint('后台调度器未初始化');
      return false;
    }

    if (!config.enabled) {
      debugPrint('提醒已禁用: ${config.type.displayName}');
      return false;
    }

    try {
      final inputData = {
        'config': jsonEncode(config.toJson()),
        'taskId': taskId,
      };

      await Workmanager().registerOneOffTask(
        taskId,
        taskId,
        initialDelay: delay,
        inputData: inputData,
        constraints: Constraints(
          networkType: NetworkType.notRequired,
          requiresBatteryNotLow: false,
          requiresCharging: false,
          requiresDeviceIdle: false,
          requiresStorageNotLow: false,
        ),
        existingWorkPolicy: ExistingWorkPolicy.replace,
        backoffPolicy: BackoffPolicy.linear,
        backoffPolicyDelay: const Duration(seconds: 10),
      );

      debugPrint('注册一次性后台任务成功: $taskId, 延迟: ${delay.inMinutes}分钟');
      return true;
    } catch (e) {
      debugPrint('注册一次性后台任务失败: $taskId, 错误: $e');
      return false;
    }
  }

  /// 注册周期性后台任务
  ///
  /// [taskId] 任务ID
  /// [config] 提醒配置
  /// [frequency] 执行频率
  /// 返回是否注册成功
  Future<bool> registerPeriodicTask({
    required String taskId,
    required ReminderConfig config,
    Duration? frequency,
  }) async {
    if (!_initialized) {
      debugPrint('后台调度器未初始化');
      return false;
    }

    if (!config.enabled) {
      debugPrint('提醒已禁用: ${config.type.displayName}');
      return false;
    }

    // 检查频率是否满足平台限制
    final minInterval = ReminderUtils.minBackgroundTaskInterval;
    Duration taskFrequency = frequency ?? const Duration(minutes: 15);
    
    if (taskFrequency.inMinutes < minInterval) {
      debugPrint('任务频率低于平台最小间隔($minInterval分钟)，调整为最小间隔');
      taskFrequency = Duration(minutes: minInterval);
    }

    try {
      final inputData = {
        'config': jsonEncode(config.toJson()),
        'taskId': taskId,
      };

      await Workmanager().registerPeriodicTask(
        taskId,
        taskId,
        frequency: taskFrequency,
        initialDelay: Duration.zero,
        inputData: inputData,
        constraints: Constraints(
          networkType: NetworkType.notRequired,
          requiresBatteryNotLow: false,
          requiresCharging: false,
          requiresDeviceIdle: false,
          requiresStorageNotLow: false,
        ),
        existingWorkPolicy: ExistingPeriodicWorkPolicy.replace,
        backoffPolicy: BackoffPolicy.linear,
        backoffPolicyDelay: const Duration(seconds: 10),
      );

      debugPrint('注册周期性后台任务成功: $taskId, 频率: ${taskFrequency.inMinutes}分钟');
      return true;
    } catch (e) {
      debugPrint('注册周期性后台任务失败: $taskId, 错误: $e');
      return false;
    }
  }

  /// 取消后台任务
  ///
  /// [taskId] 任务ID
  Future<void> cancelTask(String taskId) async {
    try {
      await Workmanager().cancelByUniqueName(taskId);
      debugPrint('取消后台任务: $taskId');
    } catch (e) {
      debugPrint('取消后台任务失败: $taskId, 错误: $e');
    }
  }

  /// 取消所有后台任务
  Future<void> cancelAllTasks() async {
    try {
      await Workmanager().cancelAll();
      debugPrint('取消所有后台任务');
    } catch (e) {
      debugPrint('取消所有后台任务失败: $e');
    }
  }

  /// 取消指定类型的所有任务
  ///
  /// [type] 提醒类型
  Future<void> cancelTasksByType(ReminderType type) async {
    await cancelTask(_getTaskId(type));
  }

  /// 注册提醒任务
  ///
  /// 根据配置自动选择一次性或周期性任务
  /// [config] 提醒配置
  /// 返回是否注册成功
  Future<bool> registerReminderTask(ReminderConfig config) async {
    final taskId = _getTaskId(config.type);

    switch (config.repeatType) {
      case ReminderRepeatType.NONE:
        // 一次性提醒
        final nextTime = ReminderUtils.calculateNextReminderTime(config);
        if (nextTime != null) {
          final delay = nextTime.difference(DateTime.now());
          if (delay.isNegative) {
            return false;
          }
          return await registerOneTimeTask(
            taskId: taskId,
            config: config,
            delay: delay,
          );
        }
        return false;

      case ReminderRepeatType.DAILY:
        // 每日提醒
        return await registerPeriodicTask(
          taskId: taskId,
          config: config,
          frequency: const Duration(days: 1),
        );

      case ReminderRepeatType.WEEKLY:
        // 每周提醒
        return await registerPeriodicTask(
          taskId: taskId,
          config: config,
          frequency: const Duration(days: 7),
        );

      case ReminderRepeatType.MONTHLY:
        // 每月提醒 - 使用每日任务检查
        return await registerPeriodicTask(
          taskId: taskId,
          config: config,
          frequency: const Duration(days: 1),
        );

      case ReminderRepeatType.CUSTOM_INTERVAL:
        // 自定义间隔
        if (config.customIntervalMinutes != null) {
          final interval = Duration(minutes: config.customIntervalMinutes!);
          return await registerPeriodicTask(
            taskId: taskId,
            config: config,
            frequency: interval,
          );
        }
        return false;
    }
  }

  /// 更新提醒任务
  ///
  /// 先取消旧任务，再注册新任务
  /// [config] 新的提醒配置
  Future<bool> updateReminderTask(ReminderConfig config) async {
    await cancelTasksByType(config.type);
    return await registerReminderTask(config);
  }

  /// 获取任务ID
  ///
  /// [type] 提醒类型
  static String _getTaskId(ReminderType type) {
    return 'reminder_${type.id}';
  }

  /// 检查后台调度器是否已初始化
  bool get isInitialized => _initialized;

  /// 检查平台是否支持后台任务
  bool get isSupported => ReminderUtils.isBackgroundTaskSupported;
}