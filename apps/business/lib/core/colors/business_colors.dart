import 'package:flutter/material.dart';
import 'package:design/design.dart';

/// 清诚商业 品牌色彩系统
///
/// 对齐家族设计系统火焰主题 (.app-flame)
/// 主色：火焰橙红 #E64A19
/// 暖调中性色板，60-30-10 色彩比例
class BusinessColors {
  BusinessColors._();

  // ==================== 核心品牌色 ====================

  /// 主色调 - 火焰橙红 (能量/变革/AI中枢)
  static const Color primary = QColors.flameOrange;
  static const Color primaryLight = QColors.flameOrangeLight;
  static const Color primaryDark = QColors.flameOrangeDark;

  /// 辅色调 - 暖黄 (家族高亮强调色)
  static const Color secondary = QColors.warmYellow;
  static const Color secondaryLight = QColors.warmYellowLight;
  static const Color secondaryDark = QColors.warmYellowDark;

  /// 强调色 - 活力粉 (创意和趣味)
  static const Color accent = Color(0xFFFF69B4);
  static const Color accentLight = Color(0xFFFF85C1);
  static const Color accentDark = Color(0xFFE55A9B);

  // ==================== 背景色 (暖调中性色板) ====================

  static const Color background = QColors.warmBackground;
  static const Color surface = QColors.warmCard;
  static const Color surfaceLight = QColors.warmMuted;
  static const Color inputBackground = QColors.warmMuted;

  // ==================== 文本色 ====================

  static const Color textPrimary = QColors.warmForeground;
  static const Color textSecondary = QColors.warmMutedForeground;
  static const Color textTertiary = QColors.warmSubtleForeground;
  static const Color textHint = QColors.warmBorder;

  // ==================== 语义色 ====================

  static const Color success = QColors.success;
  static const Color warning = QColors.warning;
  static const Color error = QColors.error;
  static const Color info = QColors.info;

  // ==================== 边框色 ====================

  static const Color border = QColors.warmBorder;
  static const Color divider = QColors.warmDivider;

  // ==================== 渐变色 ====================

  /// 主渐变 (火焰橙红 → 暖黄)
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [QColors.flameOrange, QColors.flameOrangeLight],
  );

  /// 快乐渐变 (橙 → 粉)
  static const LinearGradient happyGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [QColors.flameOrange, accent],
  );

  /// 创意渐变 (黄 → 粉)
  static const LinearGradient creativeGradient = LinearGradient(
    begin: Alignment.bottomCenter,
    end: Alignment.topCenter,
    colors: [QColors.warmYellow, accent],
  );

  // ==================== 模式专属色 ====================

  /// 商业大师 - 火焰橙红色系
  static const Color business = QColors.flameOrange;
  static const LinearGradient businessGradient = LinearGradient(
    colors: [QColors.flameOrange, QColors.flameOrangeLight],
  );

  /// 情感大师 - 粉红色系
  static const Color emotion = Color(0xFFFF69B4);
  static const LinearGradient emotionGradient = LinearGradient(
    colors: [Color(0xFFFF69B4), Color(0xFFFF85C1)],
  );

  /// 焦虑大师 - 红色系
  static const Color anxiety = QColors.error;
  static const LinearGradient anxietyGradient = LinearGradient(
    colors: [QColors.error, Color(0xFFFF6B6B)],
  );

  /// 科技大师 - 紫色系
  static const Color tech = Color(0xFF9B59B6);
  static const LinearGradient techGradient = LinearGradient(
    colors: [Color(0xFF9B59B6), Color(0xFFBE93D4)],
  );

  /// 故事大师 - 蓝色系
  static const Color story = QColors.info;
  static const LinearGradient storyGradient = LinearGradient(
    colors: [QColors.info, Color(0xFF74B9FF)],
  );

  /// 马斯克风 - 青色系
  static const Color musk = Color(0xFF00CEC9);
  static const LinearGradient muskGradient = LinearGradient(
    colors: [Color(0xFF00CEC9), Color(0xFF81ECEC)],
  );
}
