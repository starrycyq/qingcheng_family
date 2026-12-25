import 'package:flutter/material.dart';
import '../config/animation_config.dart';
import '../core/core.dart';
import '../manager/q_theme_provider.dart';
import '../theme/theme.dart';

/// Material Design 卡片组件
///
/// 核心特性：
/// 1. 水波纹反馈 - 所有可点击元素使用InkWell
/// 2. 阴影状态变化 - hover/聚焦时阴影加深，点击时阴影变浅
/// 3. 圆角16dp - 柔和感
/// 4. 内边距16dp - 内容不贴边
class MaterialCard extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Color? backgroundColor;
  final Color? rippleColor;
  final bool useGradient;
  final Gradient? gradient;
  final double borderRadius;
  final bool enableShadowAnimation;
  final ElevationLevel elevationLevel;

  /// 是否是结果卡片（使用更高阴影）
  final bool isResultCard;

  const MaterialCard({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.padding,
    this.margin,
    this.backgroundColor,
    this.rippleColor,
    this.useGradient = false,
    this.gradient,
    this.borderRadius = 16,
    this.enableShadowAnimation = true,
    this.elevationLevel = ElevationLevel.defaultLevel,
    this.isResultCard = false,
  });

  @override
  State<MaterialCard> createState() => _MaterialCardState();
}

class _MaterialCardState extends State<MaterialCard> {
  bool _isHovered = false;
  bool _isPressed = false;

  List<BoxShadow> _getShadows() {
    if (!widget.enableShadowAnimation) {
      return widget.isResultCard
          ? MaterialElevation.level12
          : MaterialElevation.level4;
    }

    if (_isPressed) {
      return MaterialElevation.level2;
    }
    if (_isHovered) {
      return MaterialElevation.level8;
    }
    if (widget.isResultCard) {
      return MaterialElevation.level12;
    }
    return MaterialElevation.level4;
  }

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final bgColor = widget.backgroundColor ?? theme.cardColor;
    final borderRadius = BorderRadius.circular(widget.borderRadius);
    final rippleColor =
        widget.rippleColor ?? theme.primaryColor.withValues(alpha: 0.12);

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTapDown: widget.onTap != null
            ? (_) => setState(() => _isPressed = true)
            : null,
        onTapUp: widget.onTap != null
            ? (_) => setState(() => _isPressed = false)
            : null,
        onTapCancel: widget.onTap != null
            ? () => setState(() => _isPressed = false)
            : null,
        child: AnimatedContainer(
          duration: MaterialAnimationConfig.shadowDuration,
          curve: MaterialAnimationConfig.shadowCurve,
          margin:
              widget.margin ??
              const EdgeInsets.symmetric(vertical: 6, horizontal: 0),
          decoration: BoxDecoration(
            gradient: widget.useGradient
                ? (widget.gradient ?? theme.gradient)
                : null,
            color: widget.useGradient ? null : bgColor,
            borderRadius: borderRadius,
            boxShadow: _getShadows(),
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: borderRadius,
            child: widget.onTap != null
                ? InkWell(
                    onTap: widget.onTap,
                    onLongPress: widget.onLongPress,
                    borderRadius: borderRadius,
                    splashColor: rippleColor,
                    highlightColor: rippleColor.withValues(alpha: 0.5),
                    child: Padding(
                      padding: widget.padding ?? const EdgeInsets.all(16),
                      child: widget.child,
                    ),
                  )
                : Padding(
                    padding: widget.padding ?? const EdgeInsets.all(16),
                    child: widget.child,
                  ),
          ),
        ),
      ),
    );
  }
}

/// 阴影层级枚举
enum ElevationLevel {
  level0,
  level2,
  defaultLevel, // 4dp
  level8,
  level12,
}

/// Material Design 标题卡片
///
/// 带有标题、副标题和图标前缀的卡片
class MaterialTitleCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData? leadingIcon;
  final Widget? trailing;
  final Widget child;
  final VoidCallback? onTap;
  final bool useGradient;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;

  const MaterialTitleCard({
    super.key,
    required this.title,
    this.subtitle,
    this.leadingIcon,
    this.trailing,
    required this.child,
    this.onTap,
    this.useGradient = false,
    this.padding,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);

    return MaterialCard(
      onTap: onTap,
      useGradient: useGradient,
      padding: padding,
      margin: margin,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [_buildHeader(theme), child],
      ),
    );
  }

  Widget _buildHeader(QThemeData theme) {
    final textColor = useGradient ? QColors.pureWhite : theme.textPrimary;
    final subTextColor = useGradient
        ? QColors.pureWhite.withValues(alpha: 0.8)
        : theme.textSecondary;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          if (leadingIcon != null) ...[
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                gradient: useGradient ? null : theme.gradient,
                color: useGradient ? QColors.pureWhite.withValues(alpha: 0.2) : null,
                borderRadius: QRadii.smRadius,
              ),
              child: Icon(
                leadingIcon,
                color: useGradient ? QColors.pureWhite : QColors.pureWhite,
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
                  title,
                  style: QTextStyles.titleMedium.copyWith(color: textColor),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: QTextStyles.bodySmall.copyWith(color: subTextColor),
                  ),
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

/// Material Design 结果卡片
///
/// 用于展示重要结果，具有更高的阴影层级和动画效果
class MaterialResultCard extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Color? backgroundColor;
  final Gradient? gradient;
  final bool showWithAnimation;

  const MaterialResultCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.backgroundColor,
    this.gradient,
    this.showWithAnimation = true,
  });

  @override
  State<MaterialResultCard> createState() => _MaterialResultCardState();
}

class _MaterialResultCardState extends State<MaterialResultCard> {
  bool _hasAnimated = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.showWithAnimation && !_hasAnimated) {
      _hasAnimated = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final bgColor =
        widget.backgroundColor ?? theme.successColor.withValues(alpha: 0.05);
    final hasGradient = widget.gradient != null;

    final card = MaterialCard(
      isResultCard: true,
      enableShadowAnimation: true,
      backgroundColor: hasGradient ? null : bgColor,
      useGradient: hasGradient,
      gradient: widget.gradient,
      padding: widget.padding ?? const EdgeInsets.all(20),
      margin: widget.margin ?? const EdgeInsets.symmetric(vertical: 8),
      child: widget.child,
    );

    if (widget.showWithAnimation && _hasAnimated) {
      return MaterialAnimationConfig.resultReveal(child: card);
    }
    return card;
  }
}

/// Material Design 统计卡片
///
/// 用于数据展示，带有进度条和趋势指示
class MaterialStatCard extends StatelessWidget {
  final String label;
  final String value;
  final String? unit;
  final IconData? icon;
  final double? progress;
  final bool isPositiveGood;
  final String? trend;
  final Gradient? gradient;
  final VoidCallback? onTap;

  const MaterialStatCard({
    super.key,
    required this.label,
    required this.value,
    this.unit,
    this.icon,
    this.progress,
    this.isPositiveGood = true,
    this.trend,
    this.gradient,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final grad = gradient ?? theme.gradient;

    return MaterialCard(
      onTap: onTap,
      useGradient: true,
      gradient: grad,
      isResultCard: true,
      padding: const EdgeInsets.all(20),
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

/// Material Design 列表项
///
/// 带有水波纹反馈的列表项组件
class MaterialListItem extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData? leadingIcon;
  final Color? leadingIconColor;
  final Widget? trailing;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool showDivider;
  final EdgeInsetsGeometry? padding;

  const MaterialListItem({
    super.key,
    required this.title,
    this.subtitle,
    this.leadingIcon,
    this.leadingIconColor,
    this.trailing,
    this.onTap,
    this.onLongPress,
    this.showDivider = true,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final iconColor = leadingIconColor ?? theme.primaryColor;

    return Column(
      children: [
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            onLongPress: onLongPress,
            splashColor: theme.primaryColor.withValues(alpha: 0.12),
            highlightColor: theme.primaryColor.withValues(alpha: 0.08),
            child: Padding(
              padding:
                  padding ??
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  if (leadingIcon != null) ...[
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: iconColor.withValues(alpha: 0.1),
                        borderRadius: QRadii.mdRadius,
                      ),
                      child: Icon(leadingIcon, color: iconColor, size: 22),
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
        ),
        if (showDivider)
          Divider(
            height: 1,
            indent: leadingIcon != null ? 74 : 16,
            endIndent: 16,
            color: theme.textHint.withValues(alpha: 0.15),
          ),
      ],
    );
  }
}

/// Material Design 可展开卡片
///
/// 支持展开/收起状态，带有动画效果
class MaterialExpandableCard extends StatefulWidget {
  final String title;
  final String? subtitle;
  final TextStyle? subtitleStyle;
  final IconData? leadingIcon;
  final Widget expandedContent;
  final bool initiallyExpanded;
  final EdgeInsetsGeometry? padding;
  final IconData? expandedIcon;
  final IconData? collapsedIcon;
  final double? iconSize;

  const MaterialExpandableCard({
    super.key,
    required this.title,
    this.subtitle,
    this.subtitleStyle,
    this.leadingIcon,
    required this.expandedContent,
    this.initiallyExpanded = false,
    this.padding,
    this.expandedIcon,
    this.collapsedIcon,
    this.iconSize,
  });

  @override
  State<MaterialExpandableCard> createState() => _MaterialExpandableCardState();
}

class _MaterialExpandableCardState extends State<MaterialExpandableCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _expandAnimation;
  bool _isExpanded = false;

  @override
  void initState() {
    super.initState();
    _isExpanded = widget.initiallyExpanded;
    _controller = AnimationController(
      duration: MaterialAnimationConfig.standard,
      vsync: this,
    );
    _expandAnimation = CurvedAnimation(
      parent: _controller,
      curve: MaterialAnimationConfig.enterCurve,
    );
    if (_isExpanded) {
      _controller.value = 1.0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggleExpanded() {
    setState(() {
      _isExpanded = !_isExpanded;
      if (_isExpanded) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);

    return MaterialCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: _toggleExpanded,
            splashColor: theme.primaryColor.withValues(alpha: 0.12),
            highlightColor: theme.primaryColor.withValues(alpha: 0.08),
            child: Row(
              children: [
                if (widget.leadingIcon != null) ...[
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      gradient: theme.gradient,
                      borderRadius: QRadii.smRadius,
                    ),
                    child: Icon(
                      widget.leadingIcon,
                      color: QColors.pureWhite,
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
                        widget.title,
                        style: QTextStyles.titleMedium.copyWith(
                          color: theme.textPrimary,
                        ),
                      ),
                      if (widget.subtitle != null)
                        Text(
                          widget.subtitle!,
                          style:
                              widget.subtitleStyle ??
                              QTextStyles.bodySmall.copyWith(
                                color: theme.textSecondary,
                              ),
                        ),
                    ],
                  ),
                ),
                _isExpanded
                    ? Icon(
                        widget.expandedIcon ?? Icons.expand_more,
                        color: theme.textHint,
                        size: widget.iconSize ?? 24,
                      )
                    : Icon(
                        widget.collapsedIcon ?? Icons.expand_more,
                        color: theme.textHint,
                        size: widget.iconSize ?? 24,
                      ),
              ],
            ),
          ),
          FadeTransition(
            opacity: _expandAnimation,
            child: SizeTransition(
              sizeFactor: _expandAnimation,
              alignment: Alignment.center,
              child: Padding(
                padding: widget.padding ?? const EdgeInsets.only(top: 12),
                child: widget.expandedContent,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
