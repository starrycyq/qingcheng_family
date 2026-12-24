import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import 'package:capability/capability.dart';
import 'package:storage/storage.dart';
import 'package:ipc/ipc.dart';
import 'package:reminder/reminder.dart';
import 'state/health_state.dart';
import 'screens/today_screen.dart';
import 'screens/plan_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/permissions_screen.dart';

void main() async {
  // 1. Flutter绑定初始化
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Storage 初始化（超时跳过，不阻塞启动）
  try {
    await QingChengStorage.instance.init()
        .timeout(const Duration(seconds: 5), onTimeout: () {});
  } catch (e) {
    debugPrint('[health] Storage 初始化失败/超时: $e');
  }
  QingChengStorage.instance.setCurrentAppId('com.qingcheng.health');

  // 3. 请求提醒系统权限（超时跳过，不阻塞启动）
  try {
    await ReminderPermissions.instance.requestAllPermissions()
        .timeout(const Duration(seconds: 5), onTimeout: () {});
  } catch (e) {
    debugPrint('[health] 权限请求失败/超时: $e');
  }

  // 4. 初始化本地通知（超时跳过）
  try {
    await LocalNotifications.instance.initialize()
        .timeout(const Duration(seconds: 5), onTimeout: () {});
  } catch (e) {
    debugPrint('[health] 通知初始化失败/超时: $e');
  }

  // 5. 初始化后台调度器（超时跳过）
  try {
    await BackgroundScheduler.instance.initialize()
        .timeout(const Duration(seconds: 5), onTimeout: () {});
  } catch (e) {
    debugPrint('[health] 调度器初始化失败/超时: $e');
  }

  // 6. State 初始化（超时跳过）
  final healthState = HealthState();
  try {
    await healthState.init().timeout(const Duration(seconds: 5), onTimeout: () {});
  } catch (e) {
    debugPrint('[health] State 初始化失败/超时: $e');
  }

  // 7. Capability 注册
  final registry = CapabilityRegistry.instance;
  registry.register(HealthWaterCapability(healthState));
  registry.register(HealthWeightCapability(healthState));
  registry.register(HealthAnalyzeCapability(healthState));

  // 8. IPC 注册(带错误处理)
  try {
    final discovery = IpcDiscovery(appId: 'health');
    await discovery.register(
      FamilyAppInfo(
        appId: 'health',
        packageName: 'com.qingcheng.health',
        version: '1.0.0',
        displayName: '健康',
        capabilities: [
          const AppCapability(method: 'record_water', description: '记录饮水'),
          const AppCapability(method: 'record_weight', description: '记录体重'),
          const AppCapability(method: 'analyze', description: '健康数据分析'),
        ],
      ),
    );
  } catch (e) {
    debugPrint('[health] 注册到家族生态失败: $e');
    // 注册失败不影响应用独立运行
  }

  // 9. 检查权限状态，决定显示权限页面还是主页面（失败默认进主页面）
  bool hasPermissions = false;
  try {
    hasPermissions = await ReminderPermissions.instance.hasAllRequiredPermissions();
  } catch (e) {
    debugPrint('[health] 权限检查失败: $e');
  }

  // 启动 IPC 服务端（失败不阻塞启动）
  try {
    final ipcServer = IpcServer(appId: 'health');
    ipcServer.registerCapabilityHandlers(CapabilityRegistry.instance);
    await ipcServer.start();
  } catch (e) {
    debugPrint('[health] IPC 启动失败: $e');
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => QThemeProvider(initialTheme: 'sprout'),
        ),
        ChangeNotifierProvider.value(value: healthState),
      ],
      child: hasPermissions ? const QingChengHealthApp() : const PermissionsScreen(),
    ),
  );
}

class QingChengHealthApp extends StatelessWidget {
  const QingChengHealthApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<QThemeProvider>();
    return MaterialApp(
      title: '清诚健康',
      debugShowCheckedModeBanner: false,
      theme: themeProvider.materialTheme,
      home: const QBaseAppMainScreen(
        screens: [TodayScreen(), PlanScreen(), ProfileScreen()],
        navItems: [
          QNavItem(
            label: '今日',
            icon: Icons.today_outlined,
            activeIcon: Icons.today,
          ),
          QNavItem(
            label: '计划',
            icon: Icons.tune_outlined,
            activeIcon: Icons.tune,
          ),
          QNavItem(
            label: '我的',
            icon: Icons.person_outline,
            activeIcon: Icons.person,
          ),
        ],
      ),
    );
  }
}

// ==================== 能力处理器 ====================

class HealthWaterCapability extends CapabilityHandler {
  final HealthState state;
  HealthWaterCapability(this.state);

  @override
  String get app => 'health';
  @override
  CapabilityIdentifier get identifier => CapabilityIdentifier(
    app: 'health',
    action: 'record_water',
    description: '记录饮水',
  );
  @override
  String get description => '记录饮水';
  @override
  Future<CapabilityResult> handle(Map<String, dynamic> params) async {
    final ml = (params['ml'] as num?)?.toInt() ?? 250;
    await state.addWater(ml);
    return CapabilityResult.success({
      'recorded': ml,
      'todayWater': state.todayWater,
      'waterGoal': state.waterGoal,
      'waterProgress': state.waterProgress,
      'message': '已记录 ${ml}ml 饮水',
    });
  }
}

class HealthWeightCapability extends CapabilityHandler {
  final HealthState state;
  HealthWeightCapability(this.state);

  @override
  String get app => 'health';
  @override
  CapabilityIdentifier get identifier => CapabilityIdentifier(
    app: 'health',
    action: 'record_weight',
    description: '记录体重',
  );
  @override
  String get description => '记录体重';
  @override
  Future<CapabilityResult> handle(Map<String, dynamic> params) async {
    final kg = (params['kg'] as num?)?.toDouble() ?? 0;
    if (kg <= 0) return const CapabilityResult.error('体重不能为0');
    await state.recordWeight(kg);
    return CapabilityResult.success({
      'recorded': kg,
      'currentWeight': state.currentWeight,
      'message': '已记录体重 ${kg}kg',
    });
  }
}

class HealthAnalyzeCapability extends CapabilityHandler {
  final HealthState state;
  HealthAnalyzeCapability(this.state);

  @override
  String get app => 'health';
  @override
  CapabilityIdentifier get identifier => CapabilityIdentifier(
    app: 'health',
    action: 'analyze',
    description: '健康数据分析',
  );
  @override
  String get description => '健康数据分析';
  @override
  Future<CapabilityResult> handle(Map<String, dynamic> params) async {
    return CapabilityResult.success({
      'todayWater': state.todayWater,
      'waterGoal': state.waterGoal,
      'waterProgress': state.waterProgress,
      'currentWeight': state.currentWeight,
      'weightRecords': state.weightRecords.length,
      'medicineCount': state.medicineReminders.length,
      'message': '健康数据分析完成',
    });
  }
}
