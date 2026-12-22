import 'package:flutter/material.dart';
import 'package:design/design.dart';

/// 手机体检页面 - 扫描检测手机健康状态
class CheckupScreen extends StatefulWidget {
  const CheckupScreen({super.key});
  @override
  State<CheckupScreen> createState() => _CheckupScreenState();
}

class _CheckupScreenState extends State<CheckupScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scanAnim;
  bool _isScanning = false;
  bool _scanComplete = false;

  /// 检测结果
  final List<_IssueItem> _issues = [];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );
    _scanAnim = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  Future<void> _startScan() async {
    setState(() {
      _isScanning = true;
      _scanComplete = false;
      _issues.clear();
    });
    _controller.reset();
    _controller.forward();

    // 模拟扫描过程
    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    setState(
      () => _issues.add(
        _IssueItem(
          icon: Icons.security,
          title: '权限检查',
          desc: '检测到3个应用权限过多',
          status: _IssueStatus.warning,
        ),
      ),
    );

    await Future.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    setState(
      () => _issues.add(
        _IssueItem(
          icon: Icons.storage,
          title: '存储空间',
          desc: '存储使用率71%，建议清理',
          status: _IssueStatus.warning,
        ),
      ),
    );

    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    setState(
      () => _issues.add(
        _IssueItem(
          icon: Icons.memory,
          title: '内存状态',
          desc: '内存使用正常',
          status: _IssueStatus.ok,
        ),
      ),
    );

    await Future.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;
    setState(() {
      _isScanning = false;
      _scanComplete = true;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _buildHeader(theme)),
          // 扫描动画区域
          SliverToBoxAdapter(child: _buildScanArea(theme)),
          // 检测结果
          if (_issues.isNotEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                child: Text(
                  '检测结果',
                  style: QTextStyles.titleMedium.copyWith(
                    color: theme.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ..._issues.map(
            (issue) => SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _buildIssueCard(issue, theme),
              ),
            ),
          ),
          if (_scanComplete)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF10B981),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    icon: const Icon(Icons.auto_fix_high),
                    label: const Text(
                      '一键优化',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
      floatingActionButton: !_isScanning && !_scanComplete
          ? FloatingActionButton.extended(
              onPressed: _startScan,
              backgroundColor: const Color(0xFF00BCD4),
              foregroundColor: Colors.white,
              icon: const Icon(Icons.scanner),
              label: const Text('开始体检'),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            )
          : null,
    );
  }

  Widget _buildHeader(QThemeData theme) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [const Color(0xFF10B981), const Color(0xFF059669)],
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(20, 60, 20, 28),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.health_and_safety,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '手机体检',
                      style: QTextStyles.headlineMedium.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '一键检测手机健康状态',
                      style: QTextStyles.bodyMedium.copyWith(
                        color: Colors.white.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildScanArea(QThemeData theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(top: 40, bottom: 20),
        child: AnimatedBuilder(
          animation: _scanAnim,
          builder: (context, child) {
            final progress = _scanAnim.value;
            return SizedBox(
              width: 200,
              height: 200,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // 外圈旋转
                  Transform.rotate(
                    angle: progress * 6.28 * 2,
                    child: Container(
                      width: 180,
                      height: 180,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(
                            0xFF10B981,
                          ).withValues(alpha: 0.2 + progress * 0.5),
                          width: 3,
                        ),
                      ),
                    ),
                  ),
                  // 内圈进度
                  Container(
                    width: 150,
                    height: 150,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFF10B981).withValues(alpha: 0.1),
                        width: 2,
                      ),
                    ),
                  ),
                  // 扫描图标
                  ScaleTransition(
                    scale: Tween<double>(begin: 0.85, end: 1.05).animate(
                      CurvedAnimation(
                        parent: _controller,
                        curve: Curves.easeInOutSine,
                      ),
                    ),
                    child: Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          colors: [
                            const Color(0xFF10B981).withValues(alpha: 0.15),
                            const Color(0xFF10B981).withValues(alpha: 0.05),
                          ],
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _isScanning
                            ? Icons.scanner
                            : (_scanComplete
                                  ? Icons.check_circle_outline
                                  : Icons.health_and_safety_outlined),
                        size: 48,
                        color: _isScanning || _scanComplete
                            ? const Color(0xFF10B981)
                            : theme.textHint.withValues(alpha: 0.5),
                      ),
                    ),
                  ),
                  // 进度文字
                  Positioned(
                    bottom: -10,
                    child: Text(
                      _isScanning
                          ? '${(progress * 100).toInt()}%'
                          : (_scanComplete ? '完成' : '待检测'),
                      style: QTextStyles.titleMedium.copyWith(
                        color: theme.textSecondary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildIssueCard(_IssueItem issue, QThemeData theme) {
    final (iconColor, bgColor) = switch (issue.status) {
      _IssueStatus.ok => (const Color(0xFF10B981), const Color(0xFF10B981)),
      _IssueStatus.warning => (
        const Color(0xFFF59E0B),
        const Color(0xFFF59E0B),
      ),
      _IssueStatus.error => (const Color(0xFFEF4444), const Color(0xFFEF4444)),
    };
    final statusLabel = switch (issue.status) {
      _IssueStatus.ok => '正常',
      _IssueStatus.warning => '警告',
      _IssueStatus.error => '异常',
    };

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(14),
        boxShadow: theme.shadows,
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Center(child: Icon(issue.icon, color: iconColor, size: 22)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  issue.title,
                  style: QTextStyles.bodyLarge.copyWith(
                    color: theme.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  issue.desc,
                  style: QTextStyles.bodySmall.copyWith(
                    color: theme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: bgColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              statusLabel,
              style: TextStyle(
                fontSize: 11,
                color: iconColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

enum _IssueStatus { ok, warning, error }

class _IssueItem {
  const _IssueItem({
    required this.icon,
    required this.title,
    required this.desc,
    required this.status,
  });
  final IconData icon;
  final String title;
  final String desc;
  final _IssueStatus status;
}
