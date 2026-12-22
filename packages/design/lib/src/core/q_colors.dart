import 'package:flutter/material.dart';

/// 清诚品牌色彩系统
///
/// 基于品牌 logo 提取的核心色值，采用 HSL 色彩理论
///
/// 品牌元素与 HSL 对应：
/// - 火焰橙红：HSL(14°, 85%, 50%) - 能量、变革、热情
/// - 深墨绿：HSL(165°, 50%, 20%) - 自然、稳定、可持续
/// - 新芽绿：HSL(120°, 45%, 55%) - 新生、希望、成长
/// - 暖金棕：HSL(45°, 85%, 40%) - 土壤、根系、传统智慧
class QColors {
  QColors._();

  // ==================== 核心品牌色 (HSL 定义) ====================

  /// 火焰橙红 - HSL(14°, 85%, 50%)
  static const Color flameOrange = Color(0xFFE64A19);
  static const Color flameOrangeLight = Color(0xFFFF6B35);
  static const Color flameOrangeDark = Color(0xFFBF360C);

  /// 深墨绿 - HSL(165°, 50%, 20%)
  static const Color deepForest = Color(0xFF1A4B3D);
  static const Color deepForestLight = Color(0xFF2E5D4A);
  static const Color deepForestDark = Color(0xFF0D3A2E);

  /// 新芽绿 - HSL(120°, 45%, 55%)
  static const Color sproutGreen = Color(0xFF4CAF50);
  static const Color sproutGreenLight = Color(0xFF66BB6A);
  static const Color sproutGreenDark = Color(0xFF388E3C);

  /// 暖金棕 - HSL(45°, 85%, 40%)
  static const Color warmBronze = Color(0xFFA67C00);
  static const Color warmBronzeLight = Color(0xFFC9A227);
  static const Color warmBronzeDark = Color(0xFF8B6914);

  /// 碎银子暖黄色 - 统一主色调 (#FFB800)
  static const Color warmYellow = Color(0xFFFFB800);
  static const Color warmYellowLight = Color(0xFFFFCC33);
  static const Color warmYellowDark = Color(0xFFE5A600);

  // ==================== 中性色 ====================

  static const Color pureWhite = Color(0xFFFFFFFF);
  static const Color offWhite = Color(0xFFFAFAFA);
  static const Color lightGray = Color(0xFFF5F5F5);
  static const Color mediumGray = Color(0xFF9E9E9E);
  static const Color darkGray = Color(0xFF616161);
  static const Color charcoal = Color(0xFF424242);
  static const Color nearBlack = Color(0xFF212121);
  static const Color pureBlack = Color(0xFF000000);

  // ==================== 暖调中性色板（新基调，对齐设计稿） ====================
  //
  // 家族共享骨架：暖米白底 + 暖近黑文字 + 暖边框，所有 App 统一使用。
  // 与旧的冷调中性色（pureWhite/offWhite/lightGray）并存，互不破坏。

  /// 暖米白 - 页面背景（浅色）
  static const Color warmBackground = Color(0xFFFAF7F2);
  /// 暖近黑 - 主文字
  static const Color warmForeground = Color(0xFF1F1A15);
  /// 纯白 - 卡片背景（浅色）
  static const Color warmCard = Color(0xFFFFFFFF);
  /// 卡片前景文字
  static const Color warmCardForeground = Color(0xFF1F1A15);
  /// 暖浅灰 - 次级表面/底纹
  static const Color warmMuted = Color(0xFFF1EAE0);
  /// 暖中灰 - 次级文字
  static const Color warmMutedForeground = Color(0xFF6B5E51);
  /// 暖浅文字 - 三级文字/占位
  static const Color warmSubtleForeground = Color(0xFF9C8D7E);
  /// 暖边框
  static const Color warmBorder = Color(0xFFE8DCCB);
  /// 暖输入框边框
  static const Color warmInput = Color(0xFFE8DCCB);
  /// 暖分隔线
  static const Color warmDivider = Color(0xFFEFE6D8);

  // ---- 暖调中性色板（暗色模式） ----
  /// 暖深底 - 页面背景（暗色）
  static const Color warmBackgroundDark = Color(0xFF15120F);
  /// 暖浅米 - 主文字（暗色）
  static const Color warmForegroundDark = Color(0xFFF5EFE6);
  /// 暖深卡 - 卡片背景（暗色）
  static const Color warmCardDark = Color(0xFF1E1A15);
  /// 卡片前景文字（暗色）
  static const Color warmCardForegroundDark = Color(0xFFF5EFE6);
  /// 暖深灰 - 次级表面（暗色）
  static const Color warmMutedDark = Color(0xFF2A241D);
  /// 暖浅灰 - 次级文字（暗色）
  static const Color warmMutedForegroundDark = Color(0xFFA89B89);
  /// 暖浅文字（暗色）
  static const Color warmSubtleForegroundDark = Color(0xFF7A6E5E);
  /// 暖边框（暗色）
  static const Color warmBorderDark = Color(0xFF332C24);
  /// 暖输入框边框（暗色）
  static const Color warmInputDark = Color(0xFF332C24);
  /// 暖分隔线（暗色）
  static const Color warmDividerDark = Color(0xFF2A241D);

  // ==================== 语义色 ====================

  static const Color success = Color(0xFF10B981);
  static const Color successLight = Color(0xFF34D399);
  static const Color successDark = Color(0xFF059669);

  static const Color warning = Color(0xFFF59E0B);
  static const Color warningLight = Color(0xFFFBBF24);
  static const Color warningDark = Color(0xFFD97706);

  static const Color error = Color(0xFFEF4444);
  static const Color errorLight = Color(0xFFF87171);
  static const Color errorDark = Color(0xFFDC2626);

  static const Color info = Color(0xFF3B82F6);
  static const Color infoLight = Color(0xFF60A5FA);
  static const Color infoDark = Color(0xFF2563EB);

  // ==================== 渐变色 (基于品牌色) ====================

  static const LinearGradient flameGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [flameOrange, flameOrangeLight],
  );

  static const LinearGradient forestGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [deepForestDark, deepForestLight],
  );

  static const LinearGradient yinYangGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [flameOrange, deepForest],
  );

  static const LinearGradient sproutGradient = LinearGradient(
    begin: Alignment.bottomCenter,
    end: Alignment.topCenter,
    colors: [flameOrangeLight, sproutGreen],
  );

  // ==================== HSL 色彩工具 ====================

  /// 从 HSL 创建 Color
  static Color fromHSL(double h, double s, double l) {
    final hNorm = h / 360;
    final sNorm = s / 100;
    final lNorm = l / 100;

    if (sNorm == 0) {
      final gray = (lNorm * 255).round();
      return Color.fromARGB(255, gray, gray, gray);
    }

    double hue2rgb(double p, double q, double t) {
      double tNorm = t;
      if (tNorm < 0) tNorm += 1;
      if (tNorm > 1) tNorm -= 1;
      if (tNorm < 1 / 6) return p + (q - p) * 6 * tNorm;
      if (tNorm < 1 / 2) return q;
      if (tNorm < 2 / 3) return p + (q - p) * (2 / 3 - tNorm) * 6;
      return p;
    }

    final q = lNorm < 0.5 ? lNorm * (1 + sNorm) : lNorm + sNorm - lNorm * sNorm;
    final p = 2 * lNorm - q;

    final r = hue2rgb(p, q, hNorm + 1 / 3);
    final g = hue2rgb(p, q, hNorm);
    final b = hue2rgb(p, q, hNorm - 1 / 3);

    return Color.fromARGB(
      255,
      (r * 255).round(),
      (g * 255).round(),
      (b * 255).round(),
    );
  }

  /// 从 Color 获取 HSL 值
  static Map<String, double> toHSL(Color color) {
    final r = color.r;
    final g = color.g;
    final b = color.b;

    final max = r > g ? (r > b ? r : b) : (g > b ? g : b);
    final min = r < g ? (r < b ? r : b) : (g < b ? g : b);
    final delta = max - min;

    double h = 0;
    if (delta != 0) {
      if (max == r) {
        h = ((g - b) / delta) % 6;
      } else if (max == g) {
        h = (b - r) / delta + 2;
      } else {
        h = (r - g) / delta + 4;
      }
    }
    h = ((h * 60).clamp(0, 360)).toDouble();
    if (h < 0) h += 360;

    final l = (max + min) / 2;
    final s = delta == 0 ? 0 : delta / (1 - (2 * l - 1).abs());

    return {'h': h, 's': s * 100, 'l': l * 100};
  }

  /// 调整颜色明度
  static Color adjustLightness(Color color, double amount) {
    final hsl = toHSL(color);
    final newL = (hsl['l']! + amount).clamp(0.0, 100.0);
    return fromHSL(hsl['h']!, hsl['s']!, newL);
  }

  /// 调整颜色饱和度
  static Color adjustSaturation(Color color, double amount) {
    final hsl = toHSL(color);
    final newS = (hsl['s']! + amount).clamp(0.0, 100.0);
    return fromHSL(hsl['h']!, newS, hsl['l']!);
  }

  /// 创建 MaterialColor
  static MaterialColor createMaterialColor(Color color) {
    final strengths = <double>[.05, .1, .2, .3, .4, .5, .6, .7, .8, .9];
    final swatch = <int, Color>{};

    for (final strength in strengths) {
      final ds = 0.5 - strength;
      final r =
          (color.r + (ds < 0 ? color.r : (1 - color.r)) * ds).round()
              .clamp(0, 255);
      final g =
          (color.g + (ds < 0 ? color.g : (1 - color.g)) * ds).round()
              .clamp(0, 255);
      final b =
          (color.b + (ds < 0 ? color.b : (1 - color.b)) * ds).round()
              .clamp(0, 255);
      swatch[(strength * 1000).round()] = Color.fromARGB(255, r, g, b);
    }
    return MaterialColor(color.toARGB32(), swatch);
  }

  /// 获取品牌色的 HSL 表示
  static String getHSLString(Color color) {
    final hsl = toHSL(color);
    return 'HSL(${hsl['h']!.toStringAsFixed(0)}°, ${hsl['s']!.toStringAsFixed(0)}%, ${hsl['l']!.toStringAsFixed(0)}%)';
  }

  /// 验证颜色是否符合品牌色彩规范
  static bool isBrandColor(Color color) {
    const brandColors = [flameOrange, deepForest, sproutGreen, warmBronze];

    for (final brandColor in brandColors) {
      final hsl1 = toHSL(color);
      final hsl2 = toHSL(brandColor);

      final hDiff = (hsl1['h']! - hsl2['h']!).abs();
      final sDiff = (hsl1['s']! - hsl2['s']!).abs();
      final lDiff = (hsl1['l']! - hsl2['l']!).abs();

      if (hDiff < 15 && sDiff < 20 && lDiff < 20) {
        return true;
      }
    }
    return false;
  }
}
