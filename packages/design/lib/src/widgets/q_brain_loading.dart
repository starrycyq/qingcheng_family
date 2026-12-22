import 'package:flutter/material.dart';

import '../core/core.dart';
import '../manager/q_theme_provider.dart';

/// AI 统一加载动画
///
/// 全系应用通用的AI思考中动画。渐变圆圈 + 脉冲效果。
///
/// ```dart
/// QBrainLoading()           // 默认大小
/// QBrainLoading(size: 48)   // 自定义大小
/// ```
class QBrainLoading extends StatefulWidget {
  const QBrainLoading({super.key, this.size = 40});

  /// 动画尺寸
  final double size;

  @override
  State<QBrainLoading> createState() => _QBrainLoadingState();
}

class _QBrainLoadingState extends State<QBrainLoading>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final pulse = (1 + 0.15 * _controller.value).clamp(0.85, 1.15);
        final opacity = 0.6 + 0.4 * _controller.value;

        return Transform.scale(
          scale: pulse,
          child: Opacity(
            opacity: opacity,
            child: Container(
              width: widget.size,
              height: widget.size,
              decoration: BoxDecoration(
                gradient: theme.gradient,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: theme.primaryColor.withValues(alpha: 0.3),
                    blurRadius: widget.size * 0.4,
                    spreadRadius: widget.size * 0.1,
                  ),
                ],
              ),
              child: Icon(
                Icons.psychology,
                size: widget.size * 0.5,
                color: QColors.pureWhite,
              ),
            ),
          ),
        );
      },
    );
  }
}
