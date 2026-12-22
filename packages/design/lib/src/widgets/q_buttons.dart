import 'package:flutter/material.dart';
import '../core/core.dart';
import '../manager/q_theme_provider.dart';
import '../theme/theme.dart';

/// 清诚渐变按钮 - 品牌标志性组件
class QGradientButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final bool isOutlined;
  final double? width;
  final double? height;
  final Gradient? gradient;

  const QGradientButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.isLoading = false,
    this.isOutlined = false,
    this.width,
    this.height = 52,
    this.gradient,
  });

  @override
  State<QGradientButton> createState() => _QGradientButtonState();
}

class _QGradientButtonState extends State<QGradientButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final grad = widget.gradient ?? theme.gradient;

    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: widget.isLoading ? null : widget.onPressed,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: widget.width,
        height: widget.height,
        transform: Matrix4.identity()..setEntry(0, 0, _isPressed ? 0.97 : 1.0)..setEntry(1, 1, _isPressed ? 0.97 : 1.0),
        decoration: BoxDecoration(
          gradient: widget.isOutlined ? null : grad,
          borderRadius: theme.borderRadius,
          boxShadow: _isPressed ? [] : theme.shadows,
          border: widget.isOutlined
              ? Border.all(color: theme.primaryColor, width: 2)
              : null,
        ),
        alignment: Alignment.center,
        child: _buildContent(theme),
      ),
    );
  }

  Widget _buildContent(QThemeData theme) {
    if (widget.isLoading) {
      return SizedBox(
        width: 24,
        height: 24,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation(
            widget.isOutlined ? theme.primaryColor : QColors.pureWhite,
          ),
        ),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.icon != null) ...[
          Icon(
            widget.icon,
            size: 20,
            color: widget.isOutlined ? theme.primaryColor : QColors.pureWhite,
          ),
          const SizedBox(width: 8),
        ],
        Text(
          widget.label,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: widget.isOutlined ? theme.primaryColor : QColors.pureWhite,
          ),
        ),
      ],
    );
  }
}

/// 清诚图标按钮
class QIconButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final Color? color;
  final double size;
  final bool showBadge;
  final int badgeCount;

  const QIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.color,
    this.size = 48,
    this.showBadge = false,
    this.badgeCount = 0,
  });

  @override
  State<QIconButton> createState() => _QIconButtonState();
}

class _QIconButtonState extends State<QIconButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final color = widget.color ?? theme.primaryColor;

    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: widget.onPressed,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        width: widget.size,
        height: widget.size,
        decoration: BoxDecoration(
          color: _isPressed ? color.withValues(alpha: 0.1) : Colors.transparent,
          borderRadius: QRadii.smRadius,
        ),
        alignment: Alignment.center,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Icon(widget.icon, size: widget.size * 0.5, color: color),
            if (widget.showBadge && widget.badgeCount > 0)
              Positioned(
                right: -4,
                top: -4,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: QColors.error,
                    shape: BoxShape.circle,
                    border: Border.all(color: QColors.pureWhite, width: 1.5),
                  ),
                  constraints: const BoxConstraints(
                    minWidth: 16,
                    minHeight: 16,
                  ),
                  child: Text(
                    widget.badgeCount > 99 ? '99+' : '${widget.badgeCount}',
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
    );
  }
}

/// 清诚文字按钮
class QTextButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isDestructive;

  const QTextButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.isDestructive = false,
  });

  @override
  State<QTextButton> createState() => _QTextButtonState();
}

class _QTextButtonState extends State<QTextButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final color = widget.isDestructive ? theme.errorColor : theme.primaryColor;

    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: widget.onPressed,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: _isPressed
              ? color.withValues(alpha: 0.08)
              : Colors.transparent,
          borderRadius: QRadii.smRadius,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.icon != null) ...[
              Icon(widget.icon, size: 18, color: color),
              const SizedBox(width: 6),
            ],
            Text(
              widget.label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
