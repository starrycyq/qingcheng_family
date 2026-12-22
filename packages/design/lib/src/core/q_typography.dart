import 'package:flutter/material.dart';

/// 清诚字体系统
///
/// 基于 Material Design 3 字体规范，支持中文优化
class QTextStyles {
  QTextStyles._();

  // ==================== 字体系列 ====================
  // 使用圆润字体：Nunito + 思源黑体

  static const String fontFamily = 'Nunito';

  static const List<String> fontFamilyFallback = [
    'Source Han Sans SC',
    'Noto Sans SC',
    'PingFang SC',
    'Microsoft YaHei',
    'sans-serif',
  ];

  // ==================== 字体大小 ====================

  static const double displayLargeSize = 57;
  static const double displayMediumSize = 45;
  static const double displaySmallSize = 36;

  /// 页面主标题 - 24px加粗
  static const double headlineLargeSize = 24;

  /// 核心金额数字 - 26-30px加粗（使用headlineMedium）
  static const double headlineMediumSize = 28;

  static const double headlineSmallSize = 20;

  /// 模块分区标题 - 18px中等
  static const double titleLargeSize = 18;

  static const double titleMediumSize = 16;
  static const double titleSmallSize = 14;

  /// 标签说明文字 - 14px常规
  static const double bodyLargeSize = 14;

  static const double bodyMediumSize = 14;

  /// 辅助提示小字 - 12px常规
  static const double bodySmallSize = 12;

  static const double labelLargeSize = 14;
  static const double labelMediumSize = 12;
  static const double labelSmallSize = 11;

  // ==================== 行高系数 ====================

  static const double tightLineHeight = 1.2;
  static const double normalLineHeight = 1.5;
  static const double looseLineHeight = 1.8;

  // ==================== 文本样式 ====================

  static TextStyle get _baseStyle =>
      TextStyle(fontFamily: fontFamily, fontFamilyFallback: fontFamilyFallback);

  static TextStyle get displayLarge => _baseStyle.copyWith(
    fontSize: displayLargeSize,
    fontWeight: FontWeight.w400,
    height: tightLineHeight,
    letterSpacing: -0.25,
  );

  static TextStyle get displayMedium => _baseStyle.copyWith(
    fontSize: displayMediumSize,
    fontWeight: FontWeight.w400,
    height: tightLineHeight,
  );

  static TextStyle get displaySmall => _baseStyle.copyWith(
    fontSize: displaySmallSize,
    fontWeight: FontWeight.w400,
    height: tightLineHeight,
  );

  /// 页面主标题 - 24px加粗
  static TextStyle get headlineLarge => _baseStyle.copyWith(
    fontSize: headlineLargeSize, // 24px
    fontWeight: FontWeight.w700, // 加粗
    height: tightLineHeight,
  );

  /// 核心金额数字 - 28px加粗
  static TextStyle get headlineMedium => _baseStyle.copyWith(
    fontSize: headlineMediumSize, // 28px
    fontWeight: FontWeight.w700, // 加粗
    height: tightLineHeight,
  );

  static TextStyle get headlineSmall => _baseStyle.copyWith(
    fontSize: headlineSmallSize, // 20px
    fontWeight: FontWeight.w600,
    height: tightLineHeight,
  );

  /// 模块分区标题 - 18px中等
  static TextStyle get titleLarge => _baseStyle.copyWith(
    fontSize: titleLargeSize, // 18px
    fontWeight: FontWeight.w500, // 中等
    height: normalLineHeight,
  );

  static TextStyle get titleMedium => _baseStyle.copyWith(
    fontSize: titleMediumSize,
    fontWeight: FontWeight.w600,
    height: normalLineHeight,
    letterSpacing: 0.15,
  );

  static TextStyle get titleSmall => _baseStyle.copyWith(
    fontSize: titleSmallSize,
    fontWeight: FontWeight.w500,
    height: normalLineHeight,
    letterSpacing: 0.1,
  );

  /// 标签说明文字 - 14px常规
  static TextStyle get bodyLarge => _baseStyle.copyWith(
    fontSize: bodyLargeSize, // 14px
    fontWeight: FontWeight.w400, // 常规
    height: normalLineHeight,
    letterSpacing: 0.25,
  );

  static TextStyle get bodyMedium => _baseStyle.copyWith(
    fontSize: bodyMediumSize,
    fontWeight: FontWeight.w400,
    height: normalLineHeight,
    letterSpacing: 0.25,
  );

  /// 辅助提示小字 - 12px常规
  static TextStyle get bodySmall => _baseStyle.copyWith(
    fontSize: bodySmallSize, // 12px
    fontWeight: FontWeight.w400, // 常规
    height: normalLineHeight,
    letterSpacing: 0.4,
  );

  static TextStyle get labelLarge => _baseStyle.copyWith(
    fontSize: labelLargeSize,
    fontWeight: FontWeight.w500,
    height: normalLineHeight,
    letterSpacing: 0.1,
  );

  static TextStyle get labelMedium => _baseStyle.copyWith(
    fontSize: labelMediumSize,
    fontWeight: FontWeight.w500,
    height: normalLineHeight,
    letterSpacing: 0.5,
  );

  static TextStyle get labelSmall => _baseStyle.copyWith(
    fontSize: labelSmallSize,
    fontWeight: FontWeight.w500,
    height: normalLineHeight,
    letterSpacing: 0.5,
  );

  // ==================== 数字字体（等宽） ====================

  static const TextStyle numeric = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.w700,
    height: 1.1,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static const TextStyle numericMedium = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w600,
    height: 1.1,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static const TextStyle numericSmall = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    height: 1.2,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  // ==================== 按钮文本 ====================

  static const TextStyle buttonLarge = TextStyle(
    fontSize: titleMediumSize,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.1,
  );

  static const TextStyle buttonMedium = TextStyle(
    fontSize: labelLargeSize,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.1,
  );

  static const TextStyle buttonSmall = TextStyle(
    fontSize: labelMediumSize,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.5,
  );

  // ==================== 文本主题 ====================

  static TextTheme get textTheme => TextTheme(
    displayLarge: displayLarge,
    displayMedium: displayMedium,
    displaySmall: displaySmall,
    headlineLarge: headlineLarge,
    headlineMedium: headlineMedium,
    headlineSmall: headlineSmall,
    titleLarge: titleLarge,
    titleMedium: titleMedium,
    titleSmall: titleSmall,
    bodyLarge: bodyLarge,
    bodyMedium: bodyMedium,
    bodySmall: bodySmall,
    labelLarge: labelLarge,
    labelMedium: labelMedium,
    labelSmall: labelSmall,
  );
}
