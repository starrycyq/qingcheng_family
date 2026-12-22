import 'package:flutter/material.dart';
import 'q_navigation.dart';

/// 清诚应用主屏幕配置
class QingChengMainScreenConfig {
  const QingChengMainScreenConfig({
    required this.screens,
    required this.navItems,
    this.initialIndex = 0,
  });

  final List<Widget> screens;
  final List<QNavItem> navItems;
  final int initialIndex;
}

/// 清诚应用主屏幕
///
/// 统一处理：
/// - IndexedStack页面切换
/// - QBottomNav底部导航
class QingChengMainScreen extends StatefulWidget {
  const QingChengMainScreen({super.key, required this.config});

  final QingChengMainScreenConfig config;

  @override
  State<QingChengMainScreen> createState() => _QingChengMainScreenState();
}

class _QingChengMainScreenState extends State<QingChengMainScreen> {
  late int _currentIndex = widget.config.initialIndex;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: widget.config.screens),
      bottomNavigationBar: QBottomNav(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        items: widget.config.navItems,
      ),
    );
  }
}
