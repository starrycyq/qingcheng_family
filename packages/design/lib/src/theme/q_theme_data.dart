import 'package:flutter/material.dart';
import '../core/core.dart';

/// 清诚主题数据模型
///
/// 扩展 Flutter 的 ThemeExtension，支持主题平滑切换动画
class QThemeData extends ThemeExtension<QThemeData> {
  final String id;
  final String name;
  final String description;
  final Color primaryColor;
  final Color secondaryColor;
  final Color accentColor;
  final Color successColor;
  final Color warningColor;
  final Color errorColor;
  final Color backgroundColor;
  final Color surfaceColor;
  final Color cardColor;
  final Color textPrimary;
  final Color textSecondary;
  final Color textHint;
  final Color infoColor;
  final List<Color> gradientColors;
  final double borderRadiusValue;
  final List<BoxShadow> shadows;

  const QThemeData({
    required this.id,
    required this.name,
    required this.description,
    required this.primaryColor,
    required this.secondaryColor,
    required this.accentColor,
    required this.successColor,
    required this.warningColor,
    required this.errorColor,
    required this.backgroundColor,
    required this.surfaceColor,
    required this.cardColor,
    required this.textPrimary,
    required this.textSecondary,
    required this.textHint,
    required this.infoColor,
    required this.gradientColors,
    required this.borderRadiusValue,
    required this.shadows,
  });

  /// 获取圆角
  BorderRadius get borderRadius => BorderRadius.circular(borderRadiusValue);

  /// 获取渐变色
  LinearGradient get gradient => LinearGradient(
    colors: gradientColors,
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// 是否暗色主题
  bool get isDark => backgroundColor.computeLuminance() < 0.5;

  /// 转换为 Material ThemeData
  ThemeData toMaterialTheme() {
    final brightness = isDark ? Brightness.dark : Brightness.light;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: primaryColor,
        onPrimary: Colors.white,
        primaryContainer: secondaryColor,
        onPrimaryContainer: textPrimary,
        secondary: secondaryColor,
        onSecondary: Colors.white,
        secondaryContainer: cardColor,
        onSecondaryContainer: textPrimary,
        tertiary: accentColor,
        onTertiary: Colors.white,
        error: errorColor,
        onError: Colors.white,
        surface: surfaceColor,
        onSurface: textPrimary,
        outline: textHint.withValues(alpha: 0.3),
      ),
      scaffoldBackgroundColor: backgroundColor,
      appBarTheme: AppBarTheme(
        elevation: 0,
        centerTitle: true,
        backgroundColor: surfaceColor,
        foregroundColor: textPrimary,
        titleTextStyle: TextStyle(
          color: textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),
      cardTheme: CardThemeData(
        color: cardColor,
        elevation: isDark ? 0 : 2,
        shape: RoundedRectangleBorder(borderRadius: borderRadius),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: borderRadius),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryColor,
          shape: RoundedRectangleBorder(borderRadius: borderRadius),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          side: BorderSide(color: primaryColor, width: 1.5),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primaryColor,
          shape: RoundedRectangleBorder(borderRadius: borderRadius),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceColor,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: BorderSide(color: textHint.withValues(alpha: 0.3)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: BorderSide(color: textHint.withValues(alpha: 0.3)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: BorderSide(color: primaryColor, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: BorderSide(color: errorColor),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: BorderSide(color: errorColor, width: 2),
        ),
        labelStyle: TextStyle(color: textSecondary),
        hintStyle: TextStyle(color: textHint),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: borderRadius),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surfaceColor,
        selectedColor: primaryColor.withValues(alpha: 0.2),
        labelStyle: TextStyle(color: textPrimary),
        secondaryLabelStyle: TextStyle(color: textSecondary),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: borderRadius),
      ),
      dividerTheme: DividerThemeData(
        color: textHint.withValues(alpha: 0.2),
        thickness: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: surfaceColor,
        contentTextStyle: TextStyle(color: textPrimary),
        shape: RoundedRectangleBorder(borderRadius: borderRadius),
        behavior: SnackBarBehavior.floating,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surfaceColor,
        titleTextStyle: TextStyle(
          color: textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
        contentTextStyle: TextStyle(color: textSecondary),
        shape: RoundedRectangleBorder(borderRadius: borderRadius),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: surfaceColor,
        selectedItemColor: primaryColor,
        unselectedItemColor: textHint,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
      fontFamily: QTextStyles.fontFamily,
      fontFamilyFallback: QTextStyles.fontFamilyFallback,
      textTheme: QTextStyles.textTheme.copyWith(
        displayLarge: QTextStyles.displayLarge.copyWith(color: textPrimary),
        displayMedium: QTextStyles.displayMedium.copyWith(color: textPrimary),
        displaySmall: QTextStyles.displaySmall.copyWith(color: textPrimary),
        headlineLarge: QTextStyles.headlineLarge.copyWith(color: textPrimary),
        headlineMedium: QTextStyles.headlineMedium.copyWith(color: textPrimary),
        headlineSmall: QTextStyles.headlineSmall.copyWith(color: textPrimary),
        titleLarge: QTextStyles.titleLarge.copyWith(color: textPrimary),
        titleMedium: QTextStyles.titleMedium.copyWith(color: textPrimary),
        titleSmall: QTextStyles.titleSmall.copyWith(color: textSecondary),
        bodyLarge: QTextStyles.bodyLarge.copyWith(color: textPrimary),
        bodyMedium: QTextStyles.bodyMedium.copyWith(color: textSecondary),
        bodySmall: QTextStyles.bodySmall.copyWith(color: textHint),
        labelLarge: QTextStyles.labelLarge.copyWith(color: textPrimary),
        labelMedium: QTextStyles.labelMedium.copyWith(color: textSecondary),
        labelSmall: QTextStyles.labelSmall.copyWith(color: textHint),
      ),
      iconTheme: IconThemeData(color: textPrimary, size: 24),
      extensions: <ThemeExtension<dynamic>>[this],
    );
  }

  @override
  QThemeData copyWith({
    String? id,
    String? name,
    String? description,
    Color? primaryColor,
    Color? secondaryColor,
    Color? accentColor,
    Color? successColor,
    Color? warningColor,
    Color? errorColor,
    Color? backgroundColor,
    Color? surfaceColor,
    Color? cardColor,
    Color? textPrimary,
    Color? textSecondary,
    Color? textHint,
    Color? infoColor,
    List<Color>? gradientColors,
    double? borderRadiusValue,
    List<BoxShadow>? shadows,
  }) {
    return QThemeData(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      primaryColor: primaryColor ?? this.primaryColor,
      secondaryColor: secondaryColor ?? this.secondaryColor,
      accentColor: accentColor ?? this.accentColor,
      successColor: successColor ?? this.successColor,
      warningColor: warningColor ?? this.warningColor,
      errorColor: errorColor ?? this.errorColor,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      surfaceColor: surfaceColor ?? this.surfaceColor,
      cardColor: cardColor ?? this.cardColor,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textHint: textHint ?? this.textHint,
      infoColor: infoColor ?? this.infoColor,
      gradientColors: gradientColors ?? this.gradientColors,
      borderRadiusValue: borderRadiusValue ?? this.borderRadiusValue,
      shadows: shadows ?? this.shadows,
    );
  }

  @override
  QThemeData lerp(ThemeExtension<QThemeData> other, double t) {
    if (other is! QThemeData) return this;
    return QThemeData(
      id: id,
      name: name,
      description: description,
      primaryColor:
          Color.lerp(primaryColor, other.primaryColor, t) ?? primaryColor,
      secondaryColor:
          Color.lerp(secondaryColor, other.secondaryColor, t) ?? secondaryColor,
      accentColor: Color.lerp(accentColor, other.accentColor, t) ?? accentColor,
      successColor:
          Color.lerp(successColor, other.successColor, t) ?? successColor,
      warningColor:
          Color.lerp(warningColor, other.warningColor, t) ?? warningColor,
      errorColor: Color.lerp(errorColor, other.errorColor, t) ?? errorColor,
      backgroundColor:
          Color.lerp(backgroundColor, other.backgroundColor, t) ??
          backgroundColor,
      surfaceColor:
          Color.lerp(surfaceColor, other.surfaceColor, t) ?? surfaceColor,
      cardColor: Color.lerp(cardColor, other.cardColor, t) ?? cardColor,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t) ?? textPrimary,
      textSecondary:
          Color.lerp(textSecondary, other.textSecondary, t) ?? textSecondary,
      textHint: Color.lerp(textHint, other.textHint, t) ?? textHint,
      infoColor: Color.lerp(infoColor, other.infoColor, t) ?? infoColor,
      gradientColors: gradientColors,
      borderRadiusValue: borderRadiusValue,
      shadows: shadows,
    );
  }
}

/// 清诚主题枚举
enum QThemeType {
  // ---- 新基调：四色品牌主题（每 App 映射一种品牌主色） ----
  flame('火焰', '火焰橙红 · 能量/变革/AI中枢', 'brand'),
  forest('深墨', '深墨绿 · 自然/稳定/可持续', 'brand'),
  sprout('新芽', '新芽绿 · 新生/成长/学习', 'brand'),
  bronze('暖金', '暖金棕 · 土壤/传统/财务/时间', 'brand'),
  // ---- 旧主题（兼容保留） ----
  qingcheng('清澄', '清新明亮 · 水蓝色系', 'seriesA'),
  cheng('赤诚', '热烈赤诚 · 火焰红系', 'seriesA'),
  shike('噬嗑', '火雷噬嗑 · 阴阳系', 'seriesA'),
  zen('禅意', '素雅禅意 · 极简系', 'seriesB'),
  modern('简约', '简约灰调 · 商务系', 'seriesB'),
  warm('温暖', '暖金棕色 · 温馨系', 'seriesB'),
  fresh('清新', '新芽绿色 · 清新系', 'seriesC'),
  tech('科技', '科技蓝调 · 现代系', 'seriesC'),
  elegant('优雅', '优雅深紫 · 精致系', 'seriesC');

  final String name;
  final String description;
  final String series;

  const QThemeType(this.name, this.description, this.series);
}
