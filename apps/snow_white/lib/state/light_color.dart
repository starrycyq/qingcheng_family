import 'package:flutter/material.dart';

/// 补光色卡（对齐原版 Android 补光系统）
enum LightColor {
  off('关闭', '无补光', Icons.lightbulb_outline, const Color(0x00000000)),
  pureWhite('纯白', '纯白补光', Icons.light_mode, const Color(0xFFFFFFFF)),
  daylight('日光', '日光补光', Icons.wb_sunny, const Color(0xFFFFF5E6)),
  warmWhite('暖白', '暖白补光', Icons.light, const Color(0xFFFFE4C4)),
  warm('暖光', '暖光补光', Icons.wb_twilight, const Color(0xFFFFD700)),
  candle('烛光', '烛光补光', Icons.wb_incandescent, const Color(0xFFFF8C00)),
  coolWhite('冷白', '冷白补光', Icons.wb_cloudy, const Color(0xFFF0F8FF)),
  iceBlue('冰蓝', '冰蓝补光', Icons.ac_unit, const Color(0xFFB0E0E6)),
  pink('蜜粉', '蜜粉补光', Icons.favorite, const Color(0xFFFFB6C1));

  final String label;
  final String description;
  final IconData icon;
  final Color color;

  const LightColor(this.label, this.description, this.icon, this.color);
}