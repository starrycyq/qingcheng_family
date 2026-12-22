import 'package:flutter/material.dart';
import 'package:design/design.dart';
import '../main.dart';

/// 启动画面 - Logo缩放 + 渐变背景 + 进度条动画序列
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  static Future<void> navigateToMain(BuildContext context) async {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, route, animation) => const MainScreen(),
        transitionDuration: const Duration(milliseconds: 800),
        reverseTransitionDuration: const Duration(milliseconds: 400),
        transitionsBuilder: (context, animation, _, child) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position:
                  Tween<Offset>(
                    begin: const Offset(0, 0.05),
                    end: Offset.zero,
                  ).animate(
                    CurvedAnimation(
                      parent: animation,
                      curve: Curves.easeOutCubic,
                    ),
                  ),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _logoController;
  late AnimationController _fadeController;
  late AnimationController _barController;
  late Animation<double> _logoScale;
  late Animation<double> _logoOpacity;
  late Animation<double> _textFade;
  late Animation<double> _barProgress;

  @override
  void initState() {
    super.initState();

    // Logo缩放动画
    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _logoScale = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.elasticOut),
    );
    _logoOpacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _logoController,
        curve: const Interval(0.0, 0.6, curve: Curves.easeIn),
      ),
    );

    // 文字渐入
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _textFade = CurvedAnimation(parent: _fadeController, curve: Curves.easeOut);

    // 进度条
    _barController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    );
    _barProgress = Tween<double>(
      begin: 0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _barController, curve: Curves.easeInOut));

    _runAnimationSequence();
  }

  Future<void> _runAnimationSequence() async {
    await _logoController.forward(); // Phase 1: Logo弹出
    _fadeController.forward(); // Phase 2: 文字渐入
    await Future.delayed(const Duration(milliseconds: 300));
    _barController.forward(); // Phase 3: 进度条
    await Future.delayed(const Duration(milliseconds: 2600)); // Phase 4: 等待完成
    if (!mounted) return;
    await Future.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;
    SplashScreen.navigateToMain(context);
  }

  @override
  void dispose() {
    _logoController.dispose();
    _fadeController.dispose();
    _barController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [QColors.deepForest, QColors.deepForestDark],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo区域
                AnimatedBuilder(
                  animation: _logoController,
                  builder: (context, _) {
                    return Opacity(
                      opacity: _logoOpacity.value,
                      child: Transform.scale(
                        scale: _logoScale.value,
                        child: _buildLogo(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 28),
                // 标题文字
                FadeTransition(
                  opacity: _textFade,
                  child: const Column(
                    children: [
                      Text(
                        'MyPhone',
                        style: TextStyle(
                          fontSize: 34,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          letterSpacing: 1.5,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        '手机工具箱',
                        style: TextStyle(
                          fontSize: 15,
                          color: Colors.white70,
                          letterSpacing: 2,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 60),
                // 进度条
                SizedBox(
                  width: 200,
                  child: AnimatedBuilder(
                    animation: _barController,
                    builder: (context, _) {
                      return ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: _barProgress.value,
                          backgroundColor: Colors.white.withValues(alpha: 0.2),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white.withValues(alpha: 0.9),
                          ),
                          minHeight: 5,
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                FadeTransition(
                  opacity: _textFade,
                  child: AnimatedBuilder(
                    animation: _barController,
                    builder: (context, _) {
                      return Text(
                        '${(_barProgress.value * 100).toInt()}%',
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.white60,
                          fontWeight: FontWeight.w500,
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return Container(
      width: 100,
      height: 100,
      decoration: BoxDecoration(
        gradient: const RadialGradient(colors: [Colors.white, Colors.white70]),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: const Center(
          child: Icon(Icons.smartphone, size: 52, color: QColors.deepForest),
      ),
    );
  }
}
