import 'package:flutter/material.dart';
import '../core/core.dart';
import 'q_theme_data.dart';

/// 清诚预设主题集合
///
/// 9套主题，3个系列：
/// - Series A: 原生系列 (清澄、赤诚、噬嗑)
/// - Series B: 禅意系列 (禅意、简约、温暖)
/// - Series C: 现代系列 (清新、科技、优雅)
class QThemes {
  QThemes._();

  // ==================== 新基调：四色品牌主题 ====================
  //
  // 家族共享暖调中性色板（暖米白底 + 暖近黑文字 + 暖边框），
  // 每个 App 映射一种品牌色作 primaryColor，通过 QThemeProvider 切换。
  // 圆角克制（最大 16），阴影暖调且克制（静态表面 alpha <= 0.05）。

  /// 火焰主题 - 火焰橙红 · 能量/变革/AI中枢（家族主色）
  static QThemeData get flame => const QThemeData(
    id: 'flame',
    name: '火焰',
    description: '火焰橙红 · 能量/变革',
    primaryColor: QColors.flameOrange,
    secondaryColor: QColors.flameOrangeLight,
    accentColor: QColors.warmYellow,
    successColor: QColors.success,
    warningColor: QColors.warning,
    errorColor: QColors.error,
    backgroundColor: QColors.warmBackground,
    surfaceColor: QColors.warmCard,
    cardColor: QColors.warmCard,
    textPrimary: QColors.warmForeground,
    textSecondary: QColors.warmMutedForeground,
    textHint: QColors.warmSubtleForeground,
    infoColor: QColors.info,
    gradientColors: [QColors.flameOrange, QColors.flameOrangeLight],
    borderRadiusValue: 16,
    shadows: QShadows.warmMd,
  );

  /// 深墨主题 - 深墨绿 · 自然/稳定/可持续
  static QThemeData get forest => const QThemeData(
    id: 'forest',
    name: '深墨',
    description: '深墨绿 · 自然/稳定',
    primaryColor: QColors.deepForest,
    secondaryColor: QColors.deepForestLight,
    accentColor: QColors.warmYellow,
    successColor: QColors.success,
    warningColor: QColors.warning,
    errorColor: QColors.error,
    backgroundColor: QColors.warmBackground,
    surfaceColor: QColors.warmCard,
    cardColor: QColors.warmCard,
    textPrimary: QColors.warmForeground,
    textSecondary: QColors.warmMutedForeground,
    textHint: QColors.warmSubtleForeground,
    infoColor: QColors.info,
    gradientColors: [QColors.deepForestDark, QColors.deepForestLight],
    borderRadiusValue: 16,
    shadows: QShadows.warmMd,
  );

  /// 新芽主题 - 新芽绿 · 新生/成长/学习（主色深一档保证白字对比）
  static QThemeData get sprout => const QThemeData(
    id: 'sprout',
    name: '新芽',
    description: '新芽绿 · 新生/成长',
    primaryColor: QColors.sproutGreenDark,
    secondaryColor: QColors.sproutGreen,
    accentColor: QColors.warmYellow,
    successColor: QColors.success,
    warningColor: QColors.warning,
    errorColor: QColors.error,
    backgroundColor: QColors.warmBackground,
    surfaceColor: QColors.warmCard,
    cardColor: QColors.warmCard,
    textPrimary: QColors.warmForeground,
    textSecondary: QColors.warmMutedForeground,
    textHint: QColors.warmSubtleForeground,
    infoColor: QColors.info,
    gradientColors: [QColors.sproutGreenDark, QColors.sproutGreen],
    borderRadiusValue: 16,
    shadows: QShadows.warmMd,
  );

  /// 暖金主题 - 暖金棕 · 土壤/传统/财务/时间（主色深一档保证白字对比）
  static QThemeData get bronze => const QThemeData(
    id: 'bronze',
    name: '暖金',
    description: '暖金棕 · 土壤/传统',
    primaryColor: QColors.warmBronzeDark,
    secondaryColor: QColors.warmBronze,
    accentColor: QColors.warmYellow,
    successColor: QColors.success,
    warningColor: QColors.warning,
    errorColor: QColors.error,
    backgroundColor: QColors.warmBackground,
    surfaceColor: QColors.warmCard,
    cardColor: QColors.warmCard,
    textPrimary: QColors.warmForeground,
    textSecondary: QColors.warmMutedForeground,
    textHint: QColors.warmSubtleForeground,
    infoColor: QColors.info,
    gradientColors: [QColors.warmBronzeDark, QColors.warmBronze],
    borderRadiusValue: 16,
    shadows: QShadows.warmMd,
  );

  // ==================== Series A: 原生系列 ====================

  /// 清澄主题 - 清新明亮（默认主题）统一暖黄色主色
  static QThemeData get qingcheng => const QThemeData(
    id: 'qingcheng',
    name: '清澄',
    description: '清新明亮 · 暖黄系',
    primaryColor: QColors.warmYellow,
    secondaryColor: Color(0xFF38BDF8),
    accentColor: Color(0xFF06B6D4),
    successColor: Color(0xFF10B981),
    warningColor: Color(0xFFF59E0B),
    errorColor: Color(0xFFEF4444),
    backgroundColor: Color(0xFFF8FAFC),
    surfaceColor: Color(0xFFFFFFFF),
    cardColor: Color(0xFFFFFFFF),
    textPrimary: Color(0xFF1E293B),
    textSecondary: Color(0xFF64748B),
    textHint: Color(0xFF94A3B8),
    infoColor: Color(0xFF3B82F6),
    gradientColors: [
      QColors.warmYellow,
      QColors.warmYellowLight,
      Color(0xFF10B981),
    ],
    borderRadiusValue: 12,
    shadows: QShadows.md,
  );

  /// 赤诚主题 - 热烈赤诚，统一暖黄色主色
  static QThemeData get cheng => const QThemeData(
    id: 'cheng',
    name: '赤诚',
    description: '热烈赤诚 · 暖黄系',
    primaryColor: QColors.warmYellow,
    secondaryColor: Color(0xFFFB923C),
    accentColor: Color(0xFFEF4444),
    successColor: Color(0xFF4CAF50),
    warningColor: Color(0xFFF59E0B),
    errorColor: Color(0xFFEF4444),
    backgroundColor: Color(0xFFFFFBEB),
    surfaceColor: Color(0xFFFFFFFF),
    cardColor: Color(0xFFFFFFFF),
    textPrimary: Color(0xFF1A0A00),
    textSecondary: Color(0xFF6B4423),
    textHint: Color(0xFFA67C52),
    infoColor: Color(0xFF60A5FA),
    gradientColors: [
      QColors.warmYellow,
      QColors.warmYellowLight,
      Color(0xFFEF4444),
    ],
    borderRadiusValue: 16,
    shadows: QShadows.md,
  );

  /// 噬嗑主题 - 火雷噬嗑（AI中枢主题），统一暖黄色主色
  static QThemeData get shike => const QThemeData(
    id: 'shike',
    name: '噬嗑',
    description: '火雷噬嗑 · 暖黄系',
    primaryColor: QColors.warmYellow,
    secondaryColor: Color(0xFF8B5CF6),
    accentColor: Color(0xFFA78BFA),
    successColor: Color(0xFF4CAF50),
    warningColor: Color(0xFFF59E0B),
    errorColor: Color(0xFFEF4444),
    backgroundColor: Color(0xFF1A1A2E),
    surfaceColor: Color(0xFF16213E),
    cardColor: Color(0xFF1E2744),
    textPrimary: Color(0xFFFFFFFF),
    textSecondary: Color(0xFF94A3B8),
    textHint: Color(0xFF64748B),
    infoColor: Color(0xFF818CF8),
    gradientColors: [
      QColors.warmYellow,
      QColors.warmYellowLight,
      Color(0xFFA78BFA),
    ],
    borderRadiusValue: 8,
    shadows: QShadows.md,
  );

  // ==================== Series B: 禅意系列 ====================

  /// 禅意主题 - 素雅禅意，统一暖黄色主色
  static QThemeData get zen => const QThemeData(
    id: 'zen',
    name: '禅意',
    description: '素雅禅意 · 暖黄系',
    primaryColor: QColors.warmYellow,
    secondaryColor: Color(0xFF2E5D4A),
    accentColor: Color(0xFFA67C00),
    successColor: Color(0xFF10B981),
    warningColor: Color(0xFFF59E0B),
    errorColor: Color(0xFFEF4444),
    backgroundColor: Color(0xFFFAF9F6),
    surfaceColor: Color(0xFFFFFFFF),
    cardColor: Color(0xFFFFFFFF),
    textPrimary: Color(0xFF111827),
    textSecondary: Color(0xFF6B7280),
    textHint: Color(0xFF9CA3AF),
    infoColor: Color(0xFF6B7280),
    gradientColors: [
      QColors.warmYellow,
      QColors.warmYellowLight,
      Color(0xFFA67C00),
    ],
    borderRadiusValue: 12,
    shadows: QShadows.sm,
  );

  /// 简约主题 - 简约灰调，统一暖黄色主色
  static QThemeData get modern => const QThemeData(
    id: 'modern',
    name: '简约',
    description: '简约灰调 · 暖黄系',
    primaryColor: QColors.warmYellow,
    secondaryColor: Color(0xFF58D68D),
    accentColor: Color(0xFF1ABC9C),
    successColor: Color(0xFF10B981),
    warningColor: Color(0xFFF59E0B),
    errorColor: Color(0xFFEF4444),
    backgroundColor: Color(0xFFFFFFFF),
    surfaceColor: Color(0xFFFFFFFF),
    cardColor: Color(0xFFFFFFFF),
    textPrimary: Color(0xFF263238),
    textSecondary: Color(0xFF78909C),
    textHint: Color(0xFFB0BEC5),
    infoColor: Color(0xFF78909C),
    gradientColors: [
      QColors.warmYellow,
      QColors.warmYellowLight,
      Color(0xFF1ABC9C),
    ],
    borderRadiusValue: 12,
    shadows: QShadows.md,
  );

  /// 温暖主题 - 暖金棕色，统一暖黄色主色
  static QThemeData get warm => const QThemeData(
    id: 'warm',
    name: '温暖',
    description: '暖金棕色 · 暖黄系',
    primaryColor: QColors.warmYellow,
    secondaryColor: Color(0xFFF7DC6F),
    accentColor: Color(0xFFD68910),
    successColor: Color(0xFF4CAF50),
    warningColor: Color(0xFFFFC107),
    errorColor: Color(0xFFE53935),
    backgroundColor: Color(0xFFFFFBF5),
    surfaceColor: Color(0xFFFFFFFF),
    cardColor: Color(0xFFFFFFFF),
    textPrimary: Color(0xFF3D2E00),
    textSecondary: Color(0xFF6B5A1E),
    textHint: Color(0xFFA68C52),
    infoColor: Color(0xFFD4A373),
    gradientColors: [
      QColors.warmYellow,
      QColors.warmYellowLight,
      Color(0xFFD68910),
    ],
    borderRadiusValue: 16,
    shadows: QShadows.sm,
  );

  // ==================== Series C: 现代系列 ====================

  /// 清新主题 - 新芽绿色，统一暖黄色主色
  static QThemeData get fresh => const QThemeData(
    id: 'fresh',
    name: '清新',
    description: '新芽绿色 · 暖黄系',
    primaryColor: QColors.warmYellow,
    secondaryColor: Color(0xFF58D68D),
    accentColor: Color(0xFF1ABC9C),
    successColor: Color(0xFF00BCD4),
    warningColor: Color(0xFFFFC107),
    errorColor: Color(0xFFE53935),
    backgroundColor: Color(0xFFF5F9F7),
    surfaceColor: Color(0xFFFFFFFF),
    cardColor: Color(0xFFFFFFFF),
    textPrimary: Color(0xFF1B5E20),
    textSecondary: Color(0xFF388E3C),
    textHint: Color(0xFF81C784),
    infoColor: Color(0xFF4CAF50),
    gradientColors: [
      QColors.warmYellow,
      QColors.warmYellowLight,
      Color(0xFF1ABC9C),
    ],
    borderRadiusValue: 12,
    shadows: QShadows.md,
  );

  /// 科技主题 - 科技蓝调，统一暖黄色主色
  static QThemeData get tech => const QThemeData(
    id: 'tech',
    name: '科技',
    description: '科技蓝调 · 暖黄系',
    primaryColor: QColors.warmYellow,
    secondaryColor: Color(0xFF00FF88),
    accentColor: Color(0xFF00B8D4),
    successColor: Color(0xFF00E676),
    warningColor: Color(0xFFFFEB3B),
    errorColor: Color(0xFFFF5252),
    backgroundColor: Color(0xFF0A0A0A),
    surfaceColor: Color(0xFF1B2838),
    cardColor: Color(0xFF1B2838),
    textPrimary: Color(0xFFFFFFFF),
    textSecondary: Color(0xFF90CAF9),
    textHint: Color(0xFF64B5F6),
    infoColor: Color(0xFF42A5F5),
    gradientColors: [
      QColors.warmYellow,
      QColors.warmYellowLight,
      Color(0xFF00B8D4),
    ],
    borderRadiusValue: 8,
    shadows: QShadows.lg,
  );

  /// 优雅主题 - 优雅深紫，统一暖黄色主色
  static QThemeData get elegant => const QThemeData(
    id: 'elegant',
    name: '优雅',
    description: '优雅深紫 · 暖黄系',
    primaryColor: QColors.warmYellow,
    secondaryColor: Color(0xFFC9A962),
    accentColor: Color(0xFFD4AF37),
    successColor: Color(0xFF4CAF50),
    warningColor: Color(0xFFFFC107),
    errorColor: Color(0xFFE91E63),
    backgroundColor: Color(0xFF0F1419),
    surfaceColor: Color(0xFF1A2332),
    cardColor: Color(0xFF1A2332),
    textPrimary: Color(0xFFFFFFFF),
    textSecondary: Color(0xFFC9A962),
    textHint: Color(0xFF8B7355),
    infoColor: Color(0xFF9E9E9E),
    gradientColors: [
      QColors.warmYellow,
      QColors.warmYellowLight,
      Color(0xFFD4AF37),
    ],
    borderRadiusValue: 16,
    shadows: QShadows.lg,
  );

  // ==================== 快速获取 ====================

  static QThemeData get(QThemeType type) => switch (type) {
    QThemeType.flame => flame,
    QThemeType.forest => forest,
    QThemeType.sprout => sprout,
    QThemeType.bronze => bronze,
    QThemeType.qingcheng => qingcheng,
    QThemeType.cheng => cheng,
    QThemeType.shike => shike,
    QThemeType.zen => zen,
    QThemeType.modern => modern,
    QThemeType.warm => warm,
    QThemeType.fresh => fresh,
    QThemeType.tech => tech,
    QThemeType.elegant => elegant,
  };

  static QThemeData byId(String id) => switch (id) {
    'flame' => flame,
    'forest' => forest,
    'sprout' => sprout,
    'bronze' => bronze,
    'qingcheng' => qingcheng,
    'cheng' => cheng,
    'shike' => shike,
    'zen' => zen,
    'modern' => modern,
    'warm' => warm,
    'fresh' => fresh,
    'tech' => tech,
    'elegant' => elegant,
    _ => flame, // 新基调默认主题
  };

  /// 四色品牌主题（新基调，推荐使用）
  static List<QThemeData> get brandThemes => [flame, forest, sprout, bronze];

  static List<QThemeData> get all => [
    flame,
    forest,
    sprout,
    bronze,
    qingcheng,
    cheng,
    shike,
    zen,
    modern,
    warm,
    fresh,
    tech,
    elegant,
  ];

  /// 按系列筛选主题
  ///
  /// [series] 系列标识：'seriesA'（原生）/ 'seriesB'（禅意）/ 'seriesC'（现代）
  /// 四色品牌主题不属于任何系列，传入品牌 id 时返回对应单主题。
  static List<QThemeData> bySeries(String series) {
    const seriesThemeIds = {
      'seriesA': ['qingcheng', 'cheng', 'shike'],
      'seriesB': ['zen', 'modern', 'warm'],
      'seriesC': ['fresh', 'tech', 'elegant'],
    };
    final ids = seriesThemeIds[series];
    if (ids != null) {
      return all.where((t) => ids.contains(t.id)).toList();
    }
    // 兼容直接传主题 id（如 bySeries('flame')）
    return all.where((t) => t.id == series).toList();
  }
}
