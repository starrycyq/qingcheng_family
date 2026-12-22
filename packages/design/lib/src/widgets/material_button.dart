import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../config/animation_config.dart';
import '../core/core.dart';
import '../manager/q_theme_provider.dart';
import '../theme/theme.dart';

/// Material Design 按钮组件
///
/// 核心特性：
/// 1. 水波纹反馈 - 使用InkWell/InkResponse实现真正水波纹
/// 2. 阴影状态变化 - 点击时阴影变浅（按压感）
/// 3. 渐变色背景 - 主按钮使用渐变色
/// 4. 触觉反馈 - 点击时轻微震动
class MaterialButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final IconData? trailingIcon;
  final bool isLoading;
  final ButtonType type;
  final ButtonSize size;
  final double? width;
  final double? height;
  final Gradient? gradient;
  final Color? color;
  final bool enableHapticFeedback;

  const MaterialButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.trailingIcon,
    this.isLoading = false,
    this.type = ButtonType.primary,
    this.size = ButtonSize.medium,
    this.width,
    this.height,
    this.gradient,
    this.color,
    this.enableHapticFeedback = true,
  });

  @override
  State<MaterialButton> createState() => _MaterialButtonState();
}

class _MaterialButtonState extends State<MaterialButton> {
  bool _isPressed = false;

  void _handleTap() {
    if (widget.enableHapticFeedback && widget.onPressed != null) {
      HapticFeedback.lightImpact();
    }
    widget.onPressed?.call();
  }

  double _getHeight() {
    if (widget.height != null) return widget.height!;
    switch (widget.size) {
      case ButtonSize.small:
        return 40;
      case ButtonSize.medium:
        return 48;
      case ButtonSize.large:
        return 56;
    }
  }

  double _getFontSize() {
    switch (widget.size) {
      case ButtonSize.small:
        return 14;
      case ButtonSize.medium:
        return 16;
      case ButtonSize.large:
        return 18;
    }
  }

  double _getIconSize() {
    switch (widget.size) {
      case ButtonSize.small:
        return 18;
      case ButtonSize.medium:
        return 20;
      case ButtonSize.large:
        return 24;
    }
  }

  EdgeInsets _getPadding() {
    switch (widget.size) {
      case ButtonSize.small:
        return const EdgeInsets.symmetric(horizontal: 16, vertical: 8);
      case ButtonSize.medium:
        return const EdgeInsets.symmetric(horizontal: 24, vertical: 12);
      case ButtonSize.large:
        return const EdgeInsets.symmetric(horizontal: 32, vertical: 16);
    }
  }

  List<BoxShadow> _getShadows() {
    if (widget.type == ButtonType.text) return MaterialElevation.level0;
    if (_isPressed) return MaterialElevation.level2;
    return MaterialElevation.level4;
  }

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final height = _getHeight();
    final fontSize = _getFontSize();
    final iconSize = _getIconSize();
    final padding = _getPadding();

    // 根据按钮类型确定颜色
    Color backgroundColor = Colors.transparent;
    Color textColor;
    Color rippleColor;
    Gradient? bgGradient;
    Border? border;

    switch (widget.type) {
      case ButtonType.primary:
        bgGradient = widget.gradient ?? theme.gradient;
        textColor = QColors.pureWhite;
        rippleColor = QColors.pureWhite.withOpacity(0.3);
        break;
      case ButtonType.secondary:
        backgroundColor = widget.color ?? theme.primaryColor.withOpacity(0.1);
        textColor = widget.color ?? theme.primaryColor;
        rippleColor = theme.primaryColor.withOpacity(0.2);
        border = Border.all(color: theme.primaryColor.withOpacity(0.3));
        break;
      case ButtonType.outlined:
        textColor = theme.primaryColor;
        rippleColor = theme.primaryColor.withOpacity(0.12);
        border = Border.all(color: theme.primaryColor, width: 1.5);
        break;
      case ButtonType.text:
        textColor = theme.primaryColor;
        rippleColor = theme.primaryColor.withOpacity(0.12);
        break;
      case ButtonType.destructive:
        backgroundColor = theme.errorColor;
        textColor = QColors.pureWhite;
        rippleColor = QColors.pureWhite.withOpacity(0.3);
        break;
    }

    return GestureDetector(
      onTapDown: widget.onPressed != null && !widget.isLoading
          ? (_) => setState(() => _isPressed = true)
          : null,
      onTapUp: widget.onPressed != null && !widget.isLoading
          ? (_) => setState(() => _isPressed = false)
          : null,
      onTapCancel: widget.onPressed != null && !widget.isLoading
          ? () => setState(() => _isPressed = false)
          : null,
      child: AnimatedScale(
        scale: _isPressed ? 0.98 : 1.0,
        duration: MaterialAnimationConfig.shadowDuration,
        curve: MaterialAnimationConfig.shadowCurve,
        child: AnimatedContainer(
          duration: MaterialAnimationConfig.shadowDuration,
          curve: MaterialAnimationConfig.shadowCurve,
          width: widget.width,
          height: height,
          decoration: BoxDecoration(
            gradient: bgGradient,
            color: bgGradient == null ? backgroundColor : null,
            borderRadius: BorderRadius.circular(
              widget.size == ButtonSize.large ? 16 : 12,
            ),
            boxShadow: _getShadows(),
            border: border,
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(
              widget.size == ButtonSize.large ? 16 : 12,
            ),
            child: InkWell(
              onTap: widget.isLoading ? null : _handleTap,
              borderRadius: BorderRadius.circular(
                widget.size == ButtonSize.large ? 16 : 12,
              ),
              splashColor: rippleColor,
              highlightColor: rippleColor.withValues(alpha: 0.5),
              child: Container(
                padding: padding,
                alignment: Alignment.center,
                child: _buildContent(theme, fontSize, iconSize, textColor),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(
    QThemeData theme,
    double fontSize,
    double iconSize,
    Color textColor,
  ) {
    if (widget.isLoading) {
      return SizedBox(
        width: iconSize,
        height: iconSize,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation(textColor),
        ),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.icon != null) ...[
          Icon(widget.icon, size: iconSize, color: textColor),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Text(
            widget.label,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (widget.trailingIcon != null) ...[
          const SizedBox(width: 8),
          Icon(widget.trailingIcon, size: iconSize, color: textColor),
        ],
      ],
    );
  }
}

/// 按钮类型枚举
enum ButtonType {
  primary, // 主按钮：渐变背景，白色文字
  secondary, // 次按钮：浅色背景，主题色文字
  outlined, // 边框按钮：无背景，主题色边框
  text, // 文字按钮：无背景，无边框
  destructive, // 危险按钮：红色背景
}

/// 按钮尺寸枚举
enum ButtonSize {
  small, // 40px高度
  medium, // 48px高度
  large, // 56px高度
}

/// Material Design 图标按钮
///
/// 带有水波纹效果的图标按钮
class MaterialIconButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final Color? color;
  final Color? backgroundColor;
  final double size;
  final double iconSize;
  final bool showBadge;
  final int badgeCount;
  final bool enableHapticFeedback;
  final ButtonShape shape;

  const MaterialIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.color,
    this.backgroundColor,
    this.size = 48,
    this.iconSize = 24,
    this.showBadge = false,
    this.badgeCount = 0,
    this.enableHapticFeedback = true,
    this.shape = ButtonShape.circle,
  });

  @override
  State<MaterialIconButton> createState() => _MaterialIconButtonState();
}

class _MaterialIconButtonState extends State<MaterialIconButton> {
  bool _isPressed = false;

  void _handleTap() {
    if (widget.enableHapticFeedback && widget.onPressed != null) {
      HapticFeedback.lightImpact();
    }
    widget.onPressed?.call();
  }

  BorderRadius _getBorderRadius() {
    switch (widget.shape) {
      case ButtonShape.circle:
        return BorderRadius.circular(widget.size / 2);
      case ButtonShape.roundedSquare:
        return BorderRadius.circular(12);
      case ButtonShape.square:
        return BorderRadius.zero;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final color = widget.color ?? theme.primaryColor;
    final bgColor = widget.backgroundColor ?? color.withOpacity(0.1);
    final rippleColor = color.withOpacity(0.2);

    return GestureDetector(
      onTapDown: widget.onPressed != null
          ? (_) => setState(() => _isPressed = true)
          : null,
      onTapUp: widget.onPressed != null
          ? (_) => setState(() => _isPressed = false)
          : null,
      onTapCancel: widget.onPressed != null
          ? () => setState(() => _isPressed = false)
          : null,
      child: AnimatedScale(
        scale: _isPressed ? 0.95 : 1.0,
        duration: MaterialAnimationConfig.quick,
        curve: MaterialAnimationConfig.standardCurve,
        child: Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: _getBorderRadius(),
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: _getBorderRadius(),
            child: InkWell(
              onTap: _handleTap,
              borderRadius: _getBorderRadius(),
              splashColor: rippleColor,
              highlightColor: rippleColor.withOpacity(0.5),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Center(
                    child: Icon(
                      widget.icon,
                      size: widget.iconSize,
                      color: color,
                    ),
                  ),
                  if (widget.showBadge && widget.badgeCount > 0)
                    Positioned(
                      right: -4,
                      top: -4,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: theme.errorColor,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: QColors.pureWhite,
                            width: 1.5,
                          ),
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 16,
                          minHeight: 16,
                        ),
                        child: Text(
                          widget.badgeCount > 99
                              ? '99+'
                              : '${widget.badgeCount}',
                          style: const TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            color: QColors.pureWhite,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 按钮形状枚举
enum ButtonShape { circle, roundedSquare, square }

/// Material Design 文字按钮
///
/// 无背景无边框，仅有水波纹反馈
class MaterialTextButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color? color;
  final bool isDestructive;
  final bool enableHapticFeedback;
  final ButtonSize size;

  const MaterialTextButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.color,
    this.isDestructive = false,
    this.enableHapticFeedback = true,
    this.size = ButtonSize.medium,
  });

  @override
  State<MaterialTextButton> createState() => _MaterialTextButtonState();
}

class _MaterialTextButtonState extends State<MaterialTextButton> {
  bool _isPressed = false;

  void _handleTap() {
    if (widget.enableHapticFeedback && widget.onPressed != null) {
      HapticFeedback.lightImpact();
    }
    widget.onPressed?.call();
  }

  double _getFontSize() {
    switch (widget.size) {
      case ButtonSize.small:
        return 14;
      case ButtonSize.medium:
        return 16;
      case ButtonSize.large:
        return 18;
    }
  }

  double _getIconSize() {
    switch (widget.size) {
      case ButtonSize.small:
        return 16;
      case ButtonSize.medium:
        return 18;
      case ButtonSize.large:
        return 20;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final color = widget.isDestructive
        ? theme.errorColor
        : (widget.color ?? theme.primaryColor);
    final rippleColor = color.withOpacity(0.12);

    return GestureDetector(
      onTapDown: widget.onPressed != null
          ? (_) => setState(() => _isPressed = true)
          : null,
      onTapUp: widget.onPressed != null
          ? (_) => setState(() => _isPressed = false)
          : null,
      onTapCancel: widget.onPressed != null
          ? () => setState(() => _isPressed = false)
          : null,
      child: AnimatedContainer(
        duration: MaterialAnimationConfig.quick,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: _isPressed ? rippleColor : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          child: InkWell(
            onTap: _handleTap,
            borderRadius: BorderRadius.circular(8),
            splashColor: rippleColor,
            highlightColor: rippleColor.withOpacity(0.5),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.icon != null) ...[
                  Icon(widget.icon, size: _getIconSize(), color: color),
                  const SizedBox(width: 6),
                ],
                Text(
                  widget.label,
                  style: TextStyle(
                    fontSize: _getFontSize(),
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Material Design 浮动操作按钮 (FAB)
///
/// 带有阴影和水波纹的圆形按钮
class MaterialFAB extends StatefulWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final String? label;
  final Color? backgroundColor;
  final Color? iconColor;
  final FABSize size;
  final bool enableHapticFeedback;
  final Gradient? gradient;

  const MaterialFAB({
    super.key,
    required this.icon,
    this.onPressed,
    this.label,
    this.backgroundColor,
    this.iconColor,
    this.size = FABSize.standard,
    this.enableHapticFeedback = true,
    this.gradient,
  });

  @override
  State<MaterialFAB> createState() => _MaterialFABState();
}

class _MaterialFABState extends State<MaterialFAB> {
  bool _isPressed = false;

  void _handleTap() {
    if (widget.enableHapticFeedback && widget.onPressed != null) {
      HapticFeedback.mediumImpact();
    }
    widget.onPressed?.call();
  }

  double _getSize() {
    switch (widget.size) {
      case FABSize.small:
        return 40;
      case FABSize.standard:
        return 56;
      case FABSize.large:
        return 72;
    }
  }

  double _getIconSize() {
    switch (widget.size) {
      case FABSize.small:
        return 20;
      case FABSize.standard:
        return 24;
      case FABSize.large:
        return 28;
    }
  }

  List<BoxShadow> _getShadows() {
    if (_isPressed) return MaterialElevation.level8;
    return MaterialElevation.level12;
  }

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final size = _getSize();
    final iconSize = _getIconSize();
    final bgColor = widget.backgroundColor ?? theme.primaryColor;
    final iconColor = widget.iconColor ?? QColors.pureWhite;
    final rippleColor = iconColor.withOpacity(0.3);

    Widget fabContent = GestureDetector(
      onTapDown: widget.onPressed != null
          ? (_) => setState(() => _isPressed = true)
          : null,
      onTapUp: widget.onPressed != null
          ? (_) => setState(() => _isPressed = false)
          : null,
      onTapCancel: widget.onPressed != null
          ? () => setState(() => _isPressed = false)
          : null,
      child: AnimatedScale(
        scale: _isPressed ? 0.95 : 1.0,
        duration: MaterialAnimationConfig.shadowDuration,
        curve: MaterialAnimationConfig.shadowCurve,
        child: AnimatedContainer(
          duration: MaterialAnimationConfig.shadowDuration,
          curve: MaterialAnimationConfig.shadowCurve,
          width: widget.label != null ? null : size,
          height: size,
          decoration: BoxDecoration(
            gradient: widget.gradient ?? theme.gradient,
            color: widget.gradient == null ? bgColor : null,
            borderRadius: BorderRadius.circular(size / 2),
            boxShadow: _getShadows(),
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(size / 2),
            child: InkWell(
              onTap: _handleTap,
              borderRadius: BorderRadius.circular(size / 2),
              splashColor: rippleColor,
              highlightColor: rippleColor.withValues(alpha: 0.5),
              child: widget.label != null
                  ? Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(widget.icon, size: iconSize, color: iconColor),
                          const SizedBox(width: 12),
                          Text(
                            widget.label!,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: iconColor,
                            ),
                          ),
                        ],
                      ),
                    )
                  : Center(
                      child: Icon(
                        widget.icon,
                        size: iconSize,
                        color: iconColor,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );

    if (widget.label != null) {
      return fabContent;
    }

    return SizedBox(width: size, height: size, child: fabContent);
  }
}

/// FAB 尺寸枚举
enum FABSize {
  small, // 40px
  standard, // 56px
  large, // 72px
}

/// Material Design 分段按钮
///
/// 用于选择一组选项中的单个值
class MaterialSegmentedButton extends StatefulWidget {
  final List<SegmentOption> options;
  final int selectedIndex;
  final ValueChanged<int>? onSelectionChanged;
  final bool enableHapticFeedback;

  const MaterialSegmentedButton({
    super.key,
    required this.options,
    required this.selectedIndex,
    this.onSelectionChanged,
    this.enableHapticFeedback = true,
  });

  @override
  State<MaterialSegmentedButton> createState() =>
      _MaterialSegmentedButtonState();
}

class _MaterialSegmentedButtonState extends State<MaterialSegmentedButton> {
  void _handleTap(int index) {
    if (widget.enableHapticFeedback && widget.onSelectionChanged != null) {
      HapticFeedback.selectionClick();
    }
    widget.onSelectionChanged?.call(index);
  }

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);

    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.textHint.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: widget.options.asMap().entries.map((entry) {
          final index = entry.key;
          final option = entry.value;
          final isSelected = index == widget.selectedIndex;

          return Expanded(
            child: AnimatedContainer(
              duration: MaterialAnimationConfig.quick,
              decoration: BoxDecoration(
                gradient: isSelected ? theme.gradient : null,
                color: isSelected ? null : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
              ),
              margin: const EdgeInsets.all(2),
              child: Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(10),
                child: InkWell(
                  onTap: () => _handleTap(index),
                  borderRadius: BorderRadius.circular(10),
                  splashColor: theme.primaryColor.withOpacity(0.2),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (option.icon != null) ...[
                          Icon(
                            option.icon,
                            size: 18,
                            color: isSelected
                                ? QColors.pureWhite
                                : theme.textSecondary,
                          ),
                          const SizedBox(width: 6),
                        ],
                        Text(
                          option.label,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.w400,
                            color: isSelected
                                ? QColors.pureWhite
                                : theme.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

/// 分段选项
class SegmentOption {
  final String label;
  final IconData? icon;

  const SegmentOption({required this.label, this.icon});
}
