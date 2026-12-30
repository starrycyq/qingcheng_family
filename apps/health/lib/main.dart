import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import 'package:capability/capability.dart';
import 'package:storage/storage.dart';
import 'package:ipc/ipc.dart';
import 'package:reminder/reminder.dart';
import 'state/health_state.dart';
import 'models/health_models.dart';
import 'screens/today_screen.dart';
import 'screens/plan_screen.dart';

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
  registry.register(HealthPeriodConfigCapability(healthState));
  registry.register(HealthExerciseCapability(healthState));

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
        screens: const [TodayScreen(), PlanScreen()],
        navItems: const [
          QNavItem(label: '今日', icon: Icons.today_outlined, activeIcon: Icons.today),
          QNavItem(label: '计划', icon: Icons.event_outlined, activeIcon: Icons.event),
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
    // rawParam 来自 brain_core 通用传递（标签第三段），按本能力 schema 解析
    final raw = params['rawParam'] as String? ?? '250';
    final ml = int.tryParse(raw) ?? 250;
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
    final raw = params['rawParam'] as String? ?? '0';
    final kg = double.tryParse(raw) ?? 0;
    if (kg <= 0) return const CapabilityResult.error('体重不能为0');
    await state.recordWeight(kg);
    return CapabilityResult.success({
      'recorded': kg,
      'currentWeight': state.currentWeight,
      'message': '已记录体重 ${kg}kg',
    });
  }
}

class HealthExerciseCapability extends CapabilityHandler {
  final HealthState state;
  HealthExerciseCapability(this.state);

  @override
  String get app => 'health';
  @override
  CapabilityIdentifier get identifier => CapabilityIdentifier(
    app: 'health',
    action: 'record_exercise',
    description: '记录运动',
  );
  @override
  String get description => '记录运动';
  @override
  Future<CapabilityResult> handle(Map<String, dynamic> params) async {
    // rawParam 格式：运动类型|时长分钟（如 跑步|30）
    final raw = params['rawParam'] as String? ?? '';
    if (raw.isEmpty) {
      return const CapabilityResult.error('缺少运动参数（格式：运动类型|时长分钟）');
    }
    final parts = raw.split('|');
    final typeStr = (parts.isNotEmpty ? parts.first : '').trim();
    final duration = int.tryParse(parts.length > 1 ? parts[1].trim() : '') ?? 30;

    // 中文/英文运动类型 → ExerciseType
    const typeMap = <String, ExerciseType>{
      '跑步': ExerciseType.running, 'running': ExerciseType.running,
      '散步': ExerciseType.walking, 'walking': ExerciseType.walking,
      '骑行': ExerciseType.cycling, 'cycling': ExerciseType.cycling,
      '游泳': ExerciseType.swimming, 'swimming': ExerciseType.swimming,
      '瑜伽': ExerciseType.yoga, 'yoga': ExerciseType.yoga,
      '力量训练': ExerciseType.strength, 'strength': ExerciseType.strength,
      '拉伸': ExerciseType.stretching, 'stretching': ExerciseType.stretching,
    };
    final type = typeMap[typeStr] ?? ExerciseType.other;

    final record = ExerciseRecord(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: type,
      durationMinutes: duration,
      calories: duration * type.caloriesPerMinute,
      date: DateTime.now(),
    );
    await state.addExerciseRecord(record);
    return CapabilityResult.success({
      'message': '已记录运动：$typeStr ${duration}分钟',
      'totalRecords': state.exercisePlan.records.length,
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
    // rawParam 格式：药名|时间1,时间2（如 布洛芬|08:00,20:00）
    // 真正调用 state.addMedicine 设置提醒（此前只空打卡）
    final raw = params['rawParam'] as String? ?? '';
    if (raw.isEmpty) {
      return const CapabilityResult.error('缺少吃药提醒参数（格式：药名|时间1,时间2）');
    }
    final parts = raw.split('|');
    final name = (parts.isNotEmpty ? parts.first : '').trim();
    final timesStr = parts.length > 1 ? parts[1] : '';
    if (name.isEmpty) {
      return const CapabilityResult.error('缺少药名');
    }
    final times = timesStr
        .split(',')
        .map((t) => t.trim())
        .where((t) => t.isNotEmpty)
        .toList();
    final medicine = MedicineReminder(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      times: times.isEmpty ? const ['08:00'] : times,
    );
    await state.addMedicine(medicine);
    return CapabilityResult.success({
      'message': '已设置吃药提醒：$name ${times.join(', ')}',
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
    // rawParam 支持传日期（如 2026-12-19），不传则记今天
    final raw = params['rawParam'] as String? ?? '';
    if (raw.isNotEmpty) {
      await state.recordPeriodStartOn(raw);
    } else {
      await state.recordPeriodStart();
    }
    return CapabilityResult.success({
      'message': '已记录经期开始',
      'nextPeriod': state.periodReminder.predictNextPeriod(),
    });
  }
}

/// 经期配置：周期天数|持续天数|提前提醒天数（如 25|5|2）
class HealthPeriodConfigCapability extends CapabilityHandler {
  final HealthState state;
  HealthPeriodConfigCapability(this.state);

  @override
  String get app => 'health';
  @override
  CapabilityIdentifier get identifier => CapabilityIdentifier(
    app: 'health',
    action: 'update_period',
    description: '设置经期配置',
  );
  @override
  String get description => '设置经期配置';
  @override
  Future<CapabilityResult> handle(Map<String, dynamic> params) async {
    // rawParam 格式：周期天数|持续天数|提前提醒天数（如 25|5|2）
    final raw = params['rawParam'] as String? ?? '';
    if (raw.isEmpty) {
      return const CapabilityResult.error('缺少经期配置参数（格式：周期|持续|提前，如 25|5|2）');
    }
    final parts = raw.split('|').map((p) => p.trim()).toList();
    if (parts.length < 3) {
      return const CapabilityResult.error('经期配置需要 3 项：周期天数|持续天数|提前提醒天数');
    }
    final cycle = int.tryParse(parts[0]) ?? 28;
    final duration = int.tryParse(parts[1]) ?? 5;
    final remindBefore = int.tryParse(parts[2]) ?? 2;
    await state.updatePeriodReminder(
      state.periodReminder.copyWith(
        cycleDays: cycle,
        durationDays: duration,
        remindBefore: remindBefore,
      ),
    );
    return CapabilityResult.success({
      'message': '已设置经期：周期${cycle}天，持续${duration}天，提前${remindBefore}天提醒',
      'nextPeriod': state.periodReminder.predictNextPeriod(),
    });
  }
}
