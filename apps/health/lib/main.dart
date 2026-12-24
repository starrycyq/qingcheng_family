import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import 'package:storage/storage.dart';
import 'state/health_state.dart';
import 'screens/today_screen.dart';
import 'screens/plan_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/permissions_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 只留 storage init（最简）
  try {
    await QingChengStorage.instance.init();
  } catch (e) {
    debugPrint('[health] Storage 初始化失败: $e');
  }
  QingChengStorage.instance.setCurrentAppId('com.qingcheng.health');

  final healthState = HealthState();
  try {
    await healthState.init();
  } catch (e) {
    debugPrint('[health] State 初始化失败: $e');
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => QThemeProvider(initialTheme: 'sprout')),
        ChangeNotifierProvider.value(value: healthState),
      ],
      child: const QingChengHealthApp(),
    ),
  );
}

class QingChengHealthApp extends StatelessWidget {
  const QingChengHealthApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<QThemeProvider>();
    return MaterialApp(
      title: '健康',
      debugShowCheckedModeBanner: false,
      theme: themeProvider.materialTheme,
      home: QBaseAppMainScreen(
        screens: const [TodayScreen(), PlanScreen(), ProfileScreen()],
        navItems: const [
          QNavItem(label: '今日', icon: Icons.today_outlined, activeIcon: Icons.today),
          QNavItem(label: '计划', icon: Icons.event_outlined, activeIcon: Icons.event),
          QNavItem(label: '我的', icon: Icons.person_outline, activeIcon: Icons.person),
        ],
      ),
    );
  }
}
