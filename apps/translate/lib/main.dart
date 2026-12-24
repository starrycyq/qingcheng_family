import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:capability/capability.dart';
import 'package:design/design.dart';
import 'package:ipc/ipc.dart';
import 'package:storage/storage.dart';
import 'state/translate_state.dart';
import 'screens/unit_screen.dart';
import 'screens/encode_screen.dart';
import 'screens/color_screen.dart';
import 'screens/pinyin_screen.dart';
import 'screens/markdown_screen.dart';
import 'screens/chinese_screen.dart';
import 'screens/term_screen.dart';
import 'screens/classical_screen.dart';
import 'screens/history_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. 初始化存储
  await QingChengStorage.instance.init();
  QingChengStorage.instance.setCurrentAppId('com.qingcheng.translate');

  // 2. 初始化状态
  final translateState = TranslateState();
  await translateState.init();

  // 3. 注册能力
  CapabilityRegistry.instance.register(TranslateCapability(translateState));

  // 4. IPC 注册
  try {
    final discovery = IpcDiscovery(appId: 'translate', packageName: 'com.qingcheng.translate');
    await discovery.register(
      FamilyAppInfo(
        appId: 'translate',
        packageName: 'com.qingcheng.translate',
        version: '1.0.0',
        displayName: '清诚翻译',
        capabilities: [
          const AppCapability(method: 'history', description: '历史记录'),
        ],
      ),
    );
  } catch (e) {
    debugPrint('[translate] IPC 注册失败: $e');
  }

  // 5. 运行
    // 启动 IPC 服务端，把进程内能力桥接为跨进程能力
  final ipcServer = IpcServer(appId: 'translate', packageName: 'com.qingcheng.translate');
  ipcServer.registerCapabilityHandlers(CapabilityRegistry.instance);
  await ipcServer.start();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => QThemeProvider(initialTheme: 'modern'),
        ),
        ChangeNotifierProvider.value(value: translateState),
      ],
      child: const QingChengTranslateApp(),
    ),
  );
}

class QingChengTranslateApp extends StatelessWidget {
  const QingChengTranslateApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<QThemeProvider>();
    return MaterialApp(
      title: '清诚翻译',
      debugShowCheckedModeBanner: false,
      theme: themeProvider.materialTheme,
      home: const TranslateHome(),
    );
  }
}

/// 翻译首页 - 圆盘环绕式导航 + 收缩-发散动画
class TranslateHome extends StatefulWidget {
  const TranslateHome({super.key});

  @override
  State<TranslateHome> createState() => _TranslateHomeState();
}

class _TranslateHomeState extends State<TranslateHome>
    with TickerProviderStateMixin {
  late AnimationController _animController;
  bool _isAnimating = false;
  bool _isInteraction = false;

  static const _features = [
    _FeatureInfo('unit', '单位转换', Icons.straighten, Color(0xFF4CAF50)),
    _FeatureInfo('encode', '解码工具', Icons.lock_open, Color(0xFFFF9800)),
    _FeatureInfo('color', '配色转换', Icons.palette, Color(0xFFE91E63)),
    _FeatureInfo('pinyin', '拼音工具', Icons.auto_fix_high, Color(0xFF009688)),
    _FeatureInfo('markdown', '智能排版', Icons.article, Color(0xFF2196F3)),
    _FeatureInfo('chinese', '简繁转换', Icons.translate, Color(0xFF9C27B0)),
    _FeatureInfo('term', '术语翻译', Icons.school, Color(0xFF00BCD4)),
    _FeatureInfo('classical', '文言翻译', Icons.menu_book, Color(0xFF795548)),
  ];

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      duration: const Duration(milliseconds: 1100),
      vsync: this,
    );
    _animController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _animController.value = 0.0;
        setState(() {
          _isAnimating = false;
          _isInteraction = false;
        });
      }
    });
    // 入场动画: 从 burst 阶段开始,工具球弹出
    _animController.value = 0.45;
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) _animController.forward();
    });
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _onHubTap() {
    if (_isAnimating) return;
    setState(() {
      _isAnimating = true;
      _isInteraction = true;
    });
    _animController.forward(from: 0.0);
  }

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);

    return Scaffold(
      backgroundColor: theme.backgroundColor,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final w = constraints.maxWidth;
            final h = constraints.maxHeight;
            final centerX = w / 2;
            final centerY = h / 2;
            final radius = math.min(w, h) * 0.32;

            return Stack(
              clipBehavior: Clip.none,
              children: [
                // 顶部标题栏
                Positioned(
                  top: 8,
                  left: 0,
                  right: 0,
                  child: _buildTitleBar(theme),
                ),

                // 底部历史按钮
                Positioned(
                  bottom: 12,
                  left: 0,
                  right: 0,
                  child: Center(child: _buildHistoryButton(context, theme)),
                ),

                // 中心 Hub
                Positioned(
                  left: centerX - 50,
                  top: centerY - 50,
                  child: _buildCenterHub(theme),
                ),

                // 8 个环绕功能球
                ...List.generate(_features.length, (i) {
                  final angle =
                      -math.pi / 2 + (2 * math.pi * i / _features.length);
                  final dx = centerX + radius * math.cos(angle);
                  final dy = centerY + radius * math.sin(angle);
                  return Positioned(
                    left: dx - 34,
                    top: dy - 28,
                    child: _buildOrb(
                      context, _features[i], theme, i, angle, radius),
                  );
                }),
              ],
            );
          },
        ),
      ),
    );
  }

  // ── 顶部标题 (新芽绿主题色) ──────────────────────────
  Widget _buildTitleBar(QThemeData theme) {
    const sproutLight = Color(0xFF4CAF50);
    const sproutDark = Color(0xFF2E7D32);

    return Column(
      children: [
        // 主标题: 新芽绿渐变文字
        ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [sproutLight, sproutDark],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ).createShader(bounds),
          child: const Text(
            '清诚翻译',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: -0.3,
              height: 1.2,
            ),
          ),
        ),
        const SizedBox(height: 2),
        // 副标题: 主题色 + 装饰线
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 16,
              height: 2,
              decoration: BoxDecoration(
                color: sproutLight.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(1),
              ),
            ),
            const SizedBox(width: 6),
            const Text(
              '一切皆可译',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: sproutDark,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              width: 16,
              height: 2,
              decoration: BoxDecoration(
                color: sproutLight.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(1),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ── 中心 Hub (SVG logo + 收缩时旋转) ─────────────────
  Widget _buildCenterHub(QThemeData theme) {
    return GestureDetector(
      onTap: _onHubTap,
      child: AnimatedBuilder(
        animation: _animController,
        builder: (context, child) {
          final t = _animController.value;
          if (!_isInteraction || t == 0.0) return child!;

          // 收缩阶段: 旋转 0→180°, 缩放 1.0→0.8
          // 发散阶段: 旋转 180→360°, 缩放 0.8→1.0
          final rotation = math.pi * 2 * t;
          final scale = 1.0 - 0.2 * math.sin(t * math.pi);
          return Transform.rotate(
            angle: rotation,
            child: Transform.scale(scale: scale, child: child),
          );
        },
        child: Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              colors: [Color(0xFF4CAF50), Color(0xFF2E7D32)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF2E7D32).withValues(alpha: 0.20),
                blurRadius: 20,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Center(
            child: CustomPaint(
              painter: const TranslateLogoPainter(),
              size: const Size(48, 48),
            ),
          ),
        ),
      ),
    );
  }

  // ── 环绕功能球 ────────────────────────────────────────
  Widget _buildOrb(
    BuildContext context,
    _FeatureInfo feature,
    QThemeData theme,
    int index,
    double angle,
    double radius,
  ) {
    // 交错延迟
    final collapseStart = index * 0.035;
    final collapseEnd = collapseStart + 0.35;
    final burstStart = 0.45 + index * 0.02;
    final burstEnd = burstStart + 0.40;

    return AnimatedBuilder(
      animation: _animController,
      builder: (context, child) {
        final t = _animController.value;
        if (t == 0.0) return child!;

        double scale;
        double opacity;
        Offset offset;

        if (t < 0.45) {
          // 收缩阶段: 向中心飞入 + 缩小 + 淡出
          final p = ((t - collapseStart) / (collapseEnd - collapseStart))
              .clamp(0.0, 1.0);
          final eased = Curves.easeIn.transform(p);
          scale = 1.0 - 0.85 * eased;
          opacity = 1.0 - eased;
          offset = Offset(
            -math.cos(angle) * radius * eased,
            -math.sin(angle) * radius * eased,
          );
        } else {
          // 发散阶段: 从中心弹出 + 放大 + 淡入
          final p = ((t - burstStart) / (burstEnd - burstStart))
              .clamp(0.0, 1.0);
          final eased = Curves.easeOutBack.transform(p);
          scale = 0.2 + 0.8 * eased;
          opacity = eased.clamp(0.0, 1.0);
          offset = Offset.zero;
        }

        return Transform.translate(
          offset: offset,
          child: Transform.scale(
            scale: scale,
            child: Opacity(opacity: opacity, child: child),
          ),
        );
      },
      child: GestureDetector(
        onTap: () => _navigateToFeature(context, feature.route),
        child: SizedBox(
          width: 68,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: theme.cardColor,
                  border: Border.all(
                    color: feature.color.withValues(alpha: 0.22),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: feature.color.withValues(alpha: 0.06),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Icon(feature.icon, color: feature.color, size: 24),
              ),
              const SizedBox(height: 5),
              Text(
                feature.title,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  color: theme.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── 底部历史按钮 ──────────────────────────────────────
  Widget _buildHistoryButton(BuildContext context, QThemeData theme) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const HistoryScreen()),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: theme.textHint.withValues(alpha: 0.1)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.history, size: 18, color: theme.textSecondary),
            const SizedBox(width: 6),
            Text(
              '转换历史',
              style: QTextStyles.labelMedium.copyWith(
                color: theme.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 2),
            Icon(Icons.chevron_right, size: 16, color: theme.textHint),
          ],
        ),
      ),
    );
  }

  void _navigateToFeature(BuildContext context, String route) {
    Widget page;
    switch (route) {
      case 'unit':
        page = const UnitScreen();
        break;
      case 'encode':
        page = const EncodeScreen();
        break;
      case 'color':
        page = const ColorScreen();
        break;
      case 'pinyin':
        page = const PinyinScreen();
        break;
      case 'markdown':
        page = const MarkdownScreen();
        break;
      case 'chinese':
        page = const ChineseScreen();
        break;
      case 'term':
        page = const TermScreen();
        break;
      case 'classical':
        page = const ClassicalScreen();
        break;
      default:
        return;
    }
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }
}

/// 对话气泡 logo 画笔 (对应 HTML 中的 SVG)
class TranslateLogoPainter extends CustomPainter {
  const TranslateLogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 48.0;

    // 左侧对话气泡 (源语言)
    final leftPath = ui.Path()
      ..moveTo(6 * s, 10 * s)
      ..cubicTo(6 * s, 7.79 * s, 7.79 * s, 6 * s, 10 * s, 6 * s)
      ..lineTo(20 * s, 6 * s)
      ..cubicTo(22.21 * s, 6 * s, 24 * s, 7.79 * s, 24 * s, 10 * s)
      ..lineTo(24 * s, 18 * s)
      ..cubicTo(24 * s, 20.21 * s, 22.21 * s, 22 * s, 20 * s, 22 * s)
      ..lineTo(14 * s, 22 * s)
      ..lineTo(8 * s, 26 * s)
      ..lineTo(8 * s, 22 * s)
      ..cubicTo(6.89 * s, 22 * s, 6 * s, 21.1 * s, 6 * s, 20 * s)
      ..lineTo(6 * s, 10 * s)
      ..close();

    // 右侧对话气泡 (目标语言)
    final rightPath = ui.Path()
      ..moveTo(42 * s, 22 * s)
      ..cubicTo(42 * s, 19.79 * s, 40.21 * s, 18 * s, 38 * s, 18 * s)
      ..lineTo(28 * s, 18 * s)
      ..cubicTo(25.79 * s, 18 * s, 24 * s, 19.79 * s, 24 * s, 22 * s)
      ..lineTo(24 * s, 30 * s)
      ..cubicTo(24 * s, 32.21 * s, 25.79 * s, 34 * s, 28 * s, 34 * s)
      ..lineTo(34 * s, 34 * s)
      ..lineTo(40 * s, 38 * s)
      ..lineTo(40 * s, 34 * s)
      ..cubicTo(41.11 * s, 34 * s, 42 * s, 33.1 * s, 42 * s, 32 * s)
      ..lineTo(42 * s, 22 * s)
      ..close();

    canvas.drawPath(
      leftPath,
      Paint()..color = Colors.white.withValues(alpha: 0.95),
    );
    canvas.drawPath(
      rightPath,
      Paint()..color = Colors.white.withValues(alpha: 0.80),
    );

    // 双向箭头
    final arrowPaint = Paint()
      ..color = const Color(0xFF2E7D32)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2 * s
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // 上箭头 (→)
    canvas.drawLine(Offset(19 * s, 14 * s), Offset(29 * s, 14 * s), arrowPaint);
    canvas.drawLine(Offset(26 * s, 11 * s), Offset(29 * s, 14 * s), arrowPaint);
    canvas.drawLine(Offset(26 * s, 17 * s), Offset(29 * s, 14 * s), arrowPaint);

    // 下箭头 (←)
    canvas.drawLine(Offset(29 * s, 28 * s), Offset(19 * s, 28 * s), arrowPaint);
    canvas.drawLine(Offset(22 * s, 25 * s), Offset(19 * s, 28 * s), arrowPaint);
    canvas.drawLine(Offset(22 * s, 31 * s), Offset(19 * s, 28 * s), arrowPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _FeatureInfo {
  final String route;
  final String title;
  final IconData icon;
  final Color color;
  const _FeatureInfo(this.route, this.title, this.icon, this.color);
}

/// 翻译能力处理器
class TranslateCapability extends CapabilityHandler {
  final TranslateState state;
  TranslateCapability(this.state);

  @override
  String get app => 'translate';
  @override
  CapabilityIdentifier get identifier => CapabilityIdentifier(
    app: 'translate',
    action: 'history',
    description: '获取翻译历史',
  );
  @override
  String get description => '获取翻译历史记录';

  @override
  Future<CapabilityResult> handle(Map<String, dynamic> params) async {
    final count = params['count'] as int? ?? 10;
    final records = state.history
        .take(count)
        .map(
          (r) => {
            'id': r.id,
            'tool': r.tool.label,
            'input': r.input,
            'output': r.output,
            'timestamp': r.timestamp.toIso8601String(),
          },
        )
        .toList();

    return CapabilityResult.success({
      'records': records,
      'total': state.history.length,
      'message': '共 ${state.history.length} 条记录',
    });
  }
}
