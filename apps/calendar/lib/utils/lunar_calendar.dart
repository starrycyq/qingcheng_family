/// 农历计算工具 - 移植自Android原生版
/// 支持1900-2100年
library;

import 'dart:math';
import 'package:flutter/material.dart';

class LunarCalendar {
  LunarCalendar._();

  static const List<int> _lunarInfo = [
    0x04bd8, 0x04ae0, 0x0a570, 0x054d5, 0x0d260, 0x0d950, 0x16554, 0x056a0, 0x09ad0, 0x055d2,
    0x04ae0, 0x0a5b6, 0x0a4d0, 0x0d250, 0x1d255, 0x0b540, 0x0d6a0, 0x0ada2, 0x095b0, 0x14977,
    0x04970, 0x0a4b0, 0x0b4b5, 0x06a50, 0x06d40, 0x1ab54, 0x02b60, 0x09570, 0x052f2, 0x04970,
    0x06566, 0x0d4a0, 0x0ea50, 0x06e95, 0x05ad0, 0x02b60, 0x186e3, 0x092e0, 0x1c8d7, 0x0c950,
    0x0d4a0, 0x1d8a6, 0x0b550, 0x056a0, 0x1a5b4, 0x025d0, 0x092d0, 0x0d2b2, 0x0a950, 0x0b557,
    0x06ca0, 0x0b550, 0x15355, 0x04da0, 0x0a5b0, 0x14573, 0x052b0, 0x0a9a8, 0x0e950, 0x06aa0,
    0x0aea6, 0x0ab50, 0x04b60, 0x0aae4, 0x0a570, 0x05260, 0x0f263, 0x0d950, 0x05b57, 0x056a0,
    0x096d0, 0x04dd5, 0x04ad0, 0x0a4d0, 0x0d4d4, 0x0d250, 0x0d558, 0x0b540, 0x0b6a0, 0x195a6,
    0x095b0, 0x049b0, 0x0a974, 0x0a4b0, 0x0b27a, 0x06a50, 0x06d40, 0x0af46, 0x0ab60, 0x09570,
    0x04af5, 0x04970, 0x064b0, 0x074a3, 0x0ea50, 0x06b58, 0x05ac0, 0x0ab60, 0x096d5, 0x092e0,
    0x0c960, 0x0d954, 0x0d4a0, 0x0da50, 0x07552, 0x056a0, 0x0abb7, 0x025d0, 0x092d0, 0x0cab5,
    0x0a950, 0x0b4a0, 0x0baa4, 0x0ad50, 0x055d9, 0x04ba0, 0x0a5b0, 0x15176, 0x052b0, 0x0a930,
    0x07954, 0x06aa0, 0x0ad50, 0x05b52, 0x04b60, 0x0a6e6, 0x0a4e0, 0x0d260, 0x0ea65, 0x0d530,
    0x05aa0, 0x076a3, 0x096d0, 0x04afb, 0x04ad0, 0x0a4d0, 0x1d0b6, 0x0d250, 0x0d520, 0x0dd45,
    0x0b5a0, 0x056d0, 0x055b2, 0x049b0, 0x0a577, 0x0a4b0, 0x0aa50, 0x1b255, 0x06d20, 0x0ada0,
    0x14b63, 0x09370, 0x049f8, 0x04970, 0x064b0, 0x168a6, 0x0ea50, 0x06b20, 0x1a6c4, 0x0aae0,
    0x0a2e0, 0x0d2e3, 0x0c960, 0x0d557, 0x0d4a0, 0x0da50, 0x05d55, 0x056a0, 0x0a6d0, 0x055d4,
    0x052d0, 0x0a9b8, 0x0a950, 0x0b4a0, 0x0b6a6, 0x0ad50, 0x055a0, 0x0aba4, 0x0a5b0, 0x052b0,
    0x0b273, 0x06930, 0x07337, 0x06aa0, 0x0ad50, 0x14b55, 0x04b60, 0x0a570, 0x054e4, 0x0d160,
    0x0e968, 0x0d520, 0x0daa0, 0x16aa6, 0x056d0, 0x04ae0, 0x0a9d4, 0x0a2d0, 0x0d150, 0x0f252,
    0x0d520
  ];

  static const List<String> _lunarMonthNames = [
    '正月', '二月', '三月', '四月', '五月', '六月',
    '七月', '八月', '九月', '十月', '冬月', '腊月'
  ];

  static const List<String> _lunarDayNames = [
    '初一', '初二', '初三', '初四', '初五', '初六', '初七', '初八', '初九', '初十',
    '十一', '十二', '十三', '十四', '十五', '十六', '十七', '十八', '十九', '二十',
    '廿一', '廿二', '廿三', '廿四', '廿五', '廿六', '廿七', '廿八', '廿九', '三十'
  ];

  /// 2024-2026年法定假期
  static const Map<String, String> _holidays2024 = {
    '01-01': '元旦', '02-10': '春节', '02-11': '春节', '02-12': '春节',
    '02-13': '春节', '02-14': '春节', '02-15': '春节', '02-16': '春节', '02-17': '春节',
    '04-04': '清明', '04-05': '清明', '04-06': '清明',
    '05-01': '劳动节', '05-02': '劳动节', '05-03': '劳动节', '05-04': '劳动节', '05-05': '劳动节',
    '06-08': '端午', '06-09': '端午', '06-10': '端午',
    '09-15': '中秋', '09-16': '中秋', '09-17': '中秋',
    '10-01': '国庆', '10-02': '国庆', '10-03': '国庆', '10-04': '国庆',
    '10-05': '国庆', '10-06': '国庆', '10-07': '国庆',
  };

  static const Map<String, String> _holidays2025 = {
    '01-01': '元旦',
    '01-28': '春节', '01-29': '春节', '01-30': '春节', '01-31': '春节',
    '02-01': '春节', '02-02': '春节', '02-03': '春节', '02-04': '春节',
    '04-04': '清明', '04-05': '清明', '04-06': '清明',
    '05-01': '劳动节', '05-02': '劳动节', '05-03': '劳动节', '05-04': '劳动节', '05-05': '劳动节',
    '05-31': '端午', '06-01': '端午', '06-02': '端午',
    '10-01': '国庆', '10-02': '国庆', '10-03': '国庆', '10-04': '国庆',
    '10-05': '国庆', '10-06': '国庆', '10-07': '国庆', '10-08': '国庆',
  };

  static const Map<String, String> _holidays2026 = {
    '01-01': '元旦', '01-02': '元旦', '01-03': '元旦',
    '02-16': '除夕', '02-17': '春节', '02-18': '春节', '02-19': '春节',
    '02-20': '春节', '02-21': '春节', '02-22': '春节',
    '04-05': '清明', '04-06': '清明', '04-07': '清明',
    '05-01': '劳动节', '05-02': '劳动节', '05-03': '劳动节', '05-04': '劳动节', '05-05': '劳动节',
    '06-19': '端午', '06-20': '端午', '06-21': '端午',
    '09-25': '中秋', '09-26': '中秋', '09-27': '中秋',
    '10-01': '国庆', '10-02': '国庆', '10-03': '国庆', '10-04': '国庆',
    '10-05': '国庆', '10-06': '国庆', '10-07': '国庆',
  };

  /// 获取节假日名称
  ///
  /// 优先查硬编码的法定假期表（含调休安排），其次按农历算法计算传统节日。
  /// 农历节日由算法自动支持1900-2100年。
  /// 春节假期自动生成：除夕~初六（无硬编码表时）。
  static String? getHoliday(DateTime date) {
    // 1. 优先查法定假期硬编码表
    final key = '${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    final hardcoded = switch (date.year) {
      2024 => _holidays2024[key],
      2025 => _holidays2025[key],
      2026 => _holidays2026[key],
      _ => null,
    };
    if (hardcoded != null) return hardcoded;

    // 2. 基于农历算法计算传统节日
    if (date.year < 1900 || date.year > 2099) return null;
    try {
      final lunar = _solarToLunar(date);

      // 除夕：腊月最后一天
      final isLastDayOfLunarYear = lunar.month == 12 &&
          lunar.day == _getLunarMonthDays(lunar.year, 12);
      if (isLastDayOfLunarYear) return '除夕';

      // 春节假期：正月初一~初六（无硬编码表的年份自动生成）
      if (lunar.month == 1 && lunar.day >= 1 && lunar.day <= 6) {
        return '春节';
      }

      // 按农历月日匹配其他传统节日
      final lunarKey = '${lunar.month}-${lunar.day}';
      return _lunarHolidays[lunarKey];
    } catch (_) {
      return null;
    }
  }

  /// 农历节日映射（月-日 → 节日名）
  /// 注意：春节（除夕~初六）由 getHoliday 单独处理，不在此映射中
  static const Map<String, String> _lunarHolidays = {
    '1-15': '元宵',
    '5-5': '端午',
    '7-7': '七夕',
    '7-15': '中元',
    '8-15': '中秋',
    '9-9': '重阳',
    '12-8': '腊八',
    '12-23': '小年',
  };

  /// 节假日颜色映射
  static const Map<String, Color> holidayColors = {
    '元旦': Color(0xFF42A5F5),   // 蓝
    '除夕': Color(0xFFEF5350),   // 深红
    '春节': Color(0xFFE53935),   // 红
    '元宵': Color(0xFFFF7043),   // 橙红
    '清明': Color(0xFF66BB6A),   // 绿
    '劳动节': Color(0xFFFFA726), // 橙
    '端午': Color(0xFF8D6E63),   // 棕
    '七夕': Color(0xFFAB47BC),   // 紫
    '中元': Color(0xFF78909C),   // 灰蓝
    '中秋': Color(0xFFFFB300),   // 金黄
    '重阳': Color(0xFF26A69A),   // 青
    '腊八': Color(0xFF7E57C2),   // 深紫
    '小年': Color(0xFFEC407A),   // 粉红
    '国庆': Color(0xFFD32F2F),   // 国旗红
  };

  /// 获取节假日对应颜色，未匹配则返回默认红色
  static Color getHolidayColor(String holidayName) {
    return holidayColors[holidayName] ?? const Color(0xFFD32F2F);
  }

  /// 是否节假日
  static bool isHoliday(DateTime date) => getHoliday(date) != null;

  /// 是否周末
  static bool isWeekend(DateTime date) => date.weekday == 6 || date.weekday == 7;

  /// 获取农历日文字
  static String getLunarDay(DateTime date) {
    if (date.year < 1900 || date.year > 2099) return '';
    try {
      final lunar = _solarToLunar(date);
      if (lunar.day == 1) {
        return _lunarMonthNames[lunar.month - 1];
      }
      return _lunarDayNames[lunar.day - 1];
    } catch (e) {
      return '';
    }
  }

  /// 获取农历月文字
  static String getLunarMonth(DateTime date) {
    try {
      final lunar = _solarToLunar(date);
      return _lunarMonthNames[lunar.month - 1];
    } catch (e) {
      return '';
    }
  }

  static _LunarDate _solarToLunar(DateTime date) {
    final baseDate = DateTime(1900, 1, 31);
    var offset = date.difference(baseDate).inDays;

    var lunarYear = 1900;
    int daysInYear;

    while (offset > 0 && lunarYear < 2100) {
      daysInYear = _getLunarYearDays(lunarYear);
      if (offset < daysInYear) break;
      offset -= daysInYear;
      lunarYear++;
    }

    var lunarMonth = 1;
    var isLeap = false;
    final leapMonth = _getLeapMonth(lunarYear);
    int daysInMonth;

    while (offset > 0 && lunarMonth <= 12) {
      // Regular month first
      daysInMonth = _getLunarMonthDays(lunarYear, lunarMonth);
      if (offset < daysInMonth) {
        isLeap = false;
        break;
      }
      offset -= daysInMonth;

      // Leap month after regular month (if this month has a leap)
      if (leapMonth > 0 && lunarMonth == leapMonth) {
        daysInMonth = _getLeapMonthDays(lunarYear);
        if (offset < daysInMonth) {
          isLeap = true;
          break;
        }
        offset -= daysInMonth;
      }

      lunarMonth++;
    }

    final lunarDay = min(max(offset + 1, 1), 30);
    final safeMonth = min(max(lunarMonth, 1), 12);

    return _LunarDate(lunarYear, safeMonth, lunarDay, isLeap);
  }

  static int _getLunarYearDays(int year) {
    final idx = year - 1900;
    if (idx < 0 || idx >= _lunarInfo.length) return 354;
    var sum = 348;
    for (var i = 0x8000; i >= 0x10; i >>= 1) {
      if (_lunarInfo[idx] & i != 0) sum++;
    }
    return sum + _getLeapMonthDays(year);
  }

  static int _getLeapMonth(int year) {
    final idx = year - 1900;
    if (idx < 0 || idx >= _lunarInfo.length) return 0;
    return _lunarInfo[idx] & 0xF;
  }

  static int _getLeapMonthDays(int year) {
    final idx = year - 1900;
    if (idx < 0 || idx >= _lunarInfo.length) return 0;
    if (_getLeapMonth(year) == 0) return 0;
    return (_lunarInfo[idx] & 0x10000) != 0 ? 30 : 29;
  }

  static int _getLunarMonthDays(int year, int month) {
    final idx = year - 1900;
    if (idx < 0 || idx >= _lunarInfo.length) return 29;
    return (_lunarInfo[idx] & (0x10000 >> month)) != 0 ? 30 : 29;
  }
}

class _LunarDate {
  final int year;
  final int month;
  final int day;
  final bool isLeap;

  const _LunarDate(this.year, this.month, this.day, this.isLeap);
}
