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

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 只留 storage init（最简）
  try {
    await QingChengStorage.instance.init();
  } catch (e) {
    debugPrint('[health] Storage 初始化失败: $e');
  }
  QingChengStorage.instance.setCurrentAppId('com.qingcheng.health');

  // 加回 reminder 权限请求（测试是不是崩点）
  try {
    await ReminderPermissions.instance.requestAllPermissions();
  } catch (e) {
    debugPrint('[health] 权限请求失败: $e');
  }

  // 加回本地通知初始化（测试崩点）
  try {
    await LocalNotifications.instance.initialize();
  } catch (e) {
    debugPrint('[health] 通知初始化失败: $e');
  }

  // 加回后台调度器初始化（测试崩点）
  try {
    await BackgroundScheduler.instance.initialize();
  } catch (e) {
    debugPrint('[health] 调度器初始化失败: $e');
  }

  final healthState = HealthState();
  try {
    await healthState.init();
  } catch (e) {
    debugPrint('[health] State 初始化失败: $e');
  }

  // brain 是家族核心组件，默认 AI 入口可用（未装 brain 时点击走本地降级）

  // 能力注册
  final registry = CapabilityRegistry.instance;
  registry.register(HealthWaterCapability(healthState));
  registry.register(HealthWeightCapability(healthState));
  registry.register(HealthAnalyzeCapability(healthState));
  registry.register(HealthMedicineCapability(healthState));
  registry.register(HealthPeriodCapability(healthState));

  // IPC 注册（让 brain 能发现 health）
  try {
    final discovery = IpcDiscovery(appId: 'health', packageName: 'com.qingcheng.health');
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
          const AppCapability(method: 'record_medicine', description: '记录吃药'),
          const AppCapability(method: 'record_period', description: '记录经期'),
        ],
      ),
    );
  } catch (e) {
    debugPrint('[health] 注册到生态失败: $e');
  }

  // 启动 IPC 服务端
  try {
    final ipcServer = IpcServer(appId: 'health', packageName: 'com.qingcheng.health');
    ipcServer.registerCapabilityHandlers(CapabilityRegistry.instance);
    await ipcServer.start();
  } catch (e) {
    debugPrint('[health] IPC 启动失败: $e');
  }

  // brain 是家族核心组件，默认 AI 入口可用（未装 brain 时点击走本地降级）
  healthState.setBrainAvailable(true);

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

/// 记录吃药打卡
class HealthMedicineCapability extends CapabilityHandler {
  final HealthState state;
  HealthMedicineCapability(this.state);

  @override
  String get app => 'health';
  @override
  CapabilityIdentifier get identifier => CapabilityIdentifier(
    app: 'health',
    action: 'record_medicine',
    description: '记录吃药',
  );
  @override
  String get description => '记录吃药';
  @override
  Future<CapabilityResult> handle(Map<String, dynamic> params) async {
    final medicineId = params['medicineId'] as String?;
    if (medicineId != null) {
      await state.markMedicineTaken(medicineId, DateTime.now().toIso8601String());
    }
    return CapabilityResult.success({
      'message': '已记录吃药打卡',
      'totalReminders': state.medicineReminders.length,
    });
  }
}

/// 记录经期
class HealthPeriodCapability extends CapabilityHandler {
  final HealthState state;
  HealthPeriodCapability(this.state);

  @override
  String get app => 'health';
  @override
  CapabilityIdentifier get identifier => CapabilityIdentifier(
    app: 'health',
    action: 'record_period',
    description: '记录经期',
  );
  @override
  String get description => '记录经期';
  @override
  Future<CapabilityResult> handle(Map<String, dynamic> params) async {
    await state.recordPeriodStart();
    return CapabilityResult.success({
      'message': '已记录经期开始',
      'nextPeriod': state.periodReminder.predictNextPeriod(),
    });
  }
}
