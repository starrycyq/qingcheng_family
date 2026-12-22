import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import '../../config/app_config.dart';
import '../../core/core.dart';
import '../settings/settings_screen.dart';
import '../news/news_screen.dart' as news;

/// 首页 - 品牌英雄区 + 功能入口（家族新设计系统 · 火焰橙红）
class HomeScreen extends StatelessWidget {
  final Function(String)? onThemeChanged;

  const HomeScreen({super.key, this.onThemeChanged});

  @override
  Widget build(BuildContext context) {
    return Consumer<QThemeProvider>(
      builder: (context, themeProvider, child) {
        final theme = themeProvider.currentTheme;

        return Scaffold(
          backgroundColor: theme.backgroundColor,
          body: SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.fromLTRB(
                QSpacing.md,
                QSpacing.lg,
                QSpacing.md,
                96 + MediaQuery.of(context).padding.bottom,
              ),
              child: Column(
                children: [
                  _buildHero(theme),
                  _buildTitleBlock(theme),
                  _buildSlogan(theme),
                  const SizedBox(height: QSpacing.xl),
                  _buildFeatures(context, theme),
                ],
              ),
            ),
          ),
          bottomNavigationBar: _buildActionBar(context, theme, themeProvider),
        );
      },
    );
  }

  /// 品牌英雄区：96px 渐变 logo + tagline 胶囊
  Widget _buildHero(QThemeData theme) {
    return Column(
      children: [
        Container(
          width: 96,
          height: 96,
          decoration: BoxDecoration(
            gradient: theme.gradient,
            borderRadius: BorderRadius.circular(QRadii.lg),
            boxShadow: QShadows.warmLg,
          ),
          child: Center(
            child: Text(
              'AI',
              style: TextStyle(
                color: theme.surfaceColor,
                fontSize: 40,
                fontWeight: FontWeight.w800,
                letterSpacing: 1,
                height: 1,
              ),
            ),
          ),
        ),
        const SizedBox(height: QSpacing.md),
        Container(
          height: 32,
          padding: const EdgeInsets.symmetric(horizontal: QSpacing.sm),
          decoration: BoxDecoration(
            color: theme.primaryColor.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(QRadii.full),
          ),
          child: Center(
            child: Text(
              '用轻松的方式，说真话',
              style: TextStyle(
                color: theme.primaryColor,
                fontSize: 13,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.3,
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// 应用标题块
  Widget _buildTitleBlock(QThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: QSpacing.sm),
      child: Column(
        children: [
          Text(
            AppConfig.appName,
            style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.w800,
              letterSpacing: 2,
              height: 1.2,
              color: theme.textPrimary,
            ),
          ),
          const SizedBox(height: QSpacing.xs),
          Text(
            AppConfig.subtitle,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              letterSpacing: 1,
              height: 1.5,
              color: theme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  /// 标语卡：白卡 + 左侧 3px 主色边框
  Widget _buildSlogan(QThemeData theme) {
    return Container(
      margin: const EdgeInsets.only(top: QSpacing.lg),
      width: double.infinity,
      padding: const EdgeInsets.all(QSpacing.lg - 4),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(QRadii.lg),
        boxShadow: QShadows.warmMd,
        border: Border(
          left: BorderSide(color: theme.primaryColor, width: 3),
        ),
      ),
      child: Text(
        AppConfig.sloganShort,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          height: 1.8,
          color: theme.textSecondary,
        ),
      ),
    );
  }

  /// 功能入口卡组
  Widget _buildFeatures(BuildContext context, QThemeData theme) {
    return Column(
      children: [
        _buildFeatureCard(
          context,
          theme,
          icon: AppIcons.chatBubble,
          title: '吐槽工具',
          subtitle: '11种吐槽模式，用轻松的方式说真话',
          onTap: () => Navigator.pushNamed(context, '/roast_tools'),
        ),
        const SizedBox(height: QSpacing.sm),
        _buildFeatureCard(
          context,
          theme,
          icon: AppIcons.knowledge,
          title: 'AI科普',
          subtitle: '技术祛魅，让AI没那么神秘',
          onTap: () => Navigator.pushNamed(context, '/knowledge_library'),
        ),
        const SizedBox(height: QSpacing.sm),
        _buildFeatureCard(
          context,
          theme,
          icon: AppIcons.news,
          title: '今日热点',
          subtitle: '看看今天的世界又整了什么活',
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const news.NewsScreen()),
          ),
        ),
      ],
    );
  }

  Widget _buildFeatureCard(
    BuildContext context,
    QThemeData theme, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Material(
      color: theme.cardColor,
      borderRadius: BorderRadius.circular(QRadii.lg),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(QRadii.lg),
        child: Container(
          padding: const EdgeInsets.all(QSpacing.md),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(QRadii.lg),
            boxShadow: QShadows.warmSm,
          ),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: theme.primaryColor.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: theme.primaryColor, size: 24),
              ),
              const SizedBox(width: QSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        height: 1.3,
                        color: theme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w400,
                        height: 1.45,
                        color: theme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                AppIcons.arrowForward,
                size: 20,
                color: theme.primaryColor.withValues(alpha: 0.30),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 底部操作栏：主题 / 吐槽 · 版本号 · 设置
  Widget _buildActionBar(
    BuildContext context,
    QThemeData theme,
    QThemeProvider themeProvider,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        border: Border(top: BorderSide(color: theme.textHint.withValues(alpha: 0.15))),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: [
              _buildActionButton(
                theme,
                icon: AppIcons.theme,
                label: '主题',
                onTap: () => _showThemePicker(context, theme, themeProvider),
              ),
              _buildActionButton(
                theme,
                icon: AppIcons.chat,
                label: '吐槽',
                onTap: () => Navigator.pushNamed(context, '/roast_tools'),
              ),
              const Spacer(),
              Container(
                height: 22,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: theme.textHint.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(QRadii.full),
                ),
                child: Center(
                  child: Text(
                    'v${AppConfig.version}',
                    style: TextStyle(
                      color: theme.textSecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
              ),
              const Spacer(),
              _buildActionButton(
                theme,
                icon: AppIcons.settings,
                label: '设置',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SettingsScreen()),
                ),
              ),
              // 占位保持对称
              const SizedBox(width: 48),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton(
    QThemeData theme, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(QRadii.sm),
        child: SizedBox(
          width: 56,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 22, color: theme.textPrimary),
                const SizedBox(height: 3),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    height: 1.2,
                    color: theme.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showThemePicker(
    BuildContext context,
    QThemeData theme,
    QThemeProvider themeProvider,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.6,
          ),
          decoration: BoxDecoration(
            color: theme.surfaceColor,
            borderRadius: QRadii.bottomSheetRadius(value: 24),
            boxShadow: QShadows.warmFloat,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                margin: const EdgeInsets.only(top: QSpacing.md),
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.textHint.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(QSpacing.xl),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '选择主题风格',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: theme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: QSpacing.sm),
                    Text(
                      '4套品牌主题',
                      style: TextStyle(
                        color: theme.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: QSpacing.xl),
                    Row(
                      children: QThemes.brandThemes
                          .map((t) => _buildThemeItem(
                                context,
                                theme,
                                themeProvider,
                                t,
                              ))
                          .toList(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildThemeItem(
    BuildContext context,
    QThemeData currentTheme,
    QThemeProvider themeProvider,
    QThemeData themeData,
  ) {
    final isSelected = themeData.id == themeProvider.themeId;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          onThemeChanged?.call(themeData.id);
          Navigator.pop(context);
        },
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: QSpacing.xxs),
          padding: const EdgeInsets.symmetric(vertical: QSpacing.xs),
          child: Column(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOutCubic,
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      themeData.primaryColor,
                      themeData.secondaryColor,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: themeData.primaryColor.withValues(
                        alpha: isSelected ? 0.5 : 0.25,
                      ),
                      blurRadius: isSelected ? 16 : 8,
                      offset: Offset(0, isSelected ? 4 : 2),
                    ),
                  ],
                  border: isSelected
                      ? Border.all(color: currentTheme.surfaceColor, width: 3)
                      : null,
                ),
                child: isSelected
                    ? Icon(
                        AppIcons.success,
                        color: currentTheme.surfaceColor,
                        size: 24,
                      )
                    : null,
              ),
              const SizedBox(height: QSpacing.xs),
              Text(
                themeData.name,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                  color: isSelected
                      ? currentTheme.primaryColor
                      : currentTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
