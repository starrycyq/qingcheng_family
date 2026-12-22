import 'package:flutter/material.dart';
import 'q_navigation.dart';

/// 应用主屏幕模板
///
/// 提供简洁的主屏幕封装，包含：
/// - IndexedStack 页面切换（保持页面状态）
/// - QBottomNav 底部导航栏
/// - 可选的标题
///
/// 使用示例：
/// ```dart
/// QBaseAppMainScreen(
///   screens: [HomePage(), MessagePage(), ProfilePage()],
///   navItems: [
///     QNavItem(label: '首页', icon: Icons.home_outlined, activeIcon: Icons.home),
///     QNavItem(label: '消息', icon: Icons.message_outlined, activeIcon: Icons.message),
///     QNavItem(label: '我的', icon: Icons.person_outline, activeIcon: Icons.person),
///   ],
///   title: '清诚家庭',
/// )
/// ```
class QBaseAppMainScreen extends StatefulWidget {
  const QBaseAppMainScreen({
    super.key,
    required this.screens,
    required this.navItems,
    this.title,
    this.initialIndex = 0,
  });

  /// 页面列表
  final List<Widget> screens;

  /// 底部导航项
  final List<QNavItem> navItems;

  /// 应用标题（可选）
  final String? title;

  /// 初始页面索引
  final int initialIndex;

  @override
  State<QBaseAppMainScreen> createState() => _QBaseAppMainScreenState();
}

class _QBaseAppMainScreenState extends State<QBaseAppMainScreen> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  void _onNavTap(int index) {
    if (index != _currentIndex) {
      setState(() {
        _currentIndex = index;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: widget.title != null
          ? AppBar(
              title: Text(widget.title!),
              centerTitle: true,
            )
          : null,
      body: IndexedStack(
        index: _currentIndex,
        children: widget.screens,
      ),
      bottomNavigationBar: QBottomNav(
        currentIndex: _currentIndex,
        onTap: _onNavTap,
        items: widget.navItems,
      ),
    );
  }
}