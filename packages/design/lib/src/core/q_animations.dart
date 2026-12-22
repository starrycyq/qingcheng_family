import 'package:flutter/material.dart';

/// 清诚动画系统
class QAnimations {
  QAnimations._();

  // ==================== 动画时长 ====================

  /// 快速动画
  static const Duration fast = Duration(milliseconds: 150);

  /// 标准动画
  static const Duration normal = Duration(milliseconds: 250);

  /// 慢速动画
  static const Duration slow = Duration(milliseconds: 350);

  /// 弹性动画
  static const Duration bouncyDuration = Duration(milliseconds: 400);

  // ==================== 动画曲线 ====================

  /// 标准曲线
  static const Curve standard = Curves.easeInOutCubic;

  /// 进入曲线
  static const Curve enter = Curves.easeOutCubic;

  /// 退出曲线
  static const Curve exit = Curves.easeInCubic;

  /// 弹性曲线
  static const Curve bouncyCurve = Curves.elasticOut;

  /// 减速曲线
  static const Curve decelerate = Curves.decelerate;

  // ==================== 预设动画 ====================

  /// 淡入动画
  static Widget fadeIn({
    required Widget child,
    Duration duration = normal,
    Curve curve = enter,
    Duration delay = Duration.zero,
  }) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: duration,
      curve: curve,
      builder: (context, value, child) {
        return Opacity(opacity: value, child: child);
      },
      child: child,
    );
  }

  /// 滑入动画
  static Widget slideIn({
    required Widget child,
    Offset begin = const Offset(0, 0.1),
    Duration duration = normal,
    Curve curve = enter,
    Duration delay = Duration.zero,
  }) {
    return FutureBuilder<void>(
      future: Future<void>.delayed(delay),
      builder: (context, snapshot) {
        final isDelayed = snapshot.connectionState != ConnectionState.done;
        return TweenAnimationBuilder<Offset>(
          tween: Tween(
            begin: isDelayed ? begin : Offset.zero,
            end: Offset.zero,
          ),
          duration: duration,
          curve: curve,
          builder: (context, value, child) {
            return Transform.translate(
              offset: Offset(
                value.dx * MediaQuery.of(context).size.width,
                value.dy * MediaQuery.of(context).size.height,
              ),
              child: child,
            );
          },
          child: child,
        );
      },
    );
  }

  /// 缩放动画
  static Widget scaleIn({
    required Widget child,
    Duration duration = normal,
    Curve curve = bouncyCurve,
    Duration delay = Duration.zero,
  }) {
    return FutureBuilder<void>(
      future: Future<void>.delayed(delay),
      builder: (context, snapshot) {
        final isDelayed = snapshot.connectionState != ConnectionState.done;
        return TweenAnimationBuilder<double>(
          tween: Tween(begin: isDelayed ? 0.8 : 1.0, end: 1.0),
          duration: duration,
          curve: curve,
          builder: (context, value, child) {
            return Transform.scale(scale: value, child: child);
          },
          child: child,
        );
      },
    );
  }

  /// 组合进入动画
  static Widget enterAnimation({
    required Widget child,
    Duration duration = normal,
    int index = 0,
  }) {
    return AnimatedContainer(duration: duration, curve: standard, child: child);
  }

  /// 脉冲动画包装器
  static Widget pulse({
    required Widget child,
    Duration duration = const Duration(milliseconds: 1500),
  }) {
    return _PulseAnimation(duration: duration, child: child);
  }

  /// 交错子项动画
  static Widget staggered({
    required List<Widget> children,
    Duration duration = normal,
    Axis direction = Axis.vertical,
  }) {
    return _StaggeredAnimation(
      children: children,
      duration: duration,
      direction: direction,
    );
  }
}

/// 脉冲动画组件
class _PulseAnimation extends StatefulWidget {
  final Widget child;
  final Duration duration;

  const _PulseAnimation({required this.child, required this.duration});

  @override
  State<_PulseAnimation> createState() => _PulseAnimationState();
}

class _PulseAnimationState extends State<_PulseAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration)
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.scale(
          scale: 1.0 + (_controller.value * 0.05),
          child: Opacity(
            opacity: 0.8 + (_controller.value * 0.2),
            child: child,
          ),
        );
      },
      child: widget.child,
    );
  }
}

/// 交错动画组件
class _StaggeredAnimation extends StatelessWidget {
  final List<Widget> children;
  final Duration duration;
  final Axis direction;

  const _StaggeredAnimation({
    required this.children,
    required this.duration,
    required this.direction,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: children.asMap().entries.map((entry) {
        final child = entry.value;

        return TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.0, end: 1.0),
          duration: duration,
          curve: QAnimations.enter,
          child: child,
          builder: (context, value, child) {
            return Opacity(
              opacity: value,
              child: Transform.translate(
                offset: Offset(0, (1 - value) * 20),
                child: child,
              ),
            );
          },
        );
      }).toList(),
    );
  }
}

/// 脉冲动画组件
class QPulse extends StatefulWidget {
  final Widget child;
  final Duration duration;

  const QPulse({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 1500),
  });

  @override
  State<QPulse> createState() => _QPulseState();
}

class _QPulseState extends State<QPulse> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration)
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.scale(
          scale: 1.0 + (_controller.value * 0.05),
          child: Opacity(
            opacity: 0.8 + (_controller.value * 0.2),
            child: child,
          ),
        );
      },
      child: widget.child,
    );
  }
}
