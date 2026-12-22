import 'package:flutter/material.dart';
import '../core/core.dart';
import '../manager/q_theme_provider.dart';
import '../theme/theme.dart';

/// 清诚输入框
///
/// 统一hover/按压反馈：底色轻微变色
class QTextField extends StatefulWidget {
  final String? label;
  final String? hint;
  final String? error;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onEditingComplete;
  final TextInputType keyboardType;
  final bool obscureText;
  final int maxLines;
  final IconData? prefixIcon;
  final Widget? suffix;
  final bool autofocus;

  const QTextField({
    super.key,
    this.label,
    this.hint,
    this.error,
    this.controller,
    this.onChanged,
    this.onEditingComplete,
    this.keyboardType = TextInputType.text,
    this.obscureText = false,
    this.maxLines = 1,
    this.prefixIcon,
    this.suffix,
    this.autofocus = false,
  });

  @override
  State<QTextField> createState() => _QTextFieldState();
}

class _QTextFieldState extends State<QTextField> {
  bool _isFocused = false;
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final hasError = widget.error != null;

    // hover/聚焦反馈：底色轻微变色
    Color backgroundColor = theme.surfaceColor;
    if (_isFocused) {
      backgroundColor = theme.surfaceColor.withValues(alpha: 0.98);
    } else if (_isHovered) {
      backgroundColor = theme.surfaceColor.withValues(alpha: 0.95);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label != null) ...[
          Text(
            widget.label!,
            style: QTextStyles.labelMedium.copyWith(
              color: hasError ? theme.errorColor : theme.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
        ],
        MouseRegion(
          onEnter: (_) => setState(() => _isHovered = true),
          onExit: (_) => setState(() => _isHovered = false),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: theme.borderRadius,
              border: Border.all(
                color: hasError
                    ? theme.errorColor
                    : _isFocused
                    ? QColors.warmYellow // 聚焦时使用暖黄色边框
                    : _isHovered
                    ? QColors.mediumGray.withValues(alpha: 0.5) // hover时边框加深
                    : QColors.mediumGray.withValues(alpha: 0.3),
                width: _isFocused || hasError ? 2 : 1,
              ),
            ),
            child: Focus(
              onFocusChange: (focused) => setState(() => _isFocused = focused),
              child: TextField(
                controller: widget.controller,
                onChanged: widget.onChanged,
                onEditingComplete: widget.onEditingComplete,
                keyboardType: widget.keyboardType,
                obscureText: widget.obscureText,
                maxLines: widget.maxLines,
                autofocus: widget.autofocus,
                style: QTextStyles.bodyLarge.copyWith(color: theme.textPrimary),
                cursorColor: QColors.warmYellow, // 光标使用暖黄色
                decoration: InputDecoration(
                  hintText: widget.hint,
                  hintStyle: QTextStyles.bodyLarge.copyWith(
                    color: theme.textHint,
                  ),
                  prefixIcon: widget.prefixIcon != null
                      ? Icon(widget.prefixIcon, color: theme.textHint, size: 20)
                      : null,
                  suffix: widget.suffix,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                ),
              ),
            ),
          ),
        ),
        if (hasError) ...[
          const SizedBox(height: 6),
          Text(
            widget.error!,
            style: QTextStyles.bodySmall.copyWith(color: theme.errorColor),
          ),
        ],
      ],
    );
  }
}

/// 清诚搜索框
class QSearchField extends StatelessWidget {
  final TextEditingController? controller;
  final String hint;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onClear;

  const QSearchField({
    super.key,
    this.controller,
    this.hint = '搜索...',
    this.onChanged,
    this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);

    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: theme.surfaceColor,
        borderRadius: theme.borderRadius,
        boxShadow: QShadows.sm,
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        style: QTextStyles.bodyLarge.copyWith(color: theme.textPrimary),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: QTextStyles.bodyLarge.copyWith(color: theme.textHint),
          prefixIcon: Icon(Icons.search, color: theme.textHint, size: 22),
          suffixIcon: controller?.text.isNotEmpty == true
              ? IconButton(
                  icon: Icon(Icons.close, color: theme.textHint, size: 20),
                  onPressed: () {
                    controller?.clear();
                    onClear?.call();
                  },
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        ),
      ),
    );
  }
}

/// 清诚数字输入
class QNumberField extends StatelessWidget {
  final String? label;
  final double? value;
  final ValueChanged<double>? onChanged;
  final double min;
  final double max;
  final double step;
  final String? suffix;

  const QNumberField({
    super.key,
    this.label,
    this.value,
    this.onChanged,
    this.min = 0,
    this.max = 9999,
    this.step = 1,
    this.suffix,
  });

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final current = value ?? min;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          Text(
            label!,
            style: QTextStyles.labelMedium.copyWith(color: theme.textSecondary),
          ),
          const SizedBox(height: 8),
        ],
        Container(
          height: 56,
          decoration: BoxDecoration(
            color: theme.surfaceColor,
            borderRadius: theme.borderRadius,
            border: Border.all(
              color: theme.primaryColor.withValues(alpha: 0.3),
            ),
          ),
          child: Row(
            children: [
              _buildButton(Icons.remove, current <= min, () {
                if (current > min) {
                  onChanged?.call((current - step).clamp(min, max));
                }
              }, theme),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      current.toStringAsFixed(step < 1 ? 1 : 0),
                      style: QTextStyles.numericMedium.copyWith(
                        color: theme.textPrimary,
                      ),
                    ),
                    if (suffix != null)
                      Text(
                        suffix!,
                        style: QTextStyles.labelSmall.copyWith(
                          color: theme.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
              _buildButton(Icons.add, current >= max, () {
                if (current < max) {
                  onChanged?.call((current + step).clamp(min, max));
                }
              }, theme),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildButton(
    IconData icon,
    bool disabled,
    VoidCallback onTap,
    QThemeData theme,
  ) {
    return Material(
      color: disabled
          ? theme.textHint.withValues(alpha: 0.1)
          : theme.primaryColor.withValues(alpha: 0.1),
      borderRadius: QRadii.smRadius,
      child: InkWell(
        onTap: disabled ? null : onTap,
        borderRadius: QRadii.smRadius,
        child: Container(
          width: 56,
          height: 56,
          alignment: Alignment.center,
          child: Icon(
            icon,
            color: disabled ? theme.textHint : theme.primaryColor,
            size: 24,
          ),
        ),
      ),
    );
  }
}
