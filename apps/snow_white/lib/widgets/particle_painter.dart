import 'dart:math';
import 'package:flutter/material.dart';

/// 粒子类型（对齐原版 Android 12种粒子特效）
enum ParticleType {
  star('星星', Icons.star),
  heart('爱心', Icons.favorite),
  sakura('樱花', Icons.local_florist),
  firework('烟花', Icons.auto_awesome),
  snow('雪花', Icons.ac_unit),
  sparkle('闪光', Icons.auto_fix_high),
  confetti('彩纸', Icons.celebration),
  bubble('气泡', Icons.bubble_chart),
  diamond('钻石', Icons.diamond),
  butterfly('蝴蝶', Icons.emoji_nature),
  fourLeaf('四叶草', Icons.eco),
  rainbow('彩虹', Icons.wb_sunny);

  final String label;
  final IconData icon;
  const ParticleType(this.label, this.icon);
}

/// 粒子数据
class Particle {
  double x, y;
  double vx, vy;
  double size;
  double opacity;
  double rotation;
  double rotationSpeed;
  double swayPhase;
  double swayAmplitude;
  final Color color;
  final ParticleType type;
  final double lifetime;
  double age;

  Particle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.size,
    required this.opacity,
    required this.rotation,
    required this.rotationSpeed,
    this.swayPhase = 0.0,
    this.swayAmplitude = 0.0,
    required this.color,
    required this.type,
    this.lifetime = 2.0,
    this.age = 0.0,
  });

  bool get isAlive => age < lifetime;
}

/// 粒子动画系统 - 天女散花式从中心向四周均匀散开
class ParticleSystem {
  final List<Particle> _particles = [];
  final Random _random = Random();

  List<Particle> get particles => _particles;
  bool get isActive => _particles.isNotEmpty;

  /// 发射粒子 - 天女散花：从中心向360度均匀散开，散满画面四周
  void emit(ParticleType type, {required double x, required double y, int count = 80}) {
    final colors = _getColors(type);
    for (var i = 0; i < count; i++) {
      // 均匀分布角度 + 少量随机扰动
      final baseAngle = (i / count) * pi * 2;
      final angle = baseAngle + (_random.nextDouble() - 0.5) * 0.3;
      // 速度随机化，范围广以散满画面四周
      final speed = _random.nextDouble() * 450 + 250;
      // 起始位置微量偏移，避免全部从同一点出发
      final ox = (_random.nextDouble() - 0.5) * 20;
      final oy = (_random.nextDouble() - 0.5) * 20;
      _particles.add(Particle(
        x: x + ox,
        y: y + oy,
        vx: cos(angle) * speed,
        vy: sin(angle) * speed,
        size: _random.nextDouble() * 18 + 6,
        opacity: 1.0,
        rotation: _random.nextDouble() * pi * 2,
        rotationSpeed: (_random.nextDouble() - 0.5) * 6,
        swayPhase: _random.nextDouble() * pi * 2,
        swayAmplitude: _random.nextDouble() * 40 + 15,
        color: colors[_random.nextInt(colors.length)],
        type: type,
        lifetime: 2.5 + _random.nextDouble() * 2.0,
      ));
    }
  }

  /// 更新粒子
  void update(double dt) {
    for (final p in _particles) {
      p.age += dt;
      // 摇摆运动（花瓣飘落感）
      p.vx += sin(p.age * 3 + p.swayPhase) * p.swayAmplitude * dt;
      p.x += p.vx * dt;
      p.y += p.vy * dt;
      // 轻微重力 + 低空气阻力（让粒子飞得更远，散满画面）
      p.vy += 15 * dt;
      p.vx *= 0.995;
      p.vy *= 0.995;
      p.rotation += p.rotationSpeed * dt;
      // 淡出：前35%保持满透明度，后65%渐隐
      final t = p.age / p.lifetime;
      if (t < 0.35) {
        p.opacity = 1.0;
      } else {
        final fadeT = (t - 0.35) / 0.65;
        p.opacity = (1.0 - fadeT * fadeT).clamp(0.0, 1.0);
      }
    }
    _particles.removeWhere((p) => !p.isAlive);
  }

  /// 清除所有粒子
  void clear() => _particles.clear();

  List<Color> _getColors(ParticleType type) {
    switch (type) {
      case ParticleType.star:
        return [const Color(0xFFFFD700), const Color(0xFFFFF8DC), const Color(0xFFFFA500)];
      case ParticleType.heart:
        return [const Color(0xFFE64A19), const Color(0xFFFF6B35), const Color(0xFFFF8A65)];
      case ParticleType.sakura:
        return [const Color(0xFFFFB7C5), const Color(0xFFFFC0CB), const Color(0xFFFFF0F5)];
      case ParticleType.firework:
        return [const Color(0xFFE64A19), const Color(0xFFFFD700), const Color(0xFFFF6B35), const Color(0xFFFFFFFF)];
      case ParticleType.snow:
        return [const Color(0xFFFFFFFF), const Color(0xFFF0F8FF), const Color(0xFFE6E6FA)];
      case ParticleType.sparkle:
        return [const Color(0xFFFFD700), const Color(0xFFFFFFFF), const Color(0xFFFF6B35)];
      case ParticleType.confetti:
        return [const Color(0xFFE64A19), const Color(0xFFFF6B35), const Color(0xFFFFD700), const Color(0xFFFF8A65)];
      case ParticleType.bubble:
        return [const Color(0xFF87CEEB), const Color(0xFFADD8E6), const Color(0xFFB0E0E6)];
      case ParticleType.diamond:
        return [const Color(0xFFE0E0FF), const Color(0xFFDDA0DD), const Color(0xFF87CEEB)];
      case ParticleType.butterfly:
        return [const Color(0xFFE64A19), const Color(0xFFFF6B35), const Color(0xFFFFD700)];
      case ParticleType.fourLeaf:
        return [const Color(0xFF00FF00), const Color(0xFF32CD32), const Color(0xFF98FB98)];
      case ParticleType.rainbow:
        return [const Color(0xFFFF0000), const Color(0xFFFF7F00), const Color(0xFFFFFF00), const Color(0xFF00FF00), const Color(0xFF0000FF), const Color(0xFF8B00FF)];
    }
  }
}

/// 粒子动画绘制器 - 带光晕效果
class ParticlePainter extends CustomPainter {
  final List<Particle> particles;

  ParticlePainter(this.particles);

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in particles) {
      if (!p.isAlive) continue;
      final scale = p.size / 10;
      // 脉冲闪烁效果：粒子大小随时间正弦波动
      final pulse = 1.0 + sin(p.age * 8 + p.swayPhase) * 0.15;

      // 外层光晕（大范围模糊）
      final glowPaint = Paint()
        ..color = p.color.withValues(alpha: p.opacity * 0.15)
        ..style = PaintingStyle.fill
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
      canvas.save();
      canvas.translate(p.x, p.y);
      canvas.rotate(p.rotation);
      canvas.scale(scale * 2.2 * pulse);
      _drawParticleShape(canvas, glowPaint, p.type);
      canvas.restore();

      // 内层光晕
      final innerGlowPaint = Paint()
        ..color = p.color.withValues(alpha: p.opacity * 0.35)
        ..style = PaintingStyle.fill
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
      canvas.save();
      canvas.translate(p.x, p.y);
      canvas.rotate(p.rotation);
      canvas.scale(scale * 1.4 * pulse);
      _drawParticleShape(canvas, innerGlowPaint, p.type);
      canvas.restore();

      // 主体层
      final paint = Paint()
        ..color = p.color.withValues(alpha: p.opacity)
        ..style = PaintingStyle.fill;
      canvas.save();
      canvas.translate(p.x, p.y);
      canvas.rotate(p.rotation);
      canvas.scale(scale * pulse);
      _drawParticleShape(canvas, paint, p.type);
      canvas.restore();

      // 高光点（白色亮点增加闪耀感）
      if (p.opacity > 0.5) {
        final highlightPaint = Paint()
          ..color = Colors.white.withValues(alpha: p.opacity * 0.6)
          ..style = PaintingStyle.fill;
        canvas.drawCircle(
          Offset(p.x, p.y),
          scale * 1.5 * pulse,
          highlightPaint,
        );
      }
    }
  }

  void _drawParticleShape(Canvas canvas, Paint paint, ParticleType type) {
    final path = Path();
    switch (type) {
      case ParticleType.star:
        _drawStar(path);
      case ParticleType.heart:
        _drawHeart(path);
      case ParticleType.diamond:
        _drawDiamond(path);
      case ParticleType.fourLeaf:
        _drawClover(path);
      case ParticleType.sakura:
        _drawSakura(path);
      default:
        canvas.drawCircle(const Offset(0, 0), 5, paint);
        return;
    }
    canvas.drawPath(path, paint);
  }

  void _drawStar(Path path) {
    const r = 5.0;
    const innerR = 2.0;
    for (var i = 0; i < 10; i++) {
      final angle = (i * 36 - 90) * pi / 180;
      final radius = i.isEven ? r : innerR;
      final x = cos(angle) * radius;
      final y = sin(angle) * radius;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
  }

  void _drawHeart(Path path) {
    path.moveTo(0, 5);
    path.cubicTo(-5, 0, -5, -5, 0, -3);
    path.cubicTo(5, -5, 5, 0, 0, 5);
    path.close();
  }

  void _drawDiamond(Path path) {
    path.moveTo(0, -5);
    path.lineTo(5, 0);
    path.lineTo(0, 5);
    path.lineTo(-5, 0);
    path.close();
  }

  void _drawClover(Path path) {
    const r = 3.0;
    for (var i = 0; i < 4; i++) {
      final angle = i * pi / 2;
      final cx = cos(angle) * r;
      final cy = sin(angle) * r;
      path.addOval(Rect.fromCircle(center: Offset(cx, cy), radius: r));
    }
  }

  void _drawSakura(Path path) {
    const r = 5.0;
    for (var i = 0; i < 5; i++) {
      final angle = (i * 72 - 90) * pi / 180;
      final cx = cos(angle) * r * 0.6;
      final cy = sin(angle) * r * 0.6;
      path.addOval(Rect.fromCircle(center: Offset(cx, cy), radius: r * 0.45));
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

/// 独立粒子动画组件 - 自管理AnimationController，不触发父级重建
class ParticleAnimationWidget extends StatefulWidget {
  final ParticleSystem particleSystem;
  const ParticleAnimationWidget({super.key, required this.particleSystem});
  @override
  State<ParticleAnimationWidget> createState() => _ParticleAnimationWidgetState();
}

class _ParticleAnimationWidgetState extends State<ParticleAnimationWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    );
    _controller.addListener(_tick);
    if (widget.particleSystem.isActive) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant ParticleAnimationWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.particleSystem.isActive && !_controller.isAnimating) {
      _controller.repeat();
    }
  }

  void _tick() {
    widget.particleSystem.update(0.016);
    if (!widget.particleSystem.isActive) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) => CustomPaint(
            painter: ParticlePainter(widget.particleSystem.particles),
          ),
        ),
      ),
    );
  }
}
