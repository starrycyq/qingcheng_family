import 'package:flutter/material.dart';
import '../core/core.dart';
import '../manager/q_theme_provider.dart';
import '../theme/theme.dart';

/// 清诚应用卡片 - 统一的内容卡片组件
///
/// 特色：
/// - 多种预设样式（标准、突出、渐变、极简）
/// - 支持图标、标题、副标题组合
/// - 支持点击效果
/// - 支持自定义内容
/// - 内置动画效果
class QAppCard extends StatelessWidget {
  /// 卡片主内容
  final Widget child;

  /// 卡片标题
  final String? title;

  /// 卡片副标题
  final String? subtitle;

  /// 左侧图标
  final IconData? icon;

  /// 图标背景色
  final Color? iconBackgroundColor;

  /// 图标颜色
  final Color? iconColor;

  /// 右侧尾部组件
  final Widget? trailing;

  /// 点击回调
  final VoidCallback? onTap;

  /// 长按回调
  final VoidCallback? onLongPress;

  /// 卡片样式类型
  final QAppCardStyle style;

  /// 内边距
  final EdgeInsetsGeometry? padding;

  /// 外边距
  final EdgeInsetsGeometry? margin;

  /// 高度（可选）
  final double? height;

  /// 宽度（可选，默认填满）
  final double? width;

  /// 是否显示阴影
  final bool showShadow;

  /// 背景颜色（覆盖默认）
  final Color? backgroundColor;

  /// 边框颜色
  final Color? borderColor;

  /// 圆角大小
  final double? borderRadius;

  const QAppCard({
    super.key,
    required this.child,
    this.title,
    this.subtitle,
    this.icon,
    this.iconBackgroundColor,
    this.iconColor,
    this.trailing,
    this.onTap,
    this.onLongPress,
    this.style = QAppCardStyle.standard,
    this.padding,
    this.margin,
    this.height,
    this.width,
    this.showShadow = true,
    this.backgroundColor,
    this.borderColor,
    this.borderRadius,
  });

  /// 创建突出样式卡片（带图标背景）
  const QAppCard.featured({
    super.key,
    required this.child,
    required this.title,
    this.subtitle,
    required this.icon,
    this.iconBackgroundColor,
    this.iconColor,
    this.trailing,
    this.onTap,
    this.onLongPress,
    this.padding,
    this.margin,
    this.height,
    this.width,
    this.showShadow = true,
    this.backgroundColor,
    this.borderColor,
    this.borderRadius,
  }) : style = QAppCardStyle.featured;

  /// 创建渐变样式卡片
  const QAppCard.gradient({
    super.key,
    required this.child,
    this.title,
    this.subtitle,
    this.icon,
    this.iconBackgroundColor,
    this.iconColor = QColors.pureWhite,
    this.trailing,
    this.onTap,
    this.onLongPress,
    this.padding,
    this.margin,
    this.height,
    this.width,
    this.showShadow = true,
    this.borderColor,
    this.borderRadius,
  })  : style = QAppCardStyle.gradient,
        backgroundColor = null;

  /// 创建极简样式卡片（无边框、无阴影）
  const QAppCard.minimal({
    super.key,
    required this.child,
    this.title,
    this.subtitle,
    this.icon,
    this.iconBackgroundColor,
    this.iconColor,
    this.trailing,
    this.onTap,
    this.onLongPress,
    this.padding,
    this.margin,
    this.height,
    this.width,
    this.backgroundColor,
    this.borderColor,
    this.borderRadius,
  })  : style = QAppCardStyle.minimal,
        showShadow = false;

  /// 创建统计数字卡片
  const QAppCard.stat({
    super.key,
    required String value,
    required String label,
    required IconData icon,
    this.iconBackgroundColor,
    this.iconColor,
    this.onTap,
    this.margin,
    this.width,
    this.showShadow = true,
    this.backgroundColor,
    this.borderColor,
    this.borderRadius,
  })  : style = QAppCardStyle.stat,
        child = const SizedBox.shrink(),
        title = value,
        subtitle = label,
        icon = icon,
        trailing = null,
        onLongPress = null,
        padding = null,
        height = null;

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);

    return Container(
      width: width,
      height: height,
      margin: margin ?? const EdgeInsets.only(bottom: 16),
      decoration: _buildDecoration(theme),
      child: Material(
        color: Colors.transparent,
        borderRadius: _buildBorderRadius(theme),
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          borderRadius: _buildBorderRadius(theme),
          child: Padding(
            padding: _buildPadding(),
            child: _buildContent(theme),
          ),
        ),
      ),
    );
  }

  BoxDecoration _buildDecoration(QThemeData theme) {
    final radius = borderRadius ?? theme.borderRadiusValue;

    switch (style) {
      case QAppCardStyle.gradient:
        return BoxDecoration(
          gradient: theme.gradient,
          borderRadius: BorderRadius.circular(radius),
          boxShadow: showShadow ? theme.shadows : null,
        );
      case QAppCardStyle.minimal:
        return BoxDecoration(
          color: backgroundColor ?? theme.surfaceColor.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(radius),
          border: borderColor != null
              ? Border.all(color: borderColor!.withValues(alpha: 0.1))
              : null,
        );
      default:
        return BoxDecoration(
          color: backgroundColor ?? theme.cardColor,
          borderRadius: BorderRadius.circular(radius),
          boxShadow: showShadow ? theme.shadows : null,
          border: borderColor != null
              ? Border.all(color: borderColor!.withValues(alpha: 0.1))
              : null,
        );
    }
  }

  BorderRadius _buildBorderRadius(QThemeData theme) {
    final radius = borderRadius ?? theme.borderRadiusValue;
    return BorderRadius.circular(radius);
  }

  EdgeInsetsGeometry _buildPadding() {
    if (padding != null) return padding!;

    switch (style) {
      case QAppCardStyle.stat:
        return const EdgeInsets.all(16);
      case QAppCardStyle.minimal:
        return const EdgeInsets.all(12);
      default:
        return const EdgeInsets.all(16);
    }
  }

  Widget _buildContent(QThemeData theme) {
    if (style == QAppCardStyle.stat) {
      return _buildStatContent(theme);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (title != null || icon != null || trailing != null)
          _buildHeader(theme),
        if (title != null || icon != null) const SizedBox(height: 12),
        child,
      ],
    );
  }

  Widget _buildHeader(QThemeData theme) {
    return Row(
      children: [
        if (icon != null) ...[
          _buildIcon(theme),
          const SizedBox(width: 12),
        ],
        if (title != null)
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title!,
                  style: QTextStyles.titleMedium.copyWith(
                    color: style == QAppCardStyle.gradient
                        ? QColors.pureWhite
                        : theme.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: QTextStyles.bodySmall.copyWith(
                      color: style == QAppCardStyle.gradient
                          ? QColors.pureWhite.withValues(alpha: 0.8)
                          : theme.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        if (trailing != null) trailing!,
      ],
    );
  }

  Widget _buildIcon(QThemeData theme) {
    final bgColor = iconBackgroundColor ??
        (style == QAppCardStyle.gradient
            ? QColors.pureWhite.withValues(alpha: 0.2)
            : theme.primaryColor.withValues(alpha: 0.1));

    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: QRadii.mdRadius,
      ),
      child: Icon(
        icon,
        color: iconColor ??
            (style == QAppCardStyle.gradient
                ? QColors.pureWhite
                : theme.primaryColor),
        size: 22,
      ),
    );
  }

  Widget _buildStatContent(QThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            if (icon != null) ...[
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: iconBackgroundColor ??
                      theme.primaryColor.withValues(alpha: 0.1),
                  borderRadius: QRadii.smRadius,
                ),
                child: Icon(
                  icon,
                  color: iconColor ?? theme.primaryColor,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title!,
                    style: QTextStyles.headlineMedium.copyWith(
                      color: theme.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    subtitle!,
                    style: QTextStyles.bodySmall.copyWith(
                      color: theme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// 卡片样式枚举
enum QAppCardStyle {
  /// 标准样式 - 白色背景、阴影
  standard,

  /// 突出样式 - 带图标背景
  featured,

  /// 渐变样式 - 渐变背景
  gradient,

  /// 极简样式 - 无边框、无阴影
  minimal,

  /// 统计样式 - 数字展示
  stat,
}
