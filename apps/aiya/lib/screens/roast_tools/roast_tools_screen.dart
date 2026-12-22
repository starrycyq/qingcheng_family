import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import '../../prompts/roast_templates.dart';
import '../../core/core.dart';
import '../chat/chat_screen.dart';

/// 吐槽工具页面 - 横向轮播选择吐槽模式（家族新设计系统 · 火焰橙红）
///
/// 对齐设计稿 roast-tools.html：
/// - 页头：返回按钮 + 标题「吐槽工具」+ 副标题「滑动选择，点击开始」
/// - 中央轮播主卡：96px 渐变图标砖 + 工具名 + 描述 + 「开始吐槽」CTA
/// - 导航：上一/下一圆形按钮 + 圆点指示器 + 页码
/// - 底部：全部工具横向芯片（点击跳转）
class RoastToolsScreen extends StatefulWidget {
  const RoastToolsScreen({super.key});

  @override
  State<RoastToolsScreen> createState() => _RoastToolsScreenState();
}

class _RoastToolsScreenState extends State<RoastToolsScreen> {
  late PageController _pageController;
  late FocusNode _focusNode;
  int _currentIndex = 0;
  final List<RoastFeature> _features = RoastTemplates.features.values.toList();

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 0, viewportFraction: 0.86);
    _focusNode = FocusNode();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _previousPage() {
    if (_currentIndex > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _nextPage() {
    if (_currentIndex < _features.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _jumpToPage(int index) {
    if (index == _currentIndex) return;
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _enterChat(RoastFeature feature) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ChatScreen(feature: feature)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<QThemeProvider>(builder: (context, themeProvider, _) {
      final theme = themeProvider.currentTheme;

      return Scaffold(
        backgroundColor: theme.backgroundColor,
        body: SafeArea(
          child: Focus(
            focusNode: _focusNode,
            autofocus: true,
            onKeyEvent: (node, event) {
              if (event is KeyDownEvent) {
                if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
                  _previousPage();
                } else if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
                  _nextPage();
                }
              }
              return KeyEventResult.ignored;
            },
            child: Column(
              children: [
                _buildHeader(theme),
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    onPageChanged: (index) =>
                        setState(() => _currentIndex = index),
                    itemCount: _features.length,
                    itemBuilder: (context, index) =>
                        _buildToolCard(theme, _features[index]),
                  ),
                ),
                _buildNavRow(theme),
                _buildChips(theme),
              ],
            ),
          ),
        ),
      );
    });
  }

  /// 页头：返回按钮 + 标题块
  Widget _buildHeader(QThemeData theme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        QSpacing.md,
        QSpacing.sm,
        QSpacing.md,
        QSpacing.xxs,
      ),
      child: Row(
        children: [
          Material(
            color: theme.cardColor,
            borderRadius: BorderRadius.circular(QRadii.md),
            child: InkWell(
              onTap: () => Navigator.pop(context),
              borderRadius: BorderRadius.circular(QRadii.md),
              child: SizedBox(
                width: 44,
                height: 44,
                child: Icon(
                  AppIcons.back,
                  color: theme.textPrimary,
                  size: 20,
                ),
              ),
            ),
          ),
          const SizedBox(width: QSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '吐槽工具',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    height: 1.2,
                    letterSpacing: -0.3,
                    color: theme.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '滑动选择，点击开始',
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.4,
                    color: theme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 中央轮播主卡：渐变图标砖 + 工具名 + 描述 + CTA
  Widget _buildToolCard(QThemeData theme, RoastFeature feature) {
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: QSpacing.xs,
        vertical: QSpacing.lg,
      ),
      child: Material(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(QRadii.lg),
        child: InkWell(
          onTap: () => _enterChat(feature),
          borderRadius: BorderRadius.circular(QRadii.lg),
          child: Container(
            padding: const EdgeInsets.all(QSpacing.xl),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(QRadii.lg),
              boxShadow: QShadows.warmLg,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // 96px 渐变图标砖（primary → secondary）
                Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    gradient: theme.gradient,
                    borderRadius: BorderRadius.circular(QRadii.lg),
                    boxShadow: QShadows.warmMd,
                  ),
                  child: Icon(
                    feature.iconData,
                    size: 48,
                    color: theme.surfaceColor,
                  ),
                ),
                const SizedBox(height: QSpacing.lg),
                Text(
                  feature.name,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    height: 1.2,
                    letterSpacing: -0.3,
                    color: theme.textPrimary,
                  ),
                ),
                const SizedBox(height: QSpacing.sm),
                Text(
                  feature.description,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    height: 1.6,
                    color: theme.textSecondary,
                  ),
                ),
                const SizedBox(height: QSpacing.xl),
                // 「开始吐槽」CTA（渐变全宽按钮）
                Container(
                  width: double.infinity,
                  height: 52,
                  decoration: BoxDecoration(
                    gradient: theme.gradient,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '开始吐槽',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.3,
                          color: theme.surfaceColor,
                        ),
                      ),
                      const SizedBox(width: QSpacing.xs),
                      Icon(
                        AppIcons.arrowForward,
                        size: 18,
                        color: theme.surfaceColor,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// 导航行：上一/下一按钮 + 圆点 + 页码
  Widget _buildNavRow(QThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: QSpacing.md),
      child: Row(
        children: [
          _buildNavButton(theme, AppIcons.arrowBack, _previousPage),
          Expanded(
            child: Column(
              children: [
                _buildDots(theme),
                const SizedBox(height: QSpacing.xs),
                Text(
                  '${_currentIndex + 1} / ${_features.length}',
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.4,
                    color: theme.textSecondary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          _buildNavButton(theme, AppIcons.arrowForward, _nextPage),
        ],
      ),
    );
  }

  Widget _buildNavButton(
    QThemeData theme,
    IconData icon,
    VoidCallback onTap,
  ) {
    return Material(
      color: theme.cardColor,
      borderRadius: BorderRadius.circular(QRadii.full),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(QRadii.full),
        child: Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(QRadii.full),
            boxShadow: QShadows.warmSm,
          ),
          child: Icon(icon, color: theme.textPrimary, size: 24),
        ),
      ),
    );
  }

  /// 圆点指示器：当前 24px 宽，其余 8px
  Widget _buildDots(QThemeData theme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(_features.length, (index) {
        final active = _currentIndex == index;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          margin: const EdgeInsets.symmetric(horizontal: 2),
          width: active ? 24 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: active
                ? theme.primaryColor
                : theme.textHint.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(QRadii.full),
          ),
        );
      }),
    );
  }

  /// 底部全部工具芯片：横向滚动，点击跳转对应页
  Widget _buildChips(QThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            QSpacing.md,
            QSpacing.lg,
            QSpacing.md,
            QSpacing.xs,
          ),
          child: Text(
            '全部工具',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.2,
              color: theme.textHint,
            ),
          ),
        ),
        SizedBox(
          height: 40,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(
              horizontal: QSpacing.md,
              vertical: QSpacing.xxs,
            ),
            itemCount: _features.length,
            separatorBuilder: (_, __) => const SizedBox(width: QSpacing.sm),
            itemBuilder: (context, index) {
              final feature = _features[index];
              final active = _currentIndex == index;
              return Material(
                color: active
                    ? theme.primaryColor.withValues(alpha: 0.10)
                    : theme.textHint.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(QRadii.full),
                child: InkWell(
                  onTap: () => _jumpToPage(index),
                  borderRadius: BorderRadius.circular(QRadii.full),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: QSpacing.sm,
                    ),
                    child: Center(
                      child: Text(
                        feature.name,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: active
                              ? theme.primaryColor
                              : theme.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: QSpacing.lg),
      ],
    );
  }
}
