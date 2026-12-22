import 'dart:math' as math;
import 'package:flutter/material.dart';

class AiLoadingAnimation extends StatefulWidget {
  final double size;
  final Color? primaryColor;
  final Color? secondaryColor;
  final String? loadingText;

  const AiLoadingAnimation({
    super.key,
    this.size = 120,
    this.primaryColor,
    this.secondaryColor,
    this.loadingText,
  });

  @override
  State<AiLoadingAnimation> createState() => _AiLoadingAnimationState();
}

class _AiLoadingAnimationState extends State<AiLoadingAnimation>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _rotateController;
  late AnimationController _particleController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _rotateAnimation;

  final List<_Particle> _particles = [];
  final math.Random _random = math.Random();

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);

    _rotateController = AnimationController(
      duration: const Duration(milliseconds: 3000),
      vsync: this,
    )..repeat();

    _particleController = AnimationController(
      duration: const Duration(milliseconds: 50),
      vsync: this,
    )..repeat();

    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _rotateAnimation = Tween<double>(
      begin: 0,
      end: 2 * math.pi,
    ).animate(CurvedAnimation(parent: _rotateController, curve: Curves.linear));

    _initParticles();
  }

  void _initParticles() {
    for (int i = 0; i < 12; i++) {
      _particles.add(
        _Particle(
          angle: (2 * math.pi / 12) * i,
          speed: 0.5 + _random.nextDouble() * 0.5,
          size: 2 + _random.nextDouble() * 3,
          opacity: 0.3 + _random.nextDouble() * 0.7,
        ),
      );
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _rotateController.dispose();
    _particleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = widget.primaryColor ?? Theme.of(context).primaryColor;
    final secondaryColor =
        widget.secondaryColor ??
        HSLColor.fromColor(primaryColor).withLightness(0.7).toColor();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: widget.size,
          height: widget.size,
          child: AnimatedBuilder(
            animation: Listenable.merge([
              _pulseAnimation,
              _rotateAnimation,
              _particleController,
            ]),
            builder: (context, child) {
              return CustomPaint(
                painter: _AiLoadingPainter(
                  pulseValue: _pulseAnimation.value,
                  rotateValue: _rotateAnimation.value,
                  particles: _particles,
                  primaryColor: primaryColor,
                  secondaryColor: secondaryColor,
                ),
              );
            },
          ),
        ),
        if (widget.loadingText != null) ...[
          const SizedBox(height: 24),
          _PulsingText(text: widget.loadingText!, color: primaryColor),
        ],
      ],
    );
  }
}

class _AiLoadingPainter extends CustomPainter {
  final double pulseValue;
  final double rotateValue;
  final List<_Particle> particles;
  final Color primaryColor;
  final Color secondaryColor;

  _AiLoadingPainter({
    required this.pulseValue,
    required this.rotateValue,
    required this.particles,
    required this.primaryColor,
    required this.secondaryColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final baseRadius = size.width / 3;

    _drawGlowRings(canvas, center, baseRadius);
    _drawRotatingArcs(canvas, center, baseRadius);
    _drawBrainIcon(canvas, center, baseRadius * 0.5);
    _drawParticles(canvas, center, baseRadius);
  }

  void _drawGlowRings(Canvas canvas, Offset center, double radius) {
    for (int i = 3; i >= 0; i--) {
      final ringRadius = radius * (1 + i * 0.15) * pulseValue;
      final paint = Paint()
        ..color = primaryColor.withValues(alpha: 0.1 - i * 0.02)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2 + i * 2;

      canvas.drawCircle(center, ringRadius, paint);
    }
  }

  void _drawRotatingArcs(Canvas canvas, Offset center, double radius) {
    final arcPaint = Paint()
      ..shader = SweepGradient(
        colors: [
          primaryColor.withValues(alpha: 0.0),
          primaryColor,
          secondaryColor,
          primaryColor.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.3, 0.6, 1.0],
        transform: GradientRotation(rotateValue),
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 3;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius * pulseValue),
      rotateValue,
      math.pi * 1.5,
      false,
      arcPaint,
    );

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius * 0.7 * pulseValue),
      -rotateValue * 0.5,
      math.pi * 1.2,
      false,
      arcPaint..strokeWidth = 2,
    );
  }

  void _drawBrainIcon(Canvas canvas, Offset center, double radius) {
    final iconPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [primaryColor, secondaryColor],
      ).createShader(Rect.fromCircle(center: center, radius: radius));

    final path = _createBrainPath(center, radius * pulseValue);
    canvas.drawPath(path, iconPaint..style = PaintingStyle.fill);
  }

  Path _createBrainPath(Offset center, double size) {
    final path = Path();
    final s = size * 0.8;

    path.moveTo(center.dx, center.dy - s * 0.6);

    path.cubicTo(
      center.dx + s * 0.5,
      center.dy - s * 0.6,
      center.dx + s * 0.7,
      center.dy - s * 0.2,
      center.dx + s * 0.6,
      center.dy + s * 0.1,
    );

    path.cubicTo(
      center.dx + s * 0.8,
      center.dy + s * 0.3,
      center.dx + s * 0.5,
      center.dy + s * 0.6,
      center.dx + s * 0.2,
      center.dy + s * 0.5,
    );

    path.cubicTo(
      center.dx + s * 0.1,
      center.dy + s * 0.7,
      center.dx - s * 0.1,
      center.dy + s * 0.7,
      center.dx - s * 0.2,
      center.dy + s * 0.5,
    );

    path.cubicTo(
      center.dx - s * 0.5,
      center.dy + s * 0.6,
      center.dx - s * 0.8,
      center.dy + s * 0.3,
      center.dx - s * 0.6,
      center.dy + s * 0.1,
    );

    path.cubicTo(
      center.dx - s * 0.7,
      center.dy - s * 0.2,
      center.dx - s * 0.5,
      center.dy - s * 0.6,
      center.dx,
      center.dy - s * 0.6,
    );

    path.close();
    return path;
  }

  void _drawParticles(Canvas canvas, Offset center, double radius) {
    for (final particle in particles) {
      final angle = particle.angle + rotateValue * particle.speed;
      final distance =
          radius * 1.3 + math.sin(rotateValue * 3 + particle.angle) * 10;

      final x = center.dx + math.cos(angle) * distance;
      final y = center.dy + math.sin(angle) * distance;

      final paint = Paint()
        ..color = primaryColor.withValues(alpha: particle.opacity * pulseValue)
        ..style = PaintingStyle.fill;

      canvas.drawCircle(Offset(x, y), particle.size, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _AiLoadingPainter oldDelegate) {
    return pulseValue != oldDelegate.pulseValue ||
        rotateValue != oldDelegate.rotateValue;
  }
}

class _Particle {
  final double angle;
  final double speed;
  final double size;
  final double opacity;

  _Particle({
    required this.angle,
    required this.speed,
    required this.size,
    required this.opacity,
  });
}

class _PulsingText extends StatefulWidget {
  final String text;
  final Color color;

  const _PulsingText({required this.text, required this.color});

  @override
  State<_PulsingText> createState() => _PulsingTextState();
}

class _PulsingTextState extends State<_PulsingText>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    )..repeat(reverse: true);

    _animation = Tween<double>(
      begin: 0.5,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Opacity(
          opacity: _animation.value,
          child: Text(
            widget.text,
            style: TextStyle(
              color: widget.color,
              fontSize: 16,
              fontWeight: FontWeight.w500,
              letterSpacing: 2,
            ),
          ),
        );
      },
    );
  }
}

class AiConnectingOverlay extends StatefulWidget {
  final String? appName;
  final VoidCallback? onCancel;

  const AiConnectingOverlay({super.key, this.appName, this.onCancel});

  @override
  State<AiConnectingOverlay> createState() => _AiConnectingOverlayState();
}

class _AiConnectingOverlayState extends State<AiConnectingOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  int _dotCount = 0;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(
          duration: const Duration(milliseconds: 500),
          vsync: this,
        )..addStatusListener((status) {
          if (status == AnimationStatus.completed) {
            setState(() {
              _dotCount = (_dotCount + 1) % 4;
            });
            _controller.forward(from: 0);
          }
        });
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appName = widget.appName ?? 'AI助手';

    return Container(
      color: Colors.black.withValues(alpha: 0.7),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AiLoadingAnimation(size: 100, primaryColor: theme.primaryColor),
            const SizedBox(height: 32),
            Text(
              '正在连接$appName${'.' * _dotCount}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 24),
            if (widget.onCancel != null)
              TextButton(
                onPressed: widget.onCancel,
                child: const Text(
                  '取消',
                  style: TextStyle(color: Colors.white54, fontSize: 14),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class AiPageTransition extends PageRouteBuilder<void> {
  final Widget page;

  AiPageTransition({required this.page})
    : super(
        pageBuilder: (context, animation, secondaryAnimation) => page,
        transitionDuration: const Duration(milliseconds: 400),
        reverseTransitionDuration: const Duration(milliseconds: 300),
        opaque: false,
        barrierColor: Colors.black54,
        barrierDismissible: true,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final slideAnimation =
              Tween<Offset>(
                begin: const Offset(0, 1),
                end: Offset.zero,
              ).animate(
                CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
              );

          final fadeAnimation = Tween<double>(
            begin: 0,
            end: 1,
          ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOut));

          return SlideTransition(
            position: slideAnimation,
            child: FadeTransition(opacity: fadeAnimation, child: child),
          );
        },
      );
}
