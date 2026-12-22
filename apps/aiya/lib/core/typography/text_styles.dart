import 'package:flutter/material.dart';

/// 清诚 UI 字体系统
///
/// 基于 Material Design 3 字体规范
/// 使用圆润字体：Nunito（英文）+ Noto Sans SC（中文）
class QingTypography {
  QingTypography._();

  // ==================== 字体系列 ====================

  /// 默认字体系列
  static const String fontFamily = 'Roboto';

  /// 中文字体优先
  static const List<String> fontFamilyFallback = [
    'Noto Sans SC',
    'Source Han Sans SC',
    'PingFang SC',
    'Microsoft YaHei',
    'sans-serif',
  ];

  // ==================== 字体大小 (基于 Material 3) ====================

  /// Display Large - 57px
  static const double displayLargeSize = 57;

  /// Display Medium - 45px
  static const double displayMediumSize = 45;

  /// Display Small - 36px
  static const double displaySmallSize = 36;

  /// Headline Large - 32px
  static const double headlineLargeSize = 32;

  /// Headline Medium - 28px
  static const double headlineMediumSize = 28;

  /// Headline Small - 24px
  static const double headlineSmallSize = 24;

  /// Title Large - 22px
  static const double titleLargeSize = 22;

  /// Title Medium - 16px
  static const double titleMediumSize = 16;

  /// Title Small - 14px
  static const double titleSmallSize = 14;

  /// Body Large - 16px
  static const double bodyLargeSize = 16;

  /// Body Medium - 14px
  static const double bodyMediumSize = 14;

  /// Body Small - 12px
  static const double bodySmallSize = 12;

  /// Label Large - 14px
  static const double labelLargeSize = 14;

  /// Label Medium - 12px
  static const double labelMediumSize = 12;

  /// Label Small - 11px
  static const double labelSmallSize = 11;

  // ==================== 字重 ====================

  static const FontWeight thin = FontWeight.w100;
  static const FontWeight extraLight = FontWeight.w200;
  static const FontWeight light = FontWeight.w300;
  static const FontWeight regular = FontWeight.w400;
  static const FontWeight medium = FontWeight.w500;
  static const FontWeight semiBold = FontWeight.w600;
  static const FontWeight bold = FontWeight.w700;
  static const FontWeight extraBold = FontWeight.w800;
  static const FontWeight black = FontWeight.w900;

  // ==================== 行高系数 ====================

  /// 紧凑行高 - 1.2
  static const double tightLineHeight = 1.2;

  /// 标准行高 - 1.5
  static const double normalLineHeight = 1.5;

  /// 宽松行高 - 1.8
  static const double looseLineHeight = 1.8;

  // ==================== 文本样式 ====================

  /// Display Large
  static const TextStyle displayLarge = TextStyle(
    fontSize: displayLargeSize,
    fontWeight: FontWeight.w700,
    height: tightLineHeight,
    letterSpacing: -0.25,
  );

  /// Display Medium
  static const TextStyle displayMedium = TextStyle(
    fontSize: displayMediumSize,
    fontWeight: FontWeight.w700,
    height: tightLineHeight,
  );

  /// Display Small
  static const TextStyle displaySmall = TextStyle(
    fontSize: displaySmallSize,
    fontWeight: FontWeight.w700,
    height: tightLineHeight,
  );

  /// Headline Large
  static const TextStyle headlineLarge = TextStyle(
    fontSize: headlineLargeSize,
    fontWeight: FontWeight.w700,
    height: tightLineHeight,
  );

  /// Headline Medium
  static const TextStyle headlineMedium = TextStyle(
    fontSize: headlineMediumSize,
    fontWeight: FontWeight.w700,
    height: tightLineHeight,
  );

  /// Headline Small
  static const TextStyle headlineSmall = TextStyle(
    fontSize: headlineSmallSize,
    fontWeight: FontWeight.w700,
    height: tightLineHeight,
  );

  /// Title Large
  static const TextStyle titleLarge = TextStyle(
    fontSize: titleLargeSize,
    fontWeight: FontWeight.w600,
    height: normalLineHeight,
  );

  /// Title Medium
  static const TextStyle titleMedium = TextStyle(
    fontSize: titleMediumSize,
    fontWeight: FontWeight.w600,
    height: normalLineHeight,
    letterSpacing: 0.15,
  );

  /// Title Small
  static const TextStyle titleSmall = TextStyle(
    fontSize: titleSmallSize,
    fontWeight: FontWeight.w600,
    height: normalLineHeight,
    letterSpacing: 0.1,
  );

  /// Body Large
  static const TextStyle bodyLarge = TextStyle(
    fontSize: bodyLargeSize,
    fontWeight: FontWeight.w400,
    height: looseLineHeight,
    letterSpacing: 0.5,
  );

  /// Body Medium
  static const TextStyle bodyMedium = TextStyle(
    fontSize: bodyMediumSize,
    fontWeight: FontWeight.w400,
    height: normalLineHeight,
    letterSpacing: 0.25,
  );

  /// Body Small
  static const TextStyle bodySmall = TextStyle(
    fontSize: bodySmallSize,
    fontWeight: FontWeight.w400,
    height: normalLineHeight,
    letterSpacing: 0.4,
  );

  /// Label Large
  static const TextStyle labelLarge = TextStyle(
    fontSize: labelLargeSize,
    fontWeight: FontWeight.w600,
    height: normalLineHeight,
    letterSpacing: 0.1,
  );

  /// Label Medium
  static const TextStyle labelMedium = TextStyle(
    fontSize: labelMediumSize,
    fontWeight: FontWeight.w600,
    height: normalLineHeight,
    letterSpacing: 0.5,
  );

  /// Label Small
  static const TextStyle labelSmall = TextStyle(
    fontSize: labelSmallSize,
    fontWeight: FontWeight.w600,
    height: normalLineHeight,
    letterSpacing: 0.5,
  );

  // ==================== 按钮文本样式 ====================

  /// 大按钮文本
  static const TextStyle buttonLarge = TextStyle(
    fontSize: titleMediumSize,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.1,
  );

  /// 中按钮文本
  static const TextStyle buttonMedium = TextStyle(
    fontSize: labelLargeSize,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.1,
  );

  /// 小按钮文本
  static const TextStyle buttonSmall = TextStyle(
    fontSize: labelMediumSize,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.5,
  );

  // ==================== 文本主题 ====================

  /// 获取完整文本主题
  static TextTheme get textTheme => const TextTheme(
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
