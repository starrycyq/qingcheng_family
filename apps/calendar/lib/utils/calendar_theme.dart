import 'package:flutter/material.dart';

import 'package:design/design.dart';

/// 日历专属主题 - 对齐设计稿 app-sprout（新芽绿）
class CalendarTheme {
  CalendarTheme._();

  /// 日历专属主题 - 新芽绿（对齐设计稿 .app-sprout）
  static QThemeData get sprout => QThemes.sprout.copyWith(
    id: 'calendar_sprout',
    name: '新芽',
    description: '新芽绿 · 日历专属',
  );

  /// 兼容旧引用
  static QThemeData get flame => sprout;

  // 周末色 - 深墨绿系（与暖调中性协调）
  static const Color holidayRed = Color(0xFFC62828);
  static const Color weekendOrange = Color(0xFF2E7D32);
  static const Color todayPeach = Color(0xFFE8F5E9);
}

/// 模板专属字段定义
enum TemplateField {
  person('人物', Icons.person),
  location('地点', Icons.location_on),
  duration('时长', Icons.access_time),
  goal('目标', Icons.flag),
  dish('菜品', Icons.restaurant),
  project('项目', Icons.folder),
  subject('科目', Icons.bookmark);

  final String label;
  final IconData icon;
  const TemplateField(this.label, this.icon);
}

/// 事件模板 - 使用Phosphor Icons，每个模板有专属字段
enum EventTemplate {
  birthday(
    Icons.cake,
    Color(0xFFFF6B9D),
    '生日',
    ['生日', '生辰', '寿辰'],
    extraFields: [TemplateField.person],
  ),
  meeting(
    Icons.group,
    Color(0xFF4A90D9),
    '会议',
    ['会议', '开会', '讨论'],
    extraFields: [TemplateField.location, TemplateField.duration],
  ),
  travel(
    Icons.flight,
    Color(0xFF45B7D1),
    '旅行',
    ['旅行', '旅游', '出差', '出发'],
    extraFields: [TemplateField.location, TemplateField.duration],
  ),
  sport(
    Icons.directions_run,
    Color(0xFF96CEB4),
    '运动',
    ['运动', '健身', '跑步', '锻炼'],
    extraFields: [TemplateField.duration, TemplateField.goal],
  ),
  dining(
    Icons.restaurant,
    Color(0xFFFFB347),
    '聚餐',
    ['聚餐', '吃饭', '约会', '饭局'],
    extraFields: [TemplateField.location, TemplateField.person],
  ),
  work(
    Icons.work,
    Color(0xFF9B59B6),
    '工作',
    ['工作', '加班', '项目', '汇报'],
    extraFields: [TemplateField.project, TemplateField.duration],
  ),
  study(
    Icons.menu_book,
    Color(0xFF3498DB),
    '学习',
    ['学习', '考试', '读书', '复习'],
    extraFields: [TemplateField.subject, TemplateField.duration],
  ),
  other(
    Icons.push_pin,
    Color(0xFF2E7D32),
    '其他',
    [],
    extraFields: [],
  );

  final IconData icon;
  final Color color;
  final String label;
  final List<String> keywords;
  final List<TemplateField> extraFields;

  const EventTemplate(
    this.icon,
    this.color,
    this.label,
    this.keywords, {
    this.extraFields = const [],
  });

  /// 根据标题自动检测模板
  static EventTemplate detectFromTitle(String title) {
    for (final template in EventTemplate.values) {
      for (final keyword in template.keywords) {
        if (title.contains(keyword)) return template;
      }
    }
    return EventTemplate.other;
  }

  /// 获取所有模板（除other）
  static List<EventTemplate> get selectable =>
      EventTemplate.values.where((t) => t != EventTemplate.other).toList();
}
