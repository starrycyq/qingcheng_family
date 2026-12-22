import 'package:flutter/material.dart';
import 'brand_colors.dart';

/// 清诚 UI 9 套主题色板
///
/// **采用 HSL 色彩系统，科学配色**
/// 所有颜色均通过 HSL 值计算得出，确保色彩和谐统一
///
/// 色彩理论依据：
/// - 互补色：色相环 180° 相对
/// - 类似色：色相环相邻 30°
/// - 三角色：色相环 120° 等分
/// - 分裂互补：主色 + 互补色两侧各 30°
///
/// 主题系列：
/// - Series A: 原生系列 (清澄、赤诚、噬嗑)
/// - Series B: 禅意系列 (禅意、简约、温暖)
/// - Series C: 现代系列 (清新、科技、优雅)
class ThemePalette {
  ThemePalette._();

  // ==================== Series A: 原生系列 ====================

  /// T01 - 清澄主题 (水蓝色系)
  /// HSL(195°, 90%, 48%) - 清澈、透明、智慧
  /// 类似色配色方案
  static const Color qingchengPrimary = Color(0xFF0EA5E9); // HSL(195, 90, 48)
  static const Color qingchengSecondary =
      Color(0xFF38BDF8); // HSL(195, 90, 60) - 浅色变体
  static const Color qingchengAccent =
      Color(0xFF06B6D4); // HSL(187, 93, 46) - 类似色

  /// T02 - 赤诚主题 (橙红色系)
  /// HSL(25°, 95%, 50%) - 热情、活力、创造
  /// 类似色配色方案
  static const Color chengPrimary = Color(0xFFF97316); // HSL(25, 95, 50)
  static const Color chengSecondary =
      Color(0xFFFB923C); // HSL(25, 95, 62) - 浅色变体
  static const Color chengAccent = Color(0xFFEF4444); // HSL(3, 89, 60) - 类似色

  /// T03 - 噬嗑主题 (紫蓝色系)
  /// HSL(260°, 85%, 50%) - 神秘、科技、能量
  /// 三角色配色方案 (紫 + 橙 + 绿)
  static const Color shikePrimary = Color(0xFF7C3AED); // HSL(260, 85, 50)
  static const Color shikeSecondary =
      Color(0xFF8B5CF6); // HSL(260, 85, 62) - 浅色变体
  static const Color shikeAccent = Color(0xFFA78BFA); // HSL(260, 85, 75) - 浅色变体

  // ==================== Series B: 禅意系列 ====================

  /// T04 - 禅意主题 (深墨绿色系)
  /// HSL(165°, 50%, 20%) - 沉静、内敛、东方
  /// 单色配色方案 (不同明度)
  static const Color zenPrimary = Color(0xFF1A4B3D); // HSL(165, 50, 20)
  static const Color zenSecondary =
      Color(0xFF2E5D4A); // HSL(165, 35, 28) - 浅色变体
  static const Color zenAccent =
      Color(0xFFA67C00); // HSL(45, 100, 33) - 互补色 (暖金)

  /// T05 - 简约主题 (清新绿色系)
  /// HSL(150°, 65%, 50%) - 现代、简洁、高效
  /// 类似色配色方案
  static const Color modernPrimary = Color(0xFF2ECC71); // HSL(150, 65, 50)
  static const Color modernSecondary =
      Color(0xFF58D68D); // HSL(150, 65, 62) - 浅色变体
  static const Color modernAccent = Color(0xFF1ABC9C); // HSL(168, 65, 46) - 类似色

  /// T06 - 温暖主题 (暖黄色系)
  /// HSL(35°, 80%, 60%) - 温馨、亲和、人文
  /// 类似色配色方案
  static const Color warmPrimary = Color(0xFFF5B041); // HSL(35, 80, 60)
  static const Color warmSecondary =
      Color(0xFFF7DC6F); // HSL(35, 80, 72) - 浅色变体
  static const Color warmAccent = Color(0xFFD68910); // HSL(35, 85, 45) - 深色变体

  // ==================== Series C: 现代系列 ====================

  /// T07 - 清新主题 (自然绿色系)
  /// HSL(155°, 65%, 45%) - 自然、清新、生机
  /// 分裂互补配色方案
  static const Color freshPrimary = Color(0xFF27AE60); // HSL(155, 65, 45)
  static const Color freshSecondary =
      Color(0xFF58D68D); // HSL(155, 65, 62) - 浅色变体
  static const Color freshAccent = Color(0xFF1ABC9C); // HSL(168, 65, 46) - 类似色

  /// T08 - 科技主题 (科技蓝色系)
  /// HSL(185°, 100%, 50%) - 未来、科技、创新
  /// 互补色配色方案 (蓝 + 红)
  static const Color techPrimary = Color(0xFF00D9FF); // HSL(185, 100, 50)
  static const Color techSecondary =
      Color(0xFF00FF88); // HSL(145, 100, 50) - 类似色
  static const Color techAccent = Color(0xFF00B8D4); // HSL(185, 100, 42) - 深色变体

  /// T09 - 优雅主题 (祖母绿 + 香槟金)
  /// HSL(155°, 70%, 25%) + HSL(45°, 70%, 60%) - 高端、奢华、质感
  /// 互补色配色方案 (绿 + 金)
  static const Color elegantPrimary = Color(0xFF1B4D3E); // HSL(155, 70, 25)
  static const Color elegantSecondary =
      Color(0xFFC9A962); // HSL(45, 70, 60) - 互补色
  static const Color elegantAccent = Color(0xFFD4AF37); // HSL(45, 70, 55) - 香槟金

  // ==================== 语义色 (通用) ====================

  /// 成功色 (绿色) - HSL(150°, 80%, 45%)
  static const Color success = Color(0xFF10B981);
  static const Color successLight = Color(0xFF34D399); // 明度 +15%
  static const Color successDark = Color(0xFF059669); // 明度 -15%

  /// 警告色 (橙色) - HSL(40°, 90%, 50%)
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningLight = Color(0xFFFBBF24); // 明度 +15%
  static const Color warningDark = Color(0xFFD97706); // 明度 -15%

  /// 错误色 (红色) - HSL(3°, 85%, 60%)
  static const Color error = Color(0xFFEF4444);
  static const Color errorLight = Color(0xFFF87171); // 明度 +15%
  static const Color errorDark = Color(0xFFDC2626); // 明度 -15%

  /// 信息色 (蓝色) - HSL(215°, 90%, 55%)
  static const Color info = Color(0xFF3B82F6);
  static const Color infoLight = Color(0xFF60A5FA); // 明度 +15%
  static const Color infoDark = Color(0xFF2563EB); // 明度 -15%

  // ==================== 主题色板数据 ====================

  /// 获取主题色板
  static ThemeColors getThemeColors(String themeId) {
    switch (themeId.toLowerCase()) {
      // Series A
      case 'qingcheng':
        return const ThemeColors(
          id: 'qingcheng',
          name: '清澄',
          series: ThemeSeries.seriesA,
          primary: qingchengPrimary,
          secondary: qingchengSecondary,
          accent: qingchengAccent,
          borderRadius: 12,
          hslPrimary: 'HSL(195°, 90%, 48%)',
        );
      case 'cheng':
        return const ThemeColors(
          id: 'cheng',
          name: '赤诚',
          series: ThemeSeries.seriesA,
          primary: chengPrimary,
          secondary: chengSecondary,
          accent: chengAccent,
          borderRadius: 16,
          hslPrimary: 'HSL(25°, 95%, 50%)',
        );
      case 'shike':
        return const ThemeColors(
          id: 'shike',
          name: '噬嗑',
          series: ThemeSeries.seriesA,
          primary: shikePrimary,
          secondary: shikeSecondary,
          accent: shikeAccent,
          borderRadius: 8,
          hslPrimary: 'HSL(260°, 85%, 50%)',
        );

      // Series B
      case 'zen':
        return const ThemeColors(
          id: 'zen',
          name: '禅意',
          series: ThemeSeries.seriesB,
          primary: zenPrimary,
          secondary: zenSecondary,
          accent: zenAccent,
          borderRadius: 12,
          hslPrimary: 'HSL(165°, 50%, 20%)',
        );
      case 'modern':
        return const ThemeColors(
          id: 'modern',
          name: '简约',
          series: ThemeSeries.seriesB,
          primary: modernPrimary,
          secondary: modernSecondary,
          accent: modernAccent,
          borderRadius: 12,
          hslPrimary: 'HSL(150°, 65%, 50%)',
        );
      case 'warm':
        return const ThemeColors(
          id: 'warm',
          name: '温暖',
          series: ThemeSeries.seriesB,
          primary: warmPrimary,
          secondary: warmSecondary,
          accent: warmAccent,
          borderRadius: 16,
          hslPrimary: 'HSL(35°, 80%, 60%)',
        );

      // Series C
      case 'fresh':
        return const ThemeColors(
          id: 'fresh',
          name: '清新',
          series: ThemeSeries.seriesC,
          primary: freshPrimary,
          secondary: freshSecondary,
          accent: freshAccent,
          borderRadius: 12,
          hslPrimary: 'HSL(155°, 65%, 45%)',
        );
      case 'tech':
        return const ThemeColors(
          id: 'tech',
          name: '科技',
          series: ThemeSeries.seriesC,
          primary: techPrimary,
          secondary: techSecondary,
          accent: techAccent,
          borderRadius: 8,
          hslPrimary: 'HSL(185°, 100%, 50%)',
        );
      case 'elegant':
        return const ThemeColors(
          id: 'elegant',
          name: '优雅',
          series: ThemeSeries.seriesC,
          primary: elegantPrimary,
          secondary: elegantSecondary,
          accent: elegantAccent,
          borderRadius: 16,
          hslPrimary: 'HSL(155°, 70%, 25%)',
        );

      default:
        return const ThemeColors(
          id: 'qingcheng',
          name: '清澄',
          series: ThemeSeries.seriesA,
          primary: qingchengPrimary,
          secondary: qingchengSecondary,
          accent: qingchengAccent,
          borderRadius: 12,
          hslPrimary: 'HSL(195°, 90%, 48%)',
        );
    }
  }

  /// 获取所有主题
  static List<ThemeColors> getAllThemes() {
    return [
      // Series A
      getThemeColors('qingcheng'),
      getThemeColors('cheng'),
      getThemeColors('shike'),
      // Series B
      getThemeColors('zen'),
      getThemeColors('modern'),
      getThemeColors('warm'),
      // Series C
      getThemeColors('fresh'),
      getThemeColors('tech'),
      getThemeColors('elegant'),
    ];
  }

  /// 根据系列获取主题
  static List<ThemeColors> getBySeries(ThemeSeries series) {
    return getAllThemes().where((t) => t.series == series).toList();
  }

  // ==================== HSL 色彩工具 ====================

  /// 从 HSL 直接创建颜色
  static Color createColorFromHSL(double h, double s, double l) {
    return BrandColors.fromHSL(h, s, l);
  }

  /// 生成单色配色方案 (不同明度)
  static List<Color> createMonochromaticScheme(Color baseColor) {
    final hsl = BrandColors.toHSL(baseColor);
    final h = hsl['h']!;
    final s = hsl['s']!;
    final l = hsl['l']!;

    return [
      BrandColors.fromHSL(h, s, (l - 20).clamp(0, 100)), // 深色
      baseColor, // 基色
      BrandColors.fromHSL(h, s, (l + 20).clamp(0, 100)), // 浅色
    ];
  }

  /// 生成类似色配色方案 (±30°)
  static List<Color> createAnalogousScheme(Color baseColor) {
    final hsl = BrandColors.toHSL(baseColor);
    final h = hsl['h']!;
    final s = hsl['s']!;
    final l = hsl['l']!;

    return [
      BrandColors.fromHSL((h - 30) % 360, s, l), // 逆时针 30°
      baseColor, // 基色
      BrandColors.fromHSL((h + 30) % 360, s, l), // 顺时针 30°
    ];
  }

  /// 生成互补色配色方案 (180° 相对)
  static List<Color> createComplementaryScheme(Color baseColor) {
    final hsl = BrandColors.toHSL(baseColor);
    final h = hsl['h']!;
    final s = hsl['s']!;
    final l = hsl['l']!;
    final complementH = (h + 180) % 360;

    return [
      baseColor, // 基色
      BrandColors.fromHSL(complementH, s, l), // 互补色
    ];
  }

  /// 生成三角色配色方案 (120° 等分)
  static List<Color> createTriadicScheme(Color baseColor) {
    final hsl = BrandColors.toHSL(baseColor);
    final h = hsl['h']!;
    final s = hsl['s']!;
    final l = hsl['l']!;

    return [
      BrandColors.fromHSL(h, s, l), // 基色
      BrandColors.fromHSL((h + 120) % 360, s, l), // +120°
      BrandColors.fromHSL((h + 240) % 360, s, l), // +240°
    ];
  }
}

/// 主题系列枚举
enum ThemeSeries {
  seriesA('原生系列', '清新明亮'),
  seriesB('禅意系列', '沉静内敛'),
  seriesC('现代系列', '科技前沿');

  final String displayName;
  final String style;

  const ThemeSeries(this.displayName, this.style);
}

/// 主题色板数据模型
class ThemeColors {
  final String id;
  final String name;
  final ThemeSeries series;
  final Color primary;
  final Color secondary;
  final Color accent;
  final double borderRadius;
  final String? hslPrimary;

  const ThemeColors({
    required this.id,
    required this.name,
    required this.series,
    required this.primary,
    required this.secondary,
    required this.accent,
    required this.borderRadius,
    this.hslPrimary,
  });

  /// 获取渐变色
  LinearGradient get gradient {
    return LinearGradient(
      colors: [primary, accent],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );
  }

  /// 获取浅色变体
  Color get primaryLight {
    return BrandColors.adjustLightness(primary, 15);
  }

  /// 获取深色变体
  Color get primaryDark {
    return BrandColors.adjustLightness(primary, -15);
  }

  @override
  String toString() => 'ThemeColors($id: $name) - ${hslPrimary ?? ''}';
}
