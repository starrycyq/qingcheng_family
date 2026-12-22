import 'package:flutter/material.dart';
import '../core/core.dart';
import '../manager/q_theme_provider.dart';

/// 清诚底部导航栏
///
/// 统一选中态：图标底色填充主题色、文字同步变色
class QBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<QNavItem> items;

  const QBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);

    return Container(
      decoration: BoxDecoration(
        color: theme.surfaceColor,
        boxShadow: [
          BoxShadow(
            color: QColors.nearBlack.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: items.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;
              final isSelected = index == currentIndex;

              return Expanded(
                child: GestureDetector(
                  onTap: () => onTap(index),
                  behavior: HitTestBehavior.opaque,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // 选中态：图标底色填充主题色
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          // 选中时使用主题色底色填充
                          color: isSelected ? theme.primaryColor : null,
                          borderRadius: QRadii.smRadius,
                        ),
                        child: Icon(
                          isSelected ? item.activeIcon : item.icon,
                          size: 22,
                          color: isSelected
                              ? QColors
                                    .pureWhite // 选中时图标白色
                              : theme.textHint,
                        ),
                      ),
                      const SizedBox(height: 4),
                      // 选中态：文字同步变色为主题色
                      Text(
                        item.label,
                        style: QTextStyles.labelSmall.copyWith(
                          color: isSelected
                              ? theme
                                    .primaryColor // 选中时文字主题色
                              : theme.textHint,
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

/// 导航项
class QNavItem {
  final String label;
  final IconData icon;
  final IconData activeIcon;

  const QNavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });
}

/// 清诚顶部导航栏
class QAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String? subtitle;
  final List<Widget>? actions;
  final Widget? leading;
  final bool showBack;
  final VoidCallback? onBack;
  final bool isTransparent;

  const QAppBar({
    super.key,
    required this.title,
    this.subtitle,
    this.actions,
    this.leading,
    this.showBack = true,
    this.onBack,
    this.isTransparent = false,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);

    return AppBar(
      backgroundColor: isTransparent
          ? Colors.transparent
          : theme.backgroundColor,
      elevation: 0,
      scrolledUnderElevation: 0,
      leading:
          leading ??
          (showBack
              ? IconButton(
                  icon: Icon(
                    Icons.arrow_back_ios_new,
                    color: theme.textPrimary,
                    size: 20,
                  ),
                  onPressed: onBack ?? () => Navigator.maybePop(context),
                )
              : null),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: QTextStyles.titleLarge.copyWith(color: theme.textPrimary),
          ),
          if (subtitle != null)
            Text(
              subtitle!,
              style: QTextStyles.bodySmall.copyWith(color: theme.textSecondary),
            ),
        ],
      ),
      actions: actions,
      centerTitle: false,
    );
  }
}

/// 清诚Tab栏
///
/// 统一选中态：底色填充暖黄色
class QTabBar extends StatelessWidget {
  final List<QTab> tabs;
  final int currentIndex;
  final ValueChanged<int> onTap;

  const QTabBar({
    super.key,
    required this.tabs,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);

    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: theme.surfaceColor,
        borderRadius: theme.borderRadius,
      ),
      child: Row(
        children: tabs.asMap().entries.map((entry) {
          final index = entry.key;
          final tab = entry.value;
          final isSelected = index == currentIndex;

          return Expanded(
            child: GestureDetector(
              onTap: () => onTap(index),
              behavior: HitTestBehavior.opaque,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  // 选中时使用暖黄色底色填充
                  color: isSelected ? QColors.warmYellow : null,
                  borderRadius: QRadii.smRadius,
                ),
                alignment: Alignment.center,
                child: Text(
                  tab.label,
                  style: QTextStyles.labelMedium.copyWith(
                    color: isSelected ? QColors.pureWhite : theme.textSecondary,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

/// Tab项
class QTab {
  final String label;
  const QTab({required this.label});
}
