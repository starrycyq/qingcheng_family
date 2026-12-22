import 'package:flutter/material.dart';
import '../core/core.dart';
import '../manager/q_theme_provider.dart';
import '../theme/theme.dart';
import 'q_buttons.dart';

/// 清诚空状态组件 - 统一的空数据展示
///
/// 特色：
/// - 多种预设图标和文案
/// - 支持自定义图标、标题、描述
/// - 支持操作按钮
/// - 动画效果
/// - 适用于列表、搜索、错误等场景
class QEmptyState extends StatelessWidget {
  /// 图标
  final IconData icon;

  /// 主标题
  final String title;

  /// 描述文字
  final String? description;

  /// 操作按钮文字
  final String? actionLabel;

  /// 操作按钮回调
  final VoidCallback? onAction;

  /// 次要操作按钮文字
  final String? secondaryActionLabel;

  /// 次要操作按钮回调
  final VoidCallback? onSecondaryAction;

  /// 图标大小
  final double iconSize;

  /// 图标颜色
  final Color? iconColor;

  /// 图标背景颜色
  final Color? iconBackgroundColor;

  /// 是否显示动画
  final bool animated;

  /// 操作按钮宽度
  final double? actionWidth;

  /// 内边距
  final EdgeInsetsGeometry padding;

  const QEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.description,
    this.actionLabel,
    this.onAction,
    this.secondaryActionLabel,
    this.onSecondaryAction,
    this.iconSize = 80,
    this.iconColor,
    this.iconBackgroundColor,
    this.actionWidth,
    this.animated = true,
    this.padding = const EdgeInsets.all(40),
  });

  /// 创建数据为空状态
  const QEmptyState.data({
    super.key,
    String? title,
    this.description,
    this.actionLabel,
    this.onAction,
    this.secondaryActionLabel,
    this.onSecondaryAction,
    this.actionWidth,
    this.animated = true,
    this.padding = const EdgeInsets.all(40),
  }) : icon = Icons.inbox_outlined,
       title = title ?? '暂无数据',
       iconSize = 80,
       iconColor = null,
       iconBackgroundColor = null;

  /// 创建搜索为空状态
  const QEmptyState.search({
    super.key,
    String? title,
    this.description,
    this.actionLabel,
    this.onAction,
    this.secondaryActionLabel,
    this.onSecondaryAction,
    this.actionWidth,
    this.animated = true,
    this.padding = const EdgeInsets.all(40),
  }) : icon = Icons.search_off_outlined,
       title = title ?? '未找到结果',
       iconSize = 80,
       iconColor = null,
       iconBackgroundColor = null;

  /// 创建网络错误状态
  const QEmptyState.network({
    super.key,
    String? title,
    this.description,
    this.actionLabel,
    this.onAction,
    this.secondaryActionLabel,
    this.onSecondaryAction,
    this.actionWidth,
    this.animated = true,
    this.padding = const EdgeInsets.all(40),
  }) : icon = Icons.wifi_off_outlined,
       title = title ?? '网络连接失败',
       iconSize = 80,
       iconColor = null,
       iconBackgroundColor = null;

  /// 创建错误状态
  const QEmptyState.error({
    super.key,
    String? title,
    this.description,
    this.actionLabel,
    this.onAction,
    this.secondaryActionLabel,
    this.onSecondaryAction,
    this.actionWidth,
    this.animated = true,
    this.padding = const EdgeInsets.all(40),
  }) : icon = Icons.error_outline,
       title = title ?? '出错了',
       iconSize = 80,
       iconColor = null,
       iconBackgroundColor = null;

  /// 创建收藏/喜欢为空状态
  const QEmptyState.favorite({
    super.key,
    String? title,
    this.description,
    this.actionLabel,
    this.onAction,
    this.secondaryActionLabel,
    this.onSecondaryAction,
    this.actionWidth,
    this.animated = true,
    this.padding = const EdgeInsets.all(40),
  }) : icon = Icons.favorite_border,
       title = title ?? '暂无收藏',
       iconSize = 80,
       iconColor = null,
       iconBackgroundColor = null;

  /// 创建通知为空状态
  const QEmptyState.notification({
    super.key,
    String? title,
    this.description,
    this.actionLabel,
    this.onAction,
    this.secondaryActionLabel,
    this.onSecondaryAction,
    this.actionWidth,
    this.animated = true,
    this.padding = const EdgeInsets.all(40),
  }) : icon = Icons.notifications_none_outlined,
       title = title ?? '暂无通知',
       iconSize = 80,
       iconColor = null,
       iconBackgroundColor = null;

  /// 创建购物车为空状态
  const QEmptyState.cart({
    super.key,
    String? title,
    this.description,
    this.actionLabel,
    this.onAction,
    this.secondaryActionLabel,
    this.onSecondaryAction,
    this.actionWidth,
    this.animated = true,
    this.padding = const EdgeInsets.all(40),
  }) : icon = Icons.shopping_cart_outlined,
       title = title ?? '购物车是空的',
       iconSize = 80,
       iconColor = null,
       iconBackgroundColor = null;

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);

    Widget content = Padding(
      padding: padding,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _buildIcon(theme),
          const SizedBox(height: 24),
          _buildTitle(theme),
          if (description != null) ...[
            const SizedBox(height: 8),
            _buildDescription(theme),
          ],
          if (actionLabel != null) ...[
            const SizedBox(height: 32),
            _buildActions(theme),
          ],
        ],
      ),
    );

    if (animated) {
      content = AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: content,
      );
    }

    return Center(child: content);
  }

  Widget _buildIcon(QThemeData theme) {
    final bgColor =
        iconBackgroundColor ?? theme.primaryColor.withValues(alpha: 0.1);
    final fgColor = iconColor ?? theme.primaryColor;

    return Container(
      width: iconSize + 40,
      height: iconSize + 40,
      decoration: BoxDecoration(color: bgColor, shape: BoxShape.circle),
      child: Icon(icon, size: iconSize * 0.5, color: fgColor),
    );
  }

  Widget _buildTitle(QThemeData theme) {
    return Text(
      title,
      style: QTextStyles.titleLarge.copyWith(
        color: theme.textPrimary,
        fontWeight: FontWeight.w600,
      ),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildDescription(QThemeData theme) {
    return Text(
      description!,
      style: QTextStyles.bodyMedium.copyWith(color: theme.textSecondary),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildActions(QThemeData theme) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (actionLabel != null)
          QGradientButton(
            onPressed: onAction,
            label: actionLabel!,
            icon: Icons.refresh,
            width: actionWidth,
          ),
        if (secondaryActionLabel != null) ...[
          const SizedBox(height: 12),
          TextButton(
            onPressed: onSecondaryAction,
            child: Text(
              secondaryActionLabel!,
              style: QTextStyles.bodyMedium.copyWith(
                color: theme.textSecondary,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// 带插画的空状态组件
class QEmptyStateWithIllustration extends StatelessWidget {
  /// 插画资源路径
  final String illustrationAsset;

  /// 主标题
  final String title;

  /// 描述文字
  final String? description;

  /// 操作按钮文字
  final String? actionLabel;

  /// 操作按钮回调
  final VoidCallback? onAction;

  /// 插画高度
  final double illustrationHeight;

  /// 是否显示动画
  final bool animated;

  const QEmptyStateWithIllustration({
    super.key,
    required this.illustrationAsset,
    required this.title,
    this.description,
    this.actionLabel,
    this.onAction,
    this.illustrationHeight = 200,
    this.animated = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);

    Widget content = Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Image.asset(
            illustrationAsset,
            height: illustrationHeight,
            fit: BoxFit.contain,
          ),
          const SizedBox(height: 32),
          Text(
            title,
            style: QTextStyles.titleLarge.copyWith(
              color: theme.textPrimary,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
          if (description != null) ...[
            const SizedBox(height: 8),
            Text(
              description!,
              style: QTextStyles.bodyMedium.copyWith(
                color: theme.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
          if (actionLabel != null) ...[
            const SizedBox(height: 32),
            QGradientButton(onPressed: onAction, label: actionLabel!),
          ],
        ],
      ),
    );

    if (animated) {
      content = AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: content,
      );
    }

    return Center(child: content);
  }
}
