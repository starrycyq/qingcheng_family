import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import 'package:capability/capability.dart';
import 'package:storage/storage.dart';
import 'package:ipc/ipc.dart';
import 'package:native/native.dart';
import 'dart:io' show Platform;

// Screens
import 'screens/splash_screen.dart';
import 'screens/shortcuts_screen.dart';
import 'screens/discover_screen.dart';
import 'screens/system_screen.dart';
import 'screens/apps_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await QingChengStorage.instance.init();
  QingChengStorage.instance.setCurrentAppId('com.qingcheng.myphone');

  CapabilityRegistry.instance.register(MyphoneShortcutCapability());
  CapabilityRegistry.instance.register(MyphoneSystemCapability());

  // 注册到家族生态
  try {
    final discovery = IpcDiscovery(appId: 'myphone', packageName: 'com.qingcheng.myphone');
    await discovery.register(
      FamilyAppInfo(
        appId: 'myphone',
        packageName: 'com.qingcheng.myphone',
        version: '2.0.0',
        displayName: 'MyPhone',
        capabilities: [
          const AppCapability(method: 'shortcut', description: '快捷入口'),
          const AppCapability(method: 'system', description: '系统信息'),
        ],
      ),
    );
  } catch (e) {
    debugPrint('[myphone] 注册到家族生态失败: $e');
    // 注册失败不影响应用独立运行
  }

    // 启动 IPC 服务端，把进程内能力桥接为跨进程能力
  final ipcServer = IpcServer(appId: 'myphone', packageName: 'com.qingcheng.myphone');
  ipcServer.registerCapabilityHandlers(CapabilityRegistry.instance);
  await ipcServer.start();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => QThemeProvider(initialTheme: 'forest'),
        ),
      ],
      child: const QingChengMyPhoneApp(),
    ),
  );
}

class QingChengMyPhoneApp extends StatelessWidget {
  const QingChengMyPhoneApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<QThemeProvider>();
    return MaterialApp(
      title: 'MyPhone',
      debugShowCheckedModeBanner: false,
      theme: themeProvider.materialTheme,
      home: const SplashScreen(),
    );
  }
}

/// 主页面 - 4个Tab导航
/// 注意：此MainScreen被SplashScreen调用，需要迁移SplashScreen中的导航逻辑
class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const QBaseAppMainScreen(
      screens: [
        ShortcutsScreen(), // 快捷跳转
        DiscoverScreen(), // 发现
        SystemScreen(), // 系统入口
        AppsScreen(), // 应用管理
      ],
      navItems: [
        QNavItem(
          label: '快捷',
          icon: Icons.dashboard_outlined,
          activeIcon: Icons.dashboard,
        ),
        QNavItem(
          label: '发现',
          icon: Icons.explore_outlined,
          activeIcon: Icons.explore,
        ),
        QNavItem(
          label: '系统',
          icon: Icons.settings_suggest_outlined,
          activeIcon: Icons.settings_suggest,
        ),
        QNavItem(
          label: '应用',
          icon: Icons.apps_outlined,
          activeIcon: Icons.apps,
        ),
      ],
    );
  }
}

/// 能力注册 - 快捷入口能力
class MyphoneShortcutCapability extends CapabilityHandler {
  @override
  String get app => 'myphone';
  @override
  CapabilityIdentifier get identifier => CapabilityIdentifier(
    app: 'myphone',
    action: 'shortcut',
    description: '打开快捷入口',
  );
  @override
  String get description => '快捷入口';
  @override
  Future<CapabilityResult> handle(Map<String, dynamic> params) async {
    final target = params['target'] as String?;
    bool opened = false;

    if (target != null) {
      switch (target) {
        case 'wifi':
          opened = await SystemActions.openWifiSettings();
        case 'bluetooth':
          opened = await SystemActions.openBluetoothSettings();
        case 'display':
          opened = await SystemActions.openDisplaySettings();
        case 'settings':
          opened = await SystemActions.openSettings();
        case 'developer':
          opened = await SystemActions.openDevelopmentSettings();
        case 'accessibility':
          opened = await SystemActions.openAccessibilitySettings();
      }
    }

    final apps = await PackageManager.getInstalledApps();
    final appList = apps
        .take(10)
        .map(
          (a) => {
            'name': a.name,
            'packageName': a.packageName,
            'isSystemApp': a.isSystemApp,
          },
        )
        .toList();

    return CapabilityResult.success({
      'target': target,
      'opened': opened,
      'installedApps': appList,
      'totalApps': apps.length,
      'availableShortcuts': [
        'wifi',
        'bluetooth',
        'display',
        'settings',
        'developer',
        'accessibility',
      ],
      'message': target != null
          ? (opened ? '已打开 $target 设置' : '无法打开 $target 设置')
          : '共 ${apps.length} 个已安装应用',
    });
  }
}

/// 能力注册 - 系统信息能力
class MyphoneSystemCapability extends CapabilityHandler {
  @override
  String get app => 'myphone';
  @override
  CapabilityIdentifier get identifier => CapabilityIdentifier(
    app: 'myphone',
    action: 'system',
    description: '系统信息查询',
  );
  @override
  String get description => '系统信息';
  @override
  Future<CapabilityResult> handle(Map<String, dynamic> params) async {
    final type = params['type'] as String? ?? 'info';

    String message = '系统信息';
    Map<String, dynamic> data = {};

    switch (type) {
      case 'info':
        data = {
          'platform': Platform.operatingSystem,
          'version': Platform.operatingSystemVersion,
          'locale': Platform.localeName,
          'executable': Platform.executable,
        };
        message =
            '${Platform.operatingSystem} ${Platform.operatingSystemVersion}';
      case 'apps':
        final apps = await PackageManager.getInstalledApps();
        data = {
          'totalApps': apps.length,
          'systemApps': apps.where((a) => a.isSystemApp).length,
          'userApps': apps.where((a) => !a.isSystemApp).length,
        };
        message =
            '共 ${apps.length} 个应用 (系统: ${apps.where((a) => a.isSystemApp).length}, 用户: ${apps.where((a) => !a.isSystemApp).length})';
      case 'storage':
        data = {
          'appId': 'com.qingcheng.myphone',
          'version': '2.0.0',
          'familyApps': '14',
        };
        message = '清诚家族 v2.0.0，共 14 个应用';
    }

    return CapabilityResult.success({
      'type': type,
      'message': message,
      ...data,
    });
  }
}
