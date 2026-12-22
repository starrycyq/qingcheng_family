import 'package:flutter/material.dart';
import 'package:ipc/ipc.dart';

import '../core/core.dart';
import '../manager/q_theme_provider.dart';
import '../theme/theme.dart';
import 'q_buttons.dart';

/// 悬浮球组件
///
/// 当检测到大脑应用安装后，各应用在页面右下角显示此悬浮球。
/// 通过 IpcDiscovery.isInstalled 检测大脑应用。
/// 点击后展开为快捷操作面板，可跳转到专属页面或快速执行能力。
///
/// ```dart
/// QBrainFloating(
///   appId: 'health',
///   appName: '健康助手',
///   onOpenBrainPage: () => setState(() => _showBrainPage = true),
///   actions: [
///     QBrainFloatingAction(icon: Icons.water_drop, label: '记录饮水', onTap: () => recordWater()),
///   ],
/// )
/// ```
class QBrainFloating extends StatefulWidget {
  const QBrainFloating({
    super.key,
    required this.appId,
    required this.appName,
    required this.onOpenBrainPage,
    this.actions = const [],
  });

  /// 当前应用ID
  final String appId;

  /// 当前应用名称（显示在展开面板标题）
  final String appName;

  /// 打开专属页面的回调
  final VoidCallback onOpenBrainPage;

  /// 快捷操作列表
  final List<QBrainFloatingAction> actions;

  @override
  State<QBrainFloating> createState() => _QBrainFloatingState();
}

class _QBrainFloatingState extends State<QBrainFloating>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _panelAnimation;
  bool _isExpanded = false;
  bool _isVisible = false; // 默认不可见，等检测完成

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.9,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
    _panelAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    _checkBrainApp();
  }

  /// 检测大脑应用是否已安装
  Future<void> _checkBrainApp() async {
    try {
      final discovery = IpcDiscovery(appId: widget.appId);
      final installed = await discovery.isInstalled('brain');
      if (mounted && installed) {
        setState(() => _isVisible = true);
      }
    } catch (_) {
      // 检测失败时不显示悬浮球
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() => _isExpanded = !_isExpanded);
    if (_isExpanded) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isVisible) return const SizedBox.shrink();

    final theme = QThemeProvider.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        // 展开面板
        if (_isExpanded) _buildPanel(theme),
        // 悬浮球按钮
        _buildBall(theme),
      ],
    );
  }

  Widget _buildBall(QThemeData theme) {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: GestureDetector(
        onTap: _toggle,
        onLongPress: () {
          widget.onOpenBrainPage();
          _toggle();
        },
        child: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            gradient: theme.gradient,
            shape: BoxShape.circle,
            boxShadow: QShadows.lg,
          ),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: _isExpanded
                ? Icon(
                    Icons.close,
                    color: QColors.pureWhite,
                    key: const ValueKey('close'),
                  )
                : Icon(
                    Icons.psychology,
                    color: QColors.pureWhite,
                    key: const ValueKey('brain'),
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildPanel(QThemeData theme) {
    return FadeTransition(
      opacity: _panelAnimation,
      child: ScaleTransition(
        scale: _panelAnimation,
        alignment: Alignment.bottomRight,
        child: Container(
          width: 240,
          margin: EdgeInsets.only(bottom: QSpacing.sm),
          padding: EdgeInsets.all(QSpacing.md),
          decoration: BoxDecoration(
            color: theme.surfaceColor,
            borderRadius: QRadii.lgRadius,
            boxShadow: QShadows.xl,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 标题
              Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      gradient: theme.gradient,
                      borderRadius: QRadii.xsRadius,
                    ),
                    child: Icon(
                      Icons.psychology,
                      size: 16,
                      color: QColors.pureWhite,
                    ),
                  ),
                  SizedBox(width: QSpacing.sm),
                  Expanded(
                    child: Text(
                      widget.appName,
                      style: QTextStyles.titleMedium.copyWith(
                        color: theme.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: QSpacing.md),

              // 打开专属页面按钮
              SizedBox(
                width: double.infinity,
                child: QGradientButton(
                  label: '打开AI助手',
                  onPressed: () {
                    widget.onOpenBrainPage();
                    _toggle();
                  },
                ),
              ),

              // 快捷操作
              if (widget.actions.isNotEmpty) ...[
                SizedBox(height: QSpacing.sm),
                Divider(color: theme.textHint.withValues(alpha: 0.2)),
                SizedBox(height: QSpacing.xs),
                ...widget.actions.map(
                  (action) => _buildActionItem(action, theme),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionItem(QBrainFloatingAction action, QThemeData theme) {
    return InkWell(
      onTap: () {
        action.onTap();
        _toggle();
      },
      borderRadius: QRadii.smRadius,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: QSpacing.xs),
        child: Row(
          children: [
            Icon(action.icon, size: 18, color: theme.primaryColor),
            SizedBox(width: QSpacing.sm),
            Text(
              action.label,
              style: QTextStyles.bodySmall.copyWith(color: theme.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

/// 悬浮球快捷操作
class QBrainFloatingAction {
  const QBrainFloatingAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
}
