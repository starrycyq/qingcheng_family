import 'package:flutter/material.dart';
import 'package:design/design.dart';

/// 现代化文章内容卡片组件
///
/// 将 Markdown 内容转换为视觉化的卡片展示
class ModernArticleCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget content;
  final IconData? icon;
  final List<Color>? iconColors;
  final Color? backgroundColor;

  const ModernArticleCard({
    super.key,
    required this.title,
    this.subtitle,
    required this.content,
    this.icon,
    this.iconColors,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<QThemeData>();

    return Container(
      margin: const EdgeInsets.only(bottom: QSpacing.lg),
      decoration: BoxDecoration(
        color: backgroundColor ?? theme?.cardColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
          BoxShadow(
            color: (iconColors?.first ?? theme?.primaryColor ?? Colors.blue)
                .withValues(alpha: 0.06),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(theme),
          Padding(padding: const EdgeInsets.all(QSpacing.xl), child: content),
        ],
      ),
    );
  }

  Widget _buildHeader(QThemeData? theme) {
    if (icon == null && subtitle == null) {
      return const SizedBox.shrink();
    }

    final colors = iconColors ?? [theme?.primaryColor ?? Colors.blue];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(QSpacing.xl),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            colors.first.withValues(alpha: 0.08),
            if (colors.length > 1) colors.last.withValues(alpha: 0.04),
          ],
        ),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: Row(
        children: [
          if (icon != null) ...[
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: colors),
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: colors.first.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(icon, color: Colors.white, size: 24),
            ),
            const SizedBox(width: QSpacing.md),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: theme?.textPrimary,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: QSpacing.xs),
                  Text(
                    subtitle!,
                    style: TextStyle(fontSize: 14, color: theme?.textSecondary),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 核心概念卡片
class ConceptCard extends StatelessWidget {
  final String concept;
  final String explanation;
  final List<Color>? colors;

  const ConceptCard({
    super.key,
    required this.concept,
    required this.explanation,
    this.colors,
  });

  @override
  Widget build(BuildContext context) {
    return ModernArticleCard(
      title: '核心概念',
      subtitle: '一句话看懂',
      icon: Icons.lightbulb_rounded,
      iconColors: colors ?? [const Color(0xFFF59E0B), const Color(0xFFEF4444)],
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(QSpacing.lg),
            decoration: BoxDecoration(
              color: (colors?.first ?? const Color(0xFFF59E0B)).withValues(
                alpha: 0.1,
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: (colors?.first ?? const Color(0xFFF59E0B)).withValues(
                  alpha: 0.2,
                ),
                width: 2,
              ),
            ),
            child: Text(
              concept,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: colors?.first ?? const Color(0xFFF59E0B),
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(height: QSpacing.md),
          Text(
            explanation,
            style: TextStyle(
              fontSize: 15,
              color: Theme.of(context).extension<QThemeData>()?.textSecondary,
              height: 1.8,
            ),
          ),
        ],
      ),
    );
  }
}

/// 要点列表卡片
class PointsCard extends StatelessWidget {
  final String title;
  final List<String> points;
  final List<Color>? colors;

  const PointsCard({
    super.key,
    required this.title,
    required this.points,
    this.colors,
  });

  @override
  Widget build(BuildContext context) {
    return ModernArticleCard(
      title: title,
      icon: Icons.checklist_rounded,
      iconColors: colors ?? [const Color(0xFF10B981), const Color(0xFF3B82F6)],
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: points.asMap().entries.map((entry) {
          final index = entry.key;
          final point = entry.value;

          return Padding(
            padding: EdgeInsets.only(
              bottom: index < points.length - 1 ? QSpacing.md : 0,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.only(top: QSpacing.sm),
                  decoration: BoxDecoration(
                    color: colors?.first ?? const Color(0xFF10B981),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(width: QSpacing.md),
                Expanded(
                  child: Text(
                    point,
                    style: TextStyle(
                      fontSize: 15,
                      color: Theme.of(
                        context,
                      ).extension<QThemeData>()?.textPrimary,
                      height: 1.6,
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

/// 对比表格卡片
class ComparisonCard extends StatelessWidget {
  final String title;
  final Map<String, List<String>> comparison;
  final List<Color>? colors;

  const ComparisonCard({
    super.key,
    required this.title,
    required this.comparison,
    this.colors,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<QThemeData>();

    return ModernArticleCard(
      title: title,
      icon: Icons.compare_arrows_rounded,
      iconColors: colors ?? [const Color(0xFF6366F1), const Color(0xFF8B5CF6)],
      content: Container(
        decoration: BoxDecoration(
          color: theme?.cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color:
                theme?.textHint.withValues(alpha: 0.1) ??
                Colors.grey.withValues(alpha: 0.1),
            width: 1,
          ),
        ),
        child: Column(
          children: comparison.entries.map((entry) {
            final key = entry.key;
            final values = entry.value;

            return Container(
              padding: const EdgeInsets.all(QSpacing.md),
              decoration: BoxDecoration(
                color: comparison.keys.first == key
                    ? (colors?.first ?? const Color(0xFF6366F1)).withValues(
                        alpha: 0.05,
                      )
                    : null,
                border: Border(
                  bottom: BorderSide(
                    color:
                        theme?.textHint.withValues(alpha: 0.1) ??
                        Colors.grey.withValues(alpha: 0.1),
                    width: 1,
                  ),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      key,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: theme?.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: QSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: values.map((value) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: QSpacing.xs),
                          child: Text(
                            value,
                            style: TextStyle(
                              fontSize: 14,
                              color: theme?.textSecondary,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

/// 总结卡片
class SummaryCard extends StatelessWidget {
  final String title;
  final String summary;
  final List<Color>? colors;

  const SummaryCard({
    super.key,
    required this.title,
    required this.summary,
    this.colors,
  });

  @override
  Widget build(BuildContext context) {
    return ModernArticleCard(
      title: title,
      icon: Icons.format_quote_rounded,
      iconColors: colors ?? [const Color(0xFFEC4899), const Color(0xFFF43F5E)],
      backgroundColor: (colors?.first ?? const Color(0xFFEC4899)).withValues(
        alpha: 0.03,
      ),
      content: Container(
        padding: const EdgeInsets.all(QSpacing.lg),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              (colors?.first ?? const Color(0xFFEC4899)).withValues(
                alpha: 0.08,
              ),
              (colors?.last ?? const Color(0xFFF43F5E)).withValues(alpha: 0.04),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: (colors?.first ?? const Color(0xFFEC4899)).withValues(
              alpha: 0.2,
            ),
            width: 2,
          ),
        ),
        child: Text(
          summary,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: colors?.first ?? const Color(0xFFEC4899),
            height: 1.6,
            fontStyle: FontStyle.italic,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

/// 小贴士卡片 - 浅绿色背景 + 灯泡图标
/// 用于展示实用技巧和建议
class TipsCard extends StatelessWidget {
  final String title;
  final String content;
  final List<String>? tips;

  const TipsCard({super.key, this.title = '小贴士', this.content = '', this.tips});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<QThemeData>();
    const tipColor = Color(0xFF10B981);
    const tipColorLight = Color(0xFFD1FAE5);

    return Container(
      margin: const EdgeInsets.only(bottom: QSpacing.lg),
      padding: const EdgeInsets.all(QSpacing.xl),
      decoration: BoxDecoration(
        color: tipColorLight.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: tipColor.withValues(alpha: 0.3), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: tipColor.withValues(alpha: 0.1),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: tipColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.lightbulb_rounded,
                  color: tipColor,
                  size: 22,
                ),
              ),
              const SizedBox(width: QSpacing.md),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: tipColor,
                ),
              ),
            ],
          ),
          if (content.isNotEmpty) ...[
            const SizedBox(height: QSpacing.md),
            Text(
              content,
              style: TextStyle(
                fontSize: 15,
                color: theme?.textPrimary,
                height: 1.7,
              ),
            ),
          ],
          if (tips != null && tips!.isNotEmpty) ...[
            const SizedBox(height: QSpacing.md),
            ...tips!.map(
              (tip) => Padding(
                padding: const EdgeInsets.only(bottom: QSpacing.sm),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      margin: const EdgeInsets.only(top: 8),
                      decoration: BoxDecoration(
                        color: tipColor,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    const SizedBox(width: QSpacing.sm),
                    Expanded(
                      child: Text(
                        tip,
                        style: TextStyle(
                          fontSize: 14,
                          color: theme?.textPrimary,
                          height: 1.6,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// 警告卡片 - 浅橙色背景 + 警告图标
/// 用于展示重要提醒和注意事项
class WarningCard extends StatelessWidget {
  final String title;
  final String content;
  final List<String>? warnings;

  const WarningCard({
    super.key,
    this.title = '注意事项',
    this.content = '',
    this.warnings,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<QThemeData>();
    const warningColor = Color(0xFFF59E0B);
    const warningColorLight = Color(0xFFFEF3C7);

    return Container(
      margin: const EdgeInsets.only(bottom: QSpacing.lg),
      padding: const EdgeInsets.all(QSpacing.xl),
      decoration: BoxDecoration(
        color: warningColorLight.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: warningColor.withValues(alpha: 0.4),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: warningColor.withValues(alpha: 0.1),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: warningColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.warning_amber_rounded,
                  color: warningColor,
                  size: 22,
                ),
              ),
              const SizedBox(width: QSpacing.md),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: warningColor,
                ),
              ),
            ],
          ),
          if (content.isNotEmpty) ...[
            const SizedBox(height: QSpacing.md),
            Text(
              content,
              style: TextStyle(
                fontSize: 15,
                color: theme?.textPrimary,
                height: 1.7,
              ),
            ),
          ],
          if (warnings != null && warnings!.isNotEmpty) ...[
            const SizedBox(height: QSpacing.md),
            ...warnings!.map(
              (warning) => Padding(
                padding: const EdgeInsets.only(bottom: QSpacing.sm),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      margin: const EdgeInsets.only(top: 8),
                      decoration: BoxDecoration(
                        color: warningColor,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    const SizedBox(width: QSpacing.sm),
                    Expanded(
                      child: Text(
                        warning,
                        style: TextStyle(
                          fontSize: 14,
                          color: theme?.textPrimary,
                          height: 1.6,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// 高亮总结卡片 - 渐变背景 + 高亮样式
/// 用于展示关键结论和总结性内容
class HighlightSummaryCard extends StatelessWidget {
  final String title;
  final String summary;
  final List<Color>? gradientColors;

  const HighlightSummaryCard({
    super.key,
    this.title = '一句话总结',
    required this.summary,
    this.gradientColors,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<QThemeData>();
    final colors =
        gradientColors ?? const [Color(0xFF6366F1), Color(0xFF8B5CF6)];

    return Container(
      margin: const EdgeInsets.only(bottom: QSpacing.lg),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: colors.first.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Container(
        margin: const EdgeInsets.all(2),
        padding: const EdgeInsets.all(QSpacing.xl),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              colors.first.withValues(alpha: 0.08),
              colors.last.withValues(alpha: 0.12),
            ],
          ),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: colors),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.auto_awesome,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
                const SizedBox(width: QSpacing.md),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: colors.first,
                  ),
                ),
              ],
            ),
            const SizedBox(height: QSpacing.lg),
            Container(
              padding: const EdgeInsets.all(QSpacing.lg),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: colors.first.withValues(alpha: 0.2),
                  width: 1.5,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.format_quote_rounded,
                    color: colors.first.withValues(alpha: 0.5),
                    size: 28,
                  ),
                  const SizedBox(width: QSpacing.sm),
                  Expanded(
                    child: Text(
                      summary,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: theme?.textPrimary,
                        height: 1.6,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
