import 'package:flutter/material.dart';
import '../core/core.dart';
import '../manager/q_theme_provider.dart';
import '../theme/theme.dart';

/// 清诚卡片 - 标志性容器组件
///
/// 统一规范：1px浅灰投影、固定圆角12px、hover/按压反馈
class QCard extends StatefulWidget {
  final Widget child;
  final String? title;
  final String? subtitle;
  final IconData? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool useGradient;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;

  const QCard({
    super.key,
    required this.child,
    this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.useGradient = false,
    this.padding,
    this.margin,
  });

  @override
  State<QCard> createState() => _QCardState();
}

class _QCardState extends State<QCard> {
  bool _isHovered = false;
  bool _isPressed = false;

  /// 统一卡片阴影：1px浅灰投影
  static const List<BoxShadow> _cardShadow = [
    BoxShadow(
      color: Color(0x15000000), // 浅灰色阴影
      offset: Offset(0, 1),
      blurRadius: 3,
      spreadRadius: 0,
    ),
  ];

  /// hover/按压时的阴影增强
  static const List<BoxShadow> _hoverShadow = [
    BoxShadow(
      color: Color(0x20000000),
      offset: Offset(0, 2),
      blurRadius: 6,
      spreadRadius: 0,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final isInteractive = widget.onTap != null;

    // 统一圆角：12px
    const cardRadius = BorderRadius.all(Radius.circular(12));

    // hover/按压反馈：底色轻微变色
    Color cardColor = widget.useGradient ? Colors.transparent : theme.cardColor;
    if (isInteractive && _isHovered && !_isPressed) {
      cardColor = theme.cardColor.withValues(alpha: 0.95);
    }
    if (isInteractive && _isPressed) {
      cardColor = theme.cardColor.withValues(alpha: 0.90);
    }

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTapDown: isInteractive
            ? (_) => setState(() => _isPressed = true)
            : null,
        onTapUp: isInteractive
            ? (_) => setState(() => _isPressed = false)
            : null,
        onTapCancel: isInteractive
            ? () => setState(() => _isPressed = false)
            : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: widget.margin ?? const EdgeInsets.symmetric(vertical: 6),
          decoration: BoxDecoration(
            gradient: widget.useGradient ? theme.gradient : null,
            color: widget.useGradient ? null : cardColor,
            borderRadius: cardRadius,
            boxShadow: isInteractive && _isHovered ? _hoverShadow : _cardShadow,
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: cardRadius,
            child: InkWell(
              onTap: widget.onTap,
              borderRadius: cardRadius,
              child: Padding(
                padding: widget.padding ?? EdgeInsets.all(QSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (widget.title != null ||
                        widget.leading != null ||
                        widget.trailing != null)
                      _buildHeader(theme),
                    widget.child,
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(QThemeData theme) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          if (widget.leading != null) ...[
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                gradient: theme.gradient,
                borderRadius: QRadii.smRadius,
              ),
              child: Icon(widget.leading, color: QColors.pureWhite, size: 20),
            ),
            const SizedBox(width: 12),
          ],
          if (widget.title != null)
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.title!,
                    style: QTextStyles.titleMedium.copyWith(
                      color: widget.useGradient
                          ? QColors.pureWhite
                          : theme.textPrimary,
                    ),
                  ),
                  if (widget.subtitle != null)
                    Text(
                      widget.subtitle!,
                      style: QTextStyles.bodySmall.copyWith(
                        color: widget.useGradient
                            ? QColors.pureWhite.withValues(alpha: 0.8)
                            : theme.textSecondary,
                      ),
                    ),
                ],
              ),
            ),
          if (widget.trailing != null) widget.trailing!,
        ],
      ),
    );
  }
}

/// 清诚统计卡片 - 数据展示专用
class QStatCard extends StatelessWidget {
  final String label;
  final String value;
  final String? unit;
  final IconData? icon;
  final double? progress;
  final bool isPositiveGood;
  final String? trend;

  const QStatCard({
    super.key,
    required this.label,
    required this.value,
    this.unit,
    this.icon,
    this.progress,
    this.isPositiveGood = true,
    this.trend,
  });

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);

    return Container(
      padding: EdgeInsets.all(QSpacing.lg),
      decoration: BoxDecoration(
        gradient: theme.gradient,
        borderRadius: theme.borderRadius,
        boxShadow: theme.shadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  if (icon != null) ...[
                    Icon(
                      icon,
                      color: QColors.pureWhite.withValues(alpha: 0.9),
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    label,
                    style: QTextStyles.labelMedium.copyWith(
                      color: QColors.pureWhite.withValues(alpha: 0.9),
                    ),
                  ),
                ],
              ),
              if (trend != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: QColors.pureWhite.withValues(alpha: 0.2),
                    borderRadius: QRadii.smRadius,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isPositiveGood
                            ? Icons.trending_up
                            : Icons.trending_down,
                        color: QColors.pureWhite,
                        size: 14,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        trend!,
                        style: QTextStyles.labelSmall.copyWith(
                          color: QColors.pureWhite,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: QTextStyles.numeric.copyWith(color: QColors.pureWhite),
              ),
              if (unit != null) ...[
                const SizedBox(width: 4),
                Text(
                  unit!,
                  style: QTextStyles.labelLarge.copyWith(
                    color: QColors.pureWhite.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ],
          ),
          if (progress != null) ...[
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: QRadii.fullRadius,
              child: LinearProgressIndicator(
                value: progress!.clamp(0.0, 1.0),
                backgroundColor: QColors.pureWhite.withValues(alpha: 0.2),
                valueColor: const AlwaysStoppedAnimation(QColors.pureWhite),
                minHeight: 6,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${(progress! * 100).toInt()}%',
              style: QTextStyles.labelSmall.copyWith(
                color: QColors.pureWhite.withValues(alpha: 0.8),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// 清诚列表项
class QListTile extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool showDivider;

  const QListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);

    return Column(
      children: [
        InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                if (leading != null) ...[
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: theme.primaryColor.withValues(alpha: 0.1),
                      borderRadius: QRadii.mdRadius,
                    ),
                    child: Icon(leading, color: theme.primaryColor, size: 22),
                  ),
                  const SizedBox(width: 14),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: QTextStyles.titleSmall.copyWith(
                          color: theme.textPrimary,
                        ),
                      ),
                      if (subtitle != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(
                            subtitle!,
                            style: QTextStyles.bodySmall.copyWith(
                              color: theme.textSecondary,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                if (trailing != null) trailing!,
                if (trailing == null && onTap != null)
                  Icon(Icons.chevron_right, color: theme.textHint, size: 20),
              ],
            ),
          ),
        ),
        if (showDivider)
          Divider(
            height: 1,
            indent: leading != null ? 74 : 16,
            endIndent: 16,
            color: theme.textHint.withValues(alpha: 0.15),
          ),
      ],
    );
  }
}
