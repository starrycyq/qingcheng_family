import 'package:flutter/material.dart';
import '../core/core.dart';
import '../manager/q_theme_provider.dart';
import '../theme/theme.dart';

/// 清诚应用Header - 统一的应用顶部标题栏组件
///
/// 特色：
/// - 渐变背景装饰
/// - 图标 + 标题 + 副标题组合
/// - 支持右侧操作按钮
/// - 支持自定义底部内容
/// - 动画入场效果
class QAppHeader extends StatelessWidget {
  /// 应用图标
  final IconData icon;

  /// 主标题
  final String title;

  /// 副标题/描述
  final String? subtitle;

  /// 图标背景渐变色（可选，默认使用主题渐变）
  final List<Color>? iconGradient;

  /// 图标颜色（默认白色）
  final Color? iconColor;

  /// 右侧操作按钮
  final List<Widget>? actions;

  /// 底部扩展内容
  final Widget? bottom;

  /// 是否使用渐变背景
  final bool useGradientBackground;

  /// 背景渐变颜色
  final List<Color>? backgroundGradient;

  /// 内边距
  final EdgeInsetsGeometry padding;

  /// 标题文字大小
  final double? titleSize;

  /// 是否显示返回按钮
  final bool showBackButton;

  /// 返回按钮回调
  final VoidCallback? onBack;

  const QAppHeader({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.iconGradient,
    this.iconColor,
    this.actions,
    this.bottom,
    this.useGradientBackground = false,
    this.backgroundGradient,
    this.padding = const EdgeInsets.fromLTRB(20, 60, 20, 24),
    this.titleSize,
    this.showBackButton = false,
    this.onBack,
  });

  /// 创建带渐变背景的Header（用于首页）
  const QAppHeader.gradient({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.iconGradient,
    this.iconColor,
    this.actions,
    this.bottom,
    this.backgroundGradient,
    this.padding = const EdgeInsets.fromLTRB(20, 60, 20, 24),
    this.titleSize,
    this.showBackButton = false,
    this.onBack,
  }) : useGradientBackground = true;

  /// 创建简洁版Header（用于子页面）
  const QAppHeader.compact({
    super.key,
    this.icon = Icons.arrow_back_ios,
    required this.title,
    this.subtitle,
    this.iconGradient,
    this.iconColor,
    this.actions,
    this.bottom,
    this.backgroundGradient,
    this.padding = const EdgeInsets.fromLTRB(16, 20, 16, 16),
    this.titleSize,
    this.showBackButton = true,
    this.onBack,
  }) : useGradientBackground = false;

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        gradient: useGradientBackground
            ? LinearGradient(
                colors:
                    backgroundGradient ??
                    [
                      theme.primaryColor.withValues(alpha: 0.1),
                      theme.backgroundColor,
                    ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              )
            : null,
        color: useGradientBackground ? null : theme.backgroundColor,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              if (showBackButton) ...[
                _buildBackButton(theme),
                const SizedBox(width: 12),
              ] else ...[
                _buildIcon(theme),
                const SizedBox(width: 16),
              ],
              Expanded(child: _buildTitle(theme)),
              if (actions != null) ...[
                const SizedBox(width: 12),
                Row(mainAxisSize: MainAxisSize.min, children: actions!),
              ],
            ],
          ),
          if (bottom != null) ...[const SizedBox(height: 20), bottom!],
        ],
      ),
    );
  }

  Widget _buildBackButton(QThemeData theme) {
    return Builder(
      builder: (context) => Material(
        color: theme.surfaceColor,
        borderRadius: QRadii.mdRadius,
        child: InkWell(
          onTap: onBack ?? () => Navigator.of(context).maybePop(),
          borderRadius: QRadii.mdRadius,
          child: Container(
            padding: const EdgeInsets.all(10),
            child: Icon(
              Icons.arrow_back_ios,
              color: theme.textPrimary,
              size: 20,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIcon(QThemeData theme) {
    final gradientColors = iconGradient ?? theme.gradientColors;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: QRadii.lgRadius,
        boxShadow: [
          BoxShadow(
            color: gradientColors[0].withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Icon(icon, color: iconColor ?? QColors.pureWhite, size: 28),
    );
  }

  Widget _buildTitle(QThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style:
              (titleSize != null
                      ? QTextStyles.headlineMedium.copyWith(fontSize: titleSize)
                      : QTextStyles.headlineMedium)
                  .copyWith(
                    color: theme.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 4),
          Text(
            subtitle!,
            style: QTextStyles.bodyMedium.copyWith(color: theme.textSecondary),
          ),
        ],
      ],
    );
  }
}
