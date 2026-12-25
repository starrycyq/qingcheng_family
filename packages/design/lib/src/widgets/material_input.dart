import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../config/animation_config.dart';
import '../core/core.dart';
import '../manager/q_theme_provider.dart';
import '../theme/theme.dart';

/// Material Design 输入框组件
///
/// 核心特性：
/// 1. 聚焦时阴影变化 - elevation 2dp
/// 2. 触觉反馈 - 输入时轻微震动（10ms）
/// 3. 清除按钮水波纹 - 使用InkWell
/// 4. 输入框文字：16px, fontWeight 400
class MaterialTextField extends StatefulWidget {
  final String? label;
  final String? hint;
  final String? hintText;
  final String? error;
  final String? helperText;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onEditingComplete;
  final ValueChanged<String>? onSubmitted;
  final TextInputType keyboardType;
  final bool obscureText;
  final int maxLines;
  final int minLines;
  final IconData? prefixIcon;
  final String? prefixText;
  final IconData? suffixIcon;
  final String? suffixText;
  final Widget? suffix;
  final bool autofocus;
  final bool enabled;
  final FocusNode? focusNode;
  final TextInputAction? textInputAction;
  final List<TextInputFormatter>? inputFormatters;
  final bool enableHapticFeedback;
  final double borderRadius;
  final Color? fillColor;
  final bool isDense;

  /// 无边框模式 - 嵌入卡片时使用，透明背景无边框，与父容器融为一体
  final bool noBorder;

  const MaterialTextField({
    super.key,
    this.label,
    this.hint,
    this.hintText,
    this.error,
    this.helperText,
    this.controller,
    this.onChanged,
    this.onEditingComplete,
    this.onSubmitted,
    this.keyboardType = TextInputType.text,
    this.obscureText = false,
    this.maxLines = 1,
    this.minLines = 1,
    this.prefixIcon,
    this.prefixText,
    this.suffixIcon,
    this.suffixText,
    this.suffix,
    this.autofocus = false,
    this.enabled = true,
    this.focusNode,
    this.textInputAction,
    this.inputFormatters,
    this.enableHapticFeedback = true,
    this.borderRadius = 12,
    this.fillColor,
    this.isDense = false,
    this.noBorder = false,
  });

  @override
  State<MaterialTextField> createState() => _MaterialTextFieldState();
}

class _MaterialTextFieldState extends State<MaterialTextField> {
  late FocusNode _focusNode;
  bool _isFocused = false;
  bool _hasContent = false;

  @override
  void initState() {
    super.initState();
    _focusNode = widget.focusNode ?? FocusNode();
    _focusNode.addListener(_onFocusChange);
    if (widget.controller != null) {
      _hasContent = widget.controller!.text.isNotEmpty;
      widget.controller!.addListener(_onContentChange);
    }
  }

  @override
  void didUpdateWidget(MaterialTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      oldWidget.focusNode?.removeListener(_onFocusChange);
      _focusNode = widget.focusNode ?? FocusNode();
      _focusNode.addListener(_onFocusChange);
    }
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.removeListener(_onContentChange);
      if (widget.controller != null) {
        widget.controller!.addListener(_onContentChange);
      }
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    if (widget.focusNode == null) {
      _focusNode.dispose();
    }
    widget.controller?.removeListener(_onContentChange);
    super.dispose();
  }

  void _onFocusChange() {
    setState(() {
      _isFocused = _focusNode.hasFocus;
    });
  }

  void _onContentChange() {
    if (widget.controller != null) {
      final hasContent = widget.controller!.text.isNotEmpty;
      if (hasContent != _hasContent) {
        setState(() {
          _hasContent = hasContent;
        });
      }
    }
  }

  void _handleInput(String value) {
    if (widget.enableHapticFeedback && value.isNotEmpty) {
      // 轻微震动反馈（10ms微震动）
      HapticFeedback.selectionClick();
    }
    widget.onChanged?.call(value);
  }

  List<BoxShadow> _getShadows() {
    if (!_isFocused || !widget.enabled) return [];
    return [
      BoxShadow(
        color:
            (widget.error != null
                    ? QColors.error
                    : QThemeProvider.of(context).primaryColor)
                .withValues(alpha: 0.15),
        offset: const Offset(0, 2),
        blurRadius: 8,
      ),
    ];
  }

  Color _getBorderColor() {
    if (!widget.enabled) return QColors.mediumGray.withValues(alpha: 0.3);
    if (widget.error != null) return QColors.error;
    if (_isFocused) return QThemeProvider.of(context).primaryColor;
    return QColors.mediumGray.withValues(alpha: 0.3);
  }

  double _getBorderWidth() {
    if (!widget.enabled) return 1;
    if (widget.error != null || _isFocused) return 2;
    return 1;
  }

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final hasError = widget.error != null;
    final borderRadius = BorderRadius.circular(widget.borderRadius);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // 标签
        if (widget.label != null) ...[
          AnimatedDefaultTextStyle(
            duration: MaterialAnimationConfig.quick,
            style: QTextStyles.labelMedium.copyWith(
              color: hasError
                  ? theme.errorColor
                  : _isFocused
                  ? theme.primaryColor
                  : theme.textSecondary,
            ),
            child: Text(widget.label!),
          ),
          const SizedBox(height: 8),
        ],

        // 输入框容器
        AnimatedContainer(
          duration: MaterialAnimationConfig.standard,
          curve: MaterialAnimationConfig.standardCurve,
          decoration: widget.noBorder
              ? BoxDecoration(
                  color: Colors.transparent,
                  borderRadius: borderRadius,
                )
              : BoxDecoration(
                  color: widget.fillColor ?? theme.surfaceColor,
                  borderRadius: borderRadius,
                  border: Border.all(
                    color: _getBorderColor(),
                    width: _getBorderWidth(),
                  ),
                  boxShadow: _getShadows(),
                ),
          child: Row(
            children: [
              // 前缀图标
              if (widget.prefixIcon != null)
                Padding(
                  padding: const EdgeInsets.only(left: 16),
                  child: Icon(
                    widget.prefixIcon,
                    color: _isFocused ? theme.primaryColor : theme.textHint,
                    size: 20,
                  ),
                ),

              // 前缀文本（如货币符号¥）
              if (widget.prefixText != null)
                Padding(
                  padding: const EdgeInsets.only(left: 16),
                  child: Text(
                    widget.prefixText!,
                    style: QTextStyles.bodyLarge.copyWith(
                      color: _isFocused ? theme.primaryColor : theme.textHint,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),

              // 输入框
              Expanded(
                child: TextField(
                  controller: widget.controller,
                  focusNode: _focusNode,
                  onChanged: _handleInput,
                  onEditingComplete: widget.onEditingComplete,
                  onSubmitted: widget.onSubmitted,
                  keyboardType: widget.keyboardType,
                  obscureText: widget.obscureText,
                  maxLines: widget.maxLines,
                  minLines: widget.minLines,
                  autofocus: widget.autofocus,
                  enabled: widget.enabled,
                  textInputAction: widget.textInputAction,
                  inputFormatters: widget.inputFormatters,
                  style: QTextStyles.bodyLarge.copyWith(
                    color: widget.enabled ? theme.textPrimary : theme.textHint,
                  ),
                  cursorColor: theme.primaryColor,
                  cursorWidth: 2,
                  decoration: InputDecoration(
                    hintText: widget.hintText ?? widget.hint,
                    hintStyle: QTextStyles.bodyLarge.copyWith(
                      color: theme.textHint,
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal:
                          (widget.prefixIcon != null ||
                              widget.prefixText != null)
                          ? 12
                          : 16,
                      vertical: widget.isDense ? 10 : 14,
                    ),
                  ),
                ),
              ),

              // 后缀文本（如单位"元"）
              if (widget.suffixText != null)
                Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: Text(
                    widget.suffixText!,
                    style: QTextStyles.bodyMedium.copyWith(
                      color: theme.textHint,
                    ),
                  ),
                ),

              // 自定义后缀
              if (widget.suffix != null)
                widget.suffix!
              // 后缀图标
              else if (widget.suffixIcon != null && widget.suffixText == null)
                Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: Icon(
                    widget.suffixIcon,
                    color: theme.textHint,
                    size: 20,
                  ),
                ),
            ],
          ),
        ),

        // 错误信息或辅助文字
        if (widget.error != null || widget.helperText != null) ...[
          const SizedBox(height: 6),
          AnimatedDefaultTextStyle(
            duration: MaterialAnimationConfig.quick,
            style: QTextStyles.bodySmall.copyWith(
              color: hasError ? theme.errorColor : theme.textSecondary,
            ),
            child: Text(hasError ? widget.error! : widget.helperText!),
          ),
        ],
      ],
    );
  }
}

/// Material Design 搜索框
///
/// 带有清除按钮和水波纹反馈的搜索输入框
class MaterialSearchField extends StatefulWidget {
  final TextEditingController? controller;
  final String? hint;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onClear;
  final VoidCallback? onTap;
  final bool readOnly;
  final bool enableHapticFeedback;

  const MaterialSearchField({
    super.key,
    this.controller,
    this.hint,
    this.onChanged,
    this.onClear,
    this.onTap,
    this.readOnly = false,
    this.enableHapticFeedback = true,
  });

  @override
  State<MaterialSearchField> createState() => _MaterialSearchFieldState();
}

class _MaterialSearchFieldState extends State<MaterialSearchField> {
  bool _hasContent = false;

  @override
  void initState() {
    super.initState();
    if (widget.controller != null) {
      _hasContent = widget.controller!.text.isNotEmpty;
      widget.controller!.addListener(_onContentChange);
    }
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_onContentChange);
    super.dispose();
  }

  void _onContentChange() {
    if (widget.controller != null) {
      final hasContent = widget.controller!.text.isNotEmpty;
      if (hasContent != _hasContent) {
        setState(() {
          _hasContent = hasContent;
        });
      }
    }
  }

  void _handleClear() {
    if (widget.enableHapticFeedback) {
      HapticFeedback.lightImpact();
    }
    widget.controller?.clear();
    widget.onClear?.call();
  }

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final borderRadius = BorderRadius.circular(24);

    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: theme.surfaceColor,
        borderRadius: borderRadius,
        boxShadow: QShadows.sm,
      ),
      child: Row(
        children: [
          // 搜索图标
          Padding(
            padding: const EdgeInsets.only(left: 16),
            child: Icon(Icons.search, color: theme.textHint, size: 22),
          ),

          // 输入框
          Expanded(
            child: TextField(
              controller: widget.controller,
              onChanged: widget.onChanged,
              readOnly: widget.readOnly,
              onTap: widget.onTap,
              style: QTextStyles.bodyLarge.copyWith(color: theme.textPrimary),
              decoration: InputDecoration(
                hintText: widget.hint ?? '搜索...',
                hintStyle: QTextStyles.bodyLarge.copyWith(
                  color: theme.textHint,
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(horizontal: 12),
              ),
            ),
          ),

          // 清除按钮
          if (_hasContent)
            Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(20),
              child: InkWell(
                onTap: _handleClear,
                borderRadius: BorderRadius.circular(20),
                splashColor: theme.primaryColor.withValues(alpha: 0.12),
                highlightColor: theme.primaryColor.withValues(alpha: 0.08),
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Icon(Icons.close, color: theme.textHint, size: 20),
                ),
              ),
            )
          else
            const SizedBox(width: 16),
        ],
      ),
    );
  }
}

/// Material Design 数字输入框
///
/// 带有增减按钮的数字输入组件
class MaterialNumberField extends StatefulWidget {
  final String? label;
  final double? value;
  final ValueChanged<double>? onChanged;
  final double min;
  final double max;
  final double step;
  final String? suffix;
  final String? prefix;
  final bool enableHapticFeedback;
  final int decimalPlaces;

  const MaterialNumberField({
    super.key,
    this.label,
    this.value,
    this.onChanged,
    this.min = 0,
    this.max = 9999,
    this.step = 1,
    this.suffix,
    this.prefix,
    this.enableHapticFeedback = true,
    this.decimalPlaces = 0,
  });

  @override
  State<MaterialNumberField> createState() => _MaterialNumberFieldState();
}

class _MaterialNumberFieldState extends State<MaterialNumberField> {
  late double _currentValue;

  @override
  void initState() {
    super.initState();
    _currentValue = widget.value ?? widget.min;
  }

  void _increment() {
    if (_currentValue < widget.max) {
      final newValue = (_currentValue + widget.step).clamp(
        widget.min,
        widget.max,
      );
      if (widget.enableHapticFeedback) {
        HapticFeedback.selectionClick();
      }
      setState(() => _currentValue = newValue);
      widget.onChanged?.call(newValue);
    }
  }

  void _decrement() {
    if (_currentValue > widget.min) {
      final newValue = (_currentValue - widget.step).clamp(
        widget.min,
        widget.max,
      );
      if (widget.enableHapticFeedback) {
        HapticFeedback.selectionClick();
      }
      setState(() => _currentValue = newValue);
      widget.onChanged?.call(newValue);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final borderRadius = BorderRadius.circular(12);
    final canIncrement = _currentValue < widget.max;
    final canDecrement = _currentValue > widget.min;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label != null) ...[
          Text(
            widget.label!,
            style: QTextStyles.labelMedium.copyWith(color: theme.textSecondary),
          ),
          const SizedBox(height: 8),
        ],

        Container(
          height: 56,
          decoration: BoxDecoration(
            color: theme.surfaceColor,
            borderRadius: borderRadius,
            border: Border.all(color: theme.primaryColor.withValues(alpha: 0.3)),
          ),
          child: Row(
            children: [
              // 减少按钮
              _buildButton(
                icon: Icons.remove,
                enabled: canDecrement,
                onTap: _decrement,
                theme: theme,
              ),

              // 数值显示
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      widget.prefix != null
                          ? '${widget.prefix}${_currentValue.toStringAsFixed(widget.decimalPlaces)}'
                          : _currentValue.toStringAsFixed(widget.decimalPlaces),
                      style: QTextStyles.numericMedium.copyWith(
                        color: theme.textPrimary,
                      ),
                    ),
                    if (widget.suffix != null)
                      Text(
                        widget.suffix!,
                        style: QTextStyles.labelSmall.copyWith(
                          color: theme.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),

              // 增加按钮
              _buildButton(
                icon: Icons.add,
                enabled: canIncrement,
                onTap: _increment,
                theme: theme,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildButton({
    required IconData icon,
    required bool enabled,
    required VoidCallback onTap,
    required QThemeData theme,
  }) {
    final borderRadius = BorderRadius.circular(12);

    return Container(
      width: 56,
      height: 56,
      margin: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: enabled
            ? theme.primaryColor.withValues(alpha: 0.1)
            : theme.textHint.withValues(alpha: 0.05),
        borderRadius: borderRadius,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: borderRadius,
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: borderRadius,
          splashColor: theme.primaryColor.withValues(alpha: 0.2),
          highlightColor: theme.primaryColor.withValues(alpha: 0.1),
          child: Center(
            child: Icon(
              icon,
              color: enabled ? theme.primaryColor : theme.textHint,
              size: 24,
            ),
          ),
        ),
      ),
    );
  }
}

/// Material Design 选择器输入框
///
/// 点击后展开选项列表
class MaterialSelectField<T> extends StatefulWidget {
  final String? label;
  final T? value;
  final List<SelectOption<T>> options;
  final ValueChanged<T?>? onChanged;
  final String? hint;
  final IconData? prefixIcon;
  final bool enabled;
  final bool enableHapticFeedback;

  const MaterialSelectField({
    super.key,
    this.label,
    this.value,
    required this.options,
    this.onChanged,
    this.hint,
    this.prefixIcon,
    this.enabled = true,
    this.enableHapticFeedback = true,
  });

  @override
  State<MaterialSelectField<T>> createState() => _MaterialSelectFieldState<T>();
}

class _MaterialSelectFieldState<T> extends State<MaterialSelectField<T>> {
  bool _isFocused = false;

  void _handleTap() {
    if (!widget.enabled) return;

    if (widget.enableHapticFeedback) {
      HapticFeedback.lightImpact();
    }

    showModalBottomSheet<T>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final theme = QThemeProvider.of(context);
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.5,
          ),
          decoration: BoxDecoration(
            color: theme.backgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 拖动指示器
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(top: 12),
                  decoration: BoxDecoration(
                    color: theme.textHint.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              // 标题
              if (widget.label != null)
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    widget.label!,
                    style: QTextStyles.titleMedium.copyWith(
                      color: theme.textPrimary,
                    ),
                  ),
                ),
              // 选项列表
              Flexible(
                child: ListView.builder(
                  itemCount: widget.options.length,
                  itemBuilder: (context, index) {
                    final option = widget.options[index];
                    final isSelected = option.value == widget.value;

                    return Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () {
                          if (widget.enableHapticFeedback) {
                            HapticFeedback.selectionClick();
                          }
                          Navigator.pop(context, option.value);
                        },
                        splashColor: theme.primaryColor.withValues(alpha: 0.12),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 14,
                          ),
                          child: Row(
                            children: [
                              if (option.icon != null) ...[
                                Icon(
                                  option.icon,
                                  size: 20,
                                  color: isSelected
                                      ? theme.primaryColor
                                      : theme.textSecondary,
                                ),
                                const SizedBox(width: 12),
                              ],
                              Expanded(
                                child: Text(
                                  option.label,
                                  style: QTextStyles.bodyMedium.copyWith(
                                    color: isSelected
                                        ? theme.primaryColor
                                        : theme.textPrimary,
                                    fontWeight: isSelected
                                        ? FontWeight.w600
                                        : FontWeight.w400,
                                  ),
                                ),
                              ),
                              if (isSelected)
                                Icon(
                                  Icons.check,
                                  size: 20,
                                  color: theme.primaryColor,
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    ).then((selected) {
      if (selected != null) {
        widget.onChanged?.call(selected);
      }
    });
  }

  String? _getDisplayText() {
    if (widget.value == null) return widget.hint;
    final option = widget.options.firstWhere(
      (o) => o.value == widget.value,
      orElse: () => SelectOption<T>(label: widget.hint ?? '', value: null),
    );
    return option.label;
  }

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final borderRadius = BorderRadius.circular(12);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label != null) ...[
          Text(
            widget.label!,
            style: QTextStyles.labelMedium.copyWith(color: theme.textSecondary),
          ),
          const SizedBox(height: 8),
        ],

        AnimatedContainer(
          duration: MaterialAnimationConfig.quick,
          decoration: BoxDecoration(
            color: theme.surfaceColor,
            borderRadius: borderRadius,
            border: Border.all(
              color: _isFocused
                  ? theme.primaryColor
                  : QColors.mediumGray.withValues(alpha: 0.3),
              width: _isFocused ? 2 : 1,
            ),
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: borderRadius,
            child: InkWell(
              onTap: _handleTap,
              borderRadius: borderRadius,
              splashColor: theme.primaryColor.withValues(alpha: 0.12),
              highlightColor: theme.primaryColor.withValues(alpha: 0.08),
              onHighlightChanged: (highlighted) {
                setState(() => _isFocused = highlighted);
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                child: Row(
                  children: [
                    if (widget.prefixIcon != null) ...[
                      Icon(widget.prefixIcon, size: 20, color: theme.textHint),
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      child: Text(
                        _getDisplayText() ?? '',
                        style: QTextStyles.bodyMedium.copyWith(
                          color: widget.value != null
                              ? theme.textPrimary
                              : theme.textHint,
                        ),
                      ),
                    ),
                    Icon(Icons.expand_more, size: 20, color: theme.textHint),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// 选择选项
class SelectOption<T> {
  final String label;
  final T? value;
  final IconData? icon;

  const SelectOption({required this.label, this.value, this.icon});
}

/// Material Design 多行文本输入框
///
/// 带有字数统计的文本区域
class MaterialTextArea extends StatefulWidget {
  final String? label;
  final String? hint;
  final String? error;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final int maxLines;
  final int minLines;
  final int maxLength;
  final bool showCounter;
  final bool enabled;
  final bool enableHapticFeedback;

  const MaterialTextArea({
    super.key,
    this.label,
    this.hint,
    this.error,
    this.controller,
    this.onChanged,
    this.maxLines = 5,
    this.minLines = 3,
    this.maxLength = 500,
    this.showCounter = true,
    this.enabled = true,
    this.enableHapticFeedback = true,
  });

  @override
  State<MaterialTextArea> createState() => _MaterialTextAreaState();
}

class _MaterialTextAreaState extends State<MaterialTextArea> {
  bool _isFocused = false;
  int _currentLength = 0;

  @override
  void initState() {
    super.initState();
    if (widget.controller != null) {
      _currentLength = widget.controller!.text.length;
      widget.controller!.addListener(_onContentChange);
    }
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_onContentChange);
    super.dispose();
  }

  void _onContentChange() {
    if (widget.controller != null) {
      setState(() {
        _currentLength = widget.controller!.text.length;
      });
    }
  }

  void _handleInput(String value) {
    if (widget.enableHapticFeedback && value.isNotEmpty) {
      HapticFeedback.selectionClick();
    }
    widget.onChanged?.call(value);
  }

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final hasError =
        widget.error != null ||
        (widget.showCounter && _currentLength > widget.maxLength);
    final borderRadius = BorderRadius.circular(12);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label != null) ...[
          Text(
            widget.label!,
            style: QTextStyles.labelMedium.copyWith(color: theme.textSecondary),
          ),
          const SizedBox(height: 8),
        ],

        AnimatedContainer(
          duration: MaterialAnimationConfig.standard,
          curve: MaterialAnimationConfig.standardCurve,
          decoration: BoxDecoration(
            color: theme.surfaceColor,
            borderRadius: borderRadius,
            border: Border.all(
              color: hasError
                  ? theme.errorColor
                  : _isFocused
                  ? theme.primaryColor
                  : QColors.mediumGray.withValues(alpha: 0.3),
              width: _isFocused || hasError ? 2 : 1,
            ),
            boxShadow: _isFocused
                ? [
                    BoxShadow(
                      color: theme.primaryColor.withValues(alpha: 0.1),
                      offset: const Offset(0, 2),
                      blurRadius: 8,
                    ),
                  ]
                : [],
          ),
          child: Focus(
            onFocusChange: (focused) => setState(() => _isFocused = focused),
            child: TextField(
              controller: widget.controller,
              onChanged: _handleInput,
              maxLines: widget.maxLines,
              minLines: widget.minLines,
              maxLength: widget.showCounter ? widget.maxLength : null,
              enabled: widget.enabled,
              style: QTextStyles.bodyMedium.copyWith(color: theme.textPrimary),
              cursorColor: theme.primaryColor,
              decoration: InputDecoration(
                hintText: widget.hint,
                hintStyle: QTextStyles.bodyMedium.copyWith(
                  color: theme.textHint,
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.all(16),
                counterStyle: widget.showCounter
                    ? QTextStyles.labelSmall.copyWith(
                        color: _currentLength > widget.maxLength
                            ? theme.errorColor
                            : theme.textHint,
                      )
                    : null,
              ),
            ),
          ),
        ),

        if (widget.error != null) ...[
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
