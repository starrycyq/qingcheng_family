import 'dart:io';
import 'package:flutter/foundation.dart';
import '../models/reminder_type.dart';
import '../models/reminder_config.dart';

/// 提醒工具类
///
/// 提供时间处理、声音管理、震动模式管理等工具方法
class ReminderUtils {
  ReminderUtils._();

  /// 计算下一次提醒时间
  ///
  /// [config] 提醒配置
  /// 返回下一次提醒的DateTime，如果无法计算则返回null
  static DateTime? calculateNextReminderTime(ReminderConfig config) {
    if (!config.enabled) {
      return null;
    }

    final now = DateTime.now();
    DateTime nextTime = DateTime(
      now.year,
      now.month,
      now.day,
      config.hour,
      config.minute,
    );

    // 如果今天的提醒时间已过，从明天开始计算
    if (nextTime.isBefore(now) || nextTime.isAtSameMomentAs(now)) {
      nextTime = nextTime.add(const Duration(days: 1));
    }

    // 根据重复类型调整时间
    switch (config.repeatType) {
      case ReminderRepeatType.NONE:
        // 不重复，只提醒一次
        if (nextTime.isBefore(now)) {
          return null;
        }
        break;

      case ReminderRepeatType.DAILY:
        // 每天，不需要调整
        break;

      case ReminderRepeatType.WEEKLY:
        // 每周
        if (config.weekDays != null && config.weekDays!.isNotEmpty) {
          nextTime = _findNextWeekDay(nextTime, config.weekDays!);
        }
        break;

      case ReminderRepeatType.MONTHLY:
        // 每月
        if (config.dayOfMonth != null) {
          nextTime = _findNextMonthDay(nextTime, config.dayOfMonth!);
        }
        break;

      case ReminderRepeatType.CUSTOM_INTERVAL:
        // 自定义间隔
        if (config.customIntervalMinutes != null) {
          nextTime = now.add(Duration(minutes: config.customIntervalMinutes!));
        }
        break;
    }

    // 检查开始日期
    if (config.startDate != null && nextTime.isBefore(config.startDate!)) {
      nextTime = DateTime(
        config.startDate!.year,
        config.startDate!.month,
        config.startDate!.day,
        config.hour,
        config.minute,
      );
    }

    // 检查结束日期
    if (config.endDate != null && nextTime.isAfter(config.endDate!)) {
      return null;
    }

    return nextTime;
  }

  /// 查找下一个符合指定星期的日期
  static DateTime _findNextWeekDay(DateTime from, List<int> weekDays) {
    weekDays.sort();
    int currentWeekDay = from.weekday;

    // 查找今天之后的第一个匹配的星期
    for (int day in weekDays) {
      if (day > currentWeekDay) {
        return from.add(Duration(days: day - currentWeekDay));
      }
    }

    // 如果没有找到，则跳到下周的第一个匹配星期
    int daysUntilNext = (7 - currentWeekDay) + weekDays.first;
    return from.add(Duration(days: daysUntilNext));
  }

  /// 查找下一个符合指定日期的月份
  static DateTime _findNextMonthDay(DateTime from, int dayOfMonth) {
    DateTime next = DateTime(from.year, from.month, dayOfMonth, from.hour, from.minute);

    if (next.isBefore(from) || next.isAtSameMomentAs(from)) {
      // 如果本月该日期已过，移到下个月
      if (from.month == 12) {
        next = DateTime(from.year + 1, 1, dayOfMonth, from.hour, from.minute);
      } else {
        next = DateTime(from.year, from.month + 1, dayOfMonth, from.hour, from.minute);
      }
    }

    return next;
  }

  /// 计算距离下次提醒的时间间隔
  ///
  /// [config] 提醒配置
  /// 返回时间间隔，如果无法计算则返回null
  static Duration? calculateTimeUntilNextReminder(ReminderConfig config) {
    final nextTime = calculateNextReminderTime(config);
    if (nextTime == null) {
      return null;
    }
    return nextTime.difference(DateTime.now());
  }

  /// 格式化时间显示
  ///
  /// [hour] 小时
  /// [minute] 分钟
  /// 返回格式化的时间字符串，如 "08:30"
  static String formatTime(int hour, int minute) {
    return '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
  }

  /// 格式化持续时间显示
  ///
  /// [duration] 持续时间
  /// 返回人类可读的时间描述，如 "2小时30分钟"
  static String formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;
    final seconds = duration.inSeconds % 60;

    final parts = <String>[];
    if (hours > 0) {
      parts.add('$hours小时');
    }
    if (minutes > 0) {
      parts.add('$minutes分钟');
    }
    if (seconds > 0 && hours == 0) {
      parts.add('$seconds秒');
    }

    return parts.isEmpty ? '0秒' : parts.join('');
  }

  /// 获取提醒类型的声音文件名
  ///
  /// [type] 提醒类型
  /// 返回声音文件名（不含扩展名）
  static String getSoundFileName(ReminderType type) {
    switch (type) {
      case ReminderType.MEDICINE:
        return 'medicine_reminder';
      case ReminderType.SIT:
        return 'sit_reminder';
      case ReminderType.SLEEP:
        return 'sleep_reminder';
      case ReminderType.PERIOD:
        return 'period_reminder';
      case ReminderType.EYE:
        return 'eye_reminder';
      case ReminderType.WATER:
        return 'water_reminder';
    }
  }

  /// 获取提醒类型的震动模式
  ///
  /// [type] 提醒类型
  /// 返回震动模式（毫秒数组）
  static List<int> getVibrationPattern(ReminderType type) {
    switch (type) {
      case ReminderType.MEDICINE:
        // 三次短震动：震动0.5秒，停0.2秒，震动0.5秒，停0.2秒，震动0.5秒
        return [0, 500, 200, 500, 200, 500];
      case ReminderType.SIT:
        // 一次长震动：震动1秒
        return [0, 1000];
      case ReminderType.SLEEP:
        // 连续短震动：四次0.3秒震动，间隔0.1秒
        return [0, 300, 100, 300, 100, 300, 100, 300];
      case ReminderType.PERIOD:
        // 两次中长震动：震动0.8秒，停0.2秒，震动0.8秒
        return [0, 800, 200, 800];
      case ReminderType.EYE:
        // 两次短震动：震动0.4秒，停0.2秒，震动0.4秒
        return [0, 400, 200, 400];
      case ReminderType.WATER:
        // 三次短震动：三次0.3秒震动，间隔0.1秒
        return [0, 300, 100, 300, 100, 300];
    }
  }

  /// 获取提醒类型的默认配置
  ///
  /// [type] 提醒类型
  /// [hour] 小时（可选）
  /// [minute] 分钟（可选）
  /// 返回默认配置
  static ReminderConfig getDefaultConfig(
    ReminderType type, {
    int? hour,
    int? minute,
  }) {
    int defaultHour = 8;
    int defaultMinute = 0;

    switch (type) {
      case ReminderType.MEDICINE:
        defaultHour = 8;
        defaultMinute = 0;
        break;
      case ReminderType.SIT:
        defaultHour = 10;
        defaultMinute = 0;
        break;
      case ReminderType.SLEEP:
        defaultHour = 22;
        defaultMinute = 0;
        break;
      case ReminderType.PERIOD:
        defaultHour = 8;
        defaultMinute = 0;
        break;
      case ReminderType.EYE:
        defaultHour = 14;
        defaultMinute = 0;
        break;
      case ReminderType.WATER:
        defaultHour = 9;
        defaultMinute = 0;
        break;
    }

    return ReminderConfig(
      type: type,
      hour: hour ?? defaultHour,
      minute: minute ?? defaultMinute,
      title: type.defaultTitle,
      body: type.defaultBody,
      vibrationPattern: getVibrationPattern(type),
      channelId: '${type.id}_channel',
      channelName: type.displayName,
      channelDescription: type.description,
    );
  }

  /// 检查当前平台是否支持后台任务
  static bool get isBackgroundTaskSupported {
    if (kIsWeb) {
      return false;
    }
    return Platform.isAndroid || Platform.isIOS;
  }

  /// 检查当前平台是否支持精确闹钟
  static bool get isExactAlarmSupported {
    if (kIsWeb) {
      return false;
    }
    return Platform.isAndroid;
  }

  /// 检查当前平台是否支持震动
  static bool get isVibrationSupported {
    if (kIsWeb) {
      return false;
    }
    return Platform.isAndroid || Platform.isIOS;
  }

  /// 检查当前平台是否支持自定义声音
  static bool get isCustomSoundSupported {
    if (kIsWeb) {
      return false;
    }
    return Platform.isAndroid || Platform.isIOS;
  }

  /// 获取平台名称
  static String get platformName {
    if (kIsWeb) {
      return 'Web';
    }
    if (Platform.isAndroid) {
      return 'Android';
    }
    if (Platform.isIOS) {
      return 'iOS';
    }
    if (Platform.isWindows) {
      return 'Windows';
    }
    if (Platform.isMacOS) {
      return 'macOS';
    }
    if (Platform.isLinux) {
      return 'Linux';
    }
    return 'Unknown';
  }

  /// 获取最小后台任务间隔（分钟）
  ///
  /// iOS限制最小15分钟，Android无限制
  static int get minBackgroundTaskInterval {
    if (kIsWeb) {
      return 0;
    }
    if (Platform.isIOS) {
      return 15;
    }
    return 1;
  }

  /// 验证提醒时间是否有效
  ///
  /// [hour] 小时 (0-23)
  /// [minute] 分钟 (0-59)
  static bool isValidTime(int hour, int minute) {
    return hour >= 0 && hour < 24 && minute >= 0 && minute < 60;
  }

  /// 验证间隔时间是否有效
  ///
  /// [intervalMinutes] 间隔分钟数
  /// [respectPlatformLimit] 是否遵守平台限制
  static bool isValidInterval(int intervalMinutes, {bool respectPlatformLimit = true}) {
    if (intervalMinutes <= 0) {
      return false;
    }
    if (respectPlatformLimit) {
      return intervalMinutes >= minBackgroundTaskInterval;
    }
    return true;
  }
}