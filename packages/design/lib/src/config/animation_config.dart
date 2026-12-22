import 'package:flutter/material.dart';

/// Material Design 动画配置系统
///
/// 遵循 Material Design 规范：
/// - 动画时长: 300-400ms
/// - Easing: easeOut（符合物理减速规律）
/// - 元素出现: 从下方滑入 + 渐显
/// - 元素消失: 向下方滑出 + 渐隐
class MaterialAnimationConfig {
  MaterialAnimationConfig._();

  // ==================== 动画时长 (Material Design 规范) ====================

  /// 快速动画 - 200ms (用于微交互)
  static const Duration quick = Duration(milliseconds: 200);

  /// 标准动画 - 300ms (Material Design 推荐)
  static const Duration standard = Duration(milliseconds: 300);

  /// 中等动画 - 350ms (复杂过渡)
  static const Duration moderate = Duration(milliseconds: 350);

  /// 慢速动画 - 400ms (大型元素)
  static const Duration slow = Duration(milliseconds: 400);

  /// 强调动画 - 500ms (重要元素出现)
  static const Duration emphasized = Duration(milliseconds: 500);

  // ==================== 动画曲线 (Material Design 规范) ====================

  /// 标准曲线 - easeOut (物理减速)
  static const Curve standardCurve = Curves.easeOut;

  /// 进入曲线 - easeOutCubic (平滑减速)
  static const Curve enterCurve = Curves.easeOutCubic;

  /// 退出曲线 - easeInCubic (平滑加速)
  static const Curve exitCurve = Curves.easeInCubic;

  /// 弹性曲线 - easeOutBack (轻微回弹)
  static const Curve elasticCurve = Curves.easeOutBack;

  /// 强调曲线 - easeOutQuart (强减速)
  static const Curve emphasizedCurve = Curves.easeOutQuart;

  /// 减速曲线 - decelerate (线性减速)
  static const Curve decelerateCurve = Curves.decelerate;

  // ==================== 阴影动画时长 ====================

  /// 阴影变化动画 - 200ms (快速响应)
  static const Duration shadowDuration = Duration(milliseconds: 200);

  /// 阴影变化曲线 - easeOut
  static const Curve shadowCurve = Curves.easeOut;

  // ==================== 水波纹动画 ====================

  /// 水波纹扩散时长 - 400ms
  static const Duration rippleDuration = Duration(milliseconds: 400);

  /// 水波纹曲线 - easeOut
  static const Curve rippleCurve = Curves.easeOut;

  // ==================== 预设动画组合 ====================

  /// 元素出现动画：从下方滑入 + 渐显
  ///
  /// offset: 0.1 -> 0 (从下方10%位置滑入)
  /// opacity: 0 -> 1 (渐显)
  static Widget slideInFromBottom({
    required Widget child,
    Duration duration = standard,
    Curve curve = enterCurve,
    double offset = 0.1,
    int delayMs = 0,
  }) {
    if (delayMs > 0) {
      return FutureBuilder<void>(
        future: Future.delayed(Duration(milliseconds: delayMs)),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const SizedBox.shrink();
          }
          return _SlideInAnimation(
            duration: duration,
            curve: curve,
            offset: Offset(0, offset),
            child: child,
          );
        },
      );
    }
    return _SlideInAnimation(
      duration: duration,
      curve: curve,
      offset: Offset(0, offset),
      child: child,
    );
  }

  /// 元素从左侧滑入 + 渐显
  static Widget slideInFromLeft({
    required Widget child,
    Duration duration = standard,
    Curve curve = enterCurve,
    double offset = 0.1,
  }) {
    return _SlideInAnimation(
      duration: duration,
      curve: curve,
      offset: Offset(-offset, 0),
      child: child,
    );
  }

  /// 元素从右侧滑入 + 渐显
  static Widget slideInFromRight({
    required Widget child,
    Duration duration = standard,
    Curve curve = enterCurve,
    double offset = 0.1,
  }) {
    return _SlideInAnimation(
      duration: duration,
      curve: curve,
      offset: Offset(offset, 0),
      child: child,
    );
  }

  /// 元素渐显动画
  static Widget fadeIn({
    required Widget child,
    Duration duration = standard,
    Curve curve = enterCurve,
    int delayMs = 0,
  }) {
    if (delayMs > 0) {
      return FutureBuilder<void>(
        future: Future.delayed(Duration(milliseconds: delayMs)),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const SizedBox.shrink();
          }
          return _FadeInAnimation(
            duration: duration,
            curve: curve,
            child: child,
          );
        },
      );
    }
    return _FadeInAnimation(duration: duration, curve: curve, child: child);
  }

  /// 结果展示动画：渐显 + 轻微放大
  ///
  /// scale: 1.0 -> 1.05 -> 1.0 (轻微放大后恢复)
  static Widget resultReveal({
    required Widget child,
    Duration duration = moderate,
    Curve curve = elasticCurve,
  }) {
    return _ScaleInAnimation(
      duration: duration,
      curve: curve,
      scaleStart: 0.95,
      scalePeak: 1.02,
      child: child,
    );
  }

  /// 缩放进入动画
  static Widget scaleIn({
    required Widget child,
    Duration duration = standard,
    Curve curve = elasticCurve,
    double scaleStart = 0.8,
  }) {
    return _ScaleInAnimation(
      duration: duration,
      curve: curve,
      scaleStart: scaleStart,
      scalePeak: 1.0,
      child: child,
    );
  }

  /// 交错动画列表
  static Widget staggeredList({
    required List<Widget> children,
    Duration duration = standard,
    Duration staggerDelay = const Duration(milliseconds: 50),
    Axis direction = Axis.vertical,
  }) {
    return _StaggeredListAnimation(
      children: children,
      duration: duration,
      staggerDelay: staggerDelay,
      direction: direction,
    );
  }

  /// 脉冲动画（用于强调）
  static Widget pulse({
    required Widget child,
    Duration duration = const Duration(milliseconds: 1000),
    double scaleMin = 0.97,
    double scaleMax = 1.03,
  }) {
    return _PulseAnimation(
      duration: duration,
      scaleMin: scaleMin,
      scaleMax: scaleMax,
      child: child,
    );
  }
}

/// 滑入动画组件
class _SlideInAnimation extends StatefulWidget {
  final Widget child;
  final Duration duration;
  final Curve curve;
  final Offset offset;

  const _SlideInAnimation({
    required this.child,
    required this.duration,
    required this.curve,
    required this.offset,
  });

  @override
  State<_SlideInAnimation> createState() => _SlideInAnimationState();
}

class _SlideInAnimationState extends State<_SlideInAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: widget.duration, vsync: this);
    _fadeAnimation = CurvedAnimation(parent: _controller, curve: widget.curve);
    _slideAnimation = Tween<Offset>(
      begin: widget.offset,
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: widget.curve));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(position: _slideAnimation, child: widget.child),
    );
  }
}

/// 渐显动画组件
class _FadeInAnimation extends StatefulWidget {
  final Widget child;
  final Duration duration;
  final Curve curve;

  const _FadeInAnimation({
    required this.child,
    required this.duration,
    required this.curve,
  });

  @override
  State<_FadeInAnimation> createState() => _FadeInAnimationState();
}

class _FadeInAnimationState extends State<_FadeInAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: widget.duration, vsync: this);
    _fadeAnimation = CurvedAnimation(parent: _controller, curve: widget.curve);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(opacity: _fadeAnimation, child: widget.child);
  }
}

/// 缩放动画组件（支持峰值）
class _ScaleInAnimation extends StatefulWidget {
  final Widget child;
  final Duration duration;
  final Curve curve;
  final double scaleStart;
  final double scalePeak;

  const _ScaleInAnimation({
    required this.child,
    required this.duration,
    required this.curve,
    required this.scaleStart,
    required this.scalePeak,
  });

  @override
  State<_ScaleInAnimation> createState() => _ScaleInAnimationState();
}

class _ScaleInAnimationState extends State<_ScaleInAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: widget.duration, vsync: this);

    // 如果有峰值，使用多段动画
    if (widget.scalePeak != 1.0 && widget.scalePeak > widget.scaleStart) {
      _scaleAnimation = TweenSequence<double>([
        TweenSequenceItem(
          tween: Tween(
            begin: widget.scaleStart,
            end: widget.scalePeak,
          ).chain(CurveTween(curve: Curves.easeOut)),
          weight: 60,
        ),
        TweenSequenceItem(
          tween: Tween(
            begin: widget.scalePeak,
            end: 1.0,
          ).chain(CurveTween(curve: Curves.easeInOut)),
          weight: 40,
        ),
      ]).animate(_controller);
    } else {
      _scaleAnimation = Tween<double>(
        begin: widget.scaleStart,
        end: 1.0,
      ).animate(CurvedAnimation(parent: _controller, curve: widget.curve));
    }

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(scale: _scaleAnimation, child: widget.child);
  }
}

/// 交错列表动画组件
class _StaggeredListAnimation extends StatelessWidget {
  final List<Widget> children;
  final Duration duration;
  final Duration staggerDelay;
  final Axis direction;

  const _StaggeredListAnimation({
    required this.children,
    required this.duration,
    required this.staggerDelay,
    required this.direction,
  });

  @override
  Widget build(BuildContext context) {
    final items = children.asMap().entries.map((entry) {
      final index = entry.key;
      final child = entry.value;
      final delayMs = index * staggerDelay.inMilliseconds;

      return MaterialAnimationConfig.slideInFromBottom(
        duration: duration,
        delayMs: delayMs,
        offset: 0.05,
        child: child,
      );
    }).toList();

    if (direction == Axis.vertical) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: items,
      );
    } else {
      return Row(mainAxisSize: MainAxisSize.min, children: items);
    }
  }
}

/// 脉冲动画组件
class _PulseAnimation extends StatefulWidget {
  final Widget child;
  final Duration duration;
  final double scaleMin;
  final double scaleMax;

  const _PulseAnimation({
    required this.child,
    required this.duration,
    required this.scaleMin,
    required this.scaleMax,
  });

  @override
  State<_PulseAnimation> createState() => _PulseAnimationState();
}

class _PulseAnimationState extends State<_PulseAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: widget.duration, vsync: this)
      ..repeat(reverse: true);
    _scaleAnimation = Tween<double>(
      begin: widget.scaleMin,
      end: widget.scaleMax,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(scale: _scaleAnimation, child: widget.child);
  }
}

/// 阴影动画包装器
///
/// 用于卡片等组件的阴影状态变化动画
class AnimatedShadow extends StatelessWidget {
  final Widget child;
  final List<BoxShadow> shadows;
  final BorderRadius borderRadius;
  final Duration duration;
  final Curve curve;

  const AnimatedShadow({
    super.key,
    required this.child,
    required this.shadows,
    this.borderRadius = BorderRadius.zero,
    this.duration = MaterialAnimationConfig.shadowDuration,
    this.curve = MaterialAnimationConfig.shadowCurve,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: duration,
      curve: curve,
      decoration: BoxDecoration(borderRadius: borderRadius, boxShadow: shadows),
      child: child,
    );
  }
}

/// Material Design 阴影层级
///
/// 根据 Material Design 规范定义阴影等级
class MaterialElevation {
  MaterialElevation._();

  /// 默认状态 - 4dp elevation
  static const List<BoxShadow> level4 = [
    BoxShadow(color: Color(0x1A000000), offset: Offset(0, 2), blurRadius: 4),
    BoxShadow(color: Color(0x12000000), offset: Offset(0, 4), blurRadius: 8),
  ];

  /// hover/聚焦状态 - 8dp elevation
  static const List<BoxShadow> level8 = [
    BoxShadow(color: Color(0x1A000000), offset: Offset(0, 4), blurRadius: 8),
    BoxShadow(color: Color(0x15000000), offset: Offset(0, 8), blurRadius: 16),
  ];

  /// 点击/按压状态 - 2dp elevation
  static const List<BoxShadow> level2 = [
    BoxShadow(color: Color(0x0D000000), offset: Offset(0, 1), blurRadius: 2),
  ];

  /// 结果卡片/重要元素 - 12dp elevation
  static const List<BoxShadow> level12 = [
    BoxShadow(color: Color(0x1A000000), offset: Offset(0, 8), blurRadius: 16),
    BoxShadow(color: Color(0x1E000000), offset: Offset(0, 12), blurRadius: 24),
  ];

  /// 无阴影 - 0dp
  static const List<BoxShadow> level0 = [];

  /// 品牌色阴影（用于渐变卡片）
  static List<BoxShadow> coloredShadow(Color color, {double opacity = 0.2}) {
    return [
      BoxShadow(
        color: color.withValues(alpha: opacity),
        offset: const Offset(0, 4),
        blurRadius: 12,
      ),
      BoxShadow(
        color: color.withValues(alpha: opacity * 0.5),
        offset: const Offset(0, 8),
        blurRadius: 24,
      ),
    ];
  }
}
