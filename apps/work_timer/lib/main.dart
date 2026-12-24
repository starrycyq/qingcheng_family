import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import 'package:capability/capability.dart';
import 'package:storage/storage.dart';
import 'package:ipc/ipc.dart';
import 'state/work_state.dart';
import 'screens/punch_screen.dart';
import 'screens/salary_screen.dart';
import 'screens/records_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await QingChengStorage.instance.init();
  QingChengStorage.instance.setCurrentAppId('com.qingcheng.worktimer');

  final workState = WorkState();
  await workState.init();

  CapabilityRegistry.instance.register(WorkTimerPunchCapability(workState));
  CapabilityRegistry.instance.register(WorkTimerQueryCapability(workState));

  try {
    final discovery = IpcDiscovery(appId: 'work_timer', packageName: 'com.qingcheng.worktimer');
    await discovery.register(
      FamilyAppInfo(
        appId: 'work_timer',
        packageName: 'com.qingcheng.worktimer',
        version: '1.0.0',
        displayName: '打工计时',
        capabilities: [
          const AppCapability(method: 'punch', description: '打卡'),
          const AppCapability(method: 'stats', description: '工时统计'),
        ],
      ),
    );
  } catch (e) {
    debugPrint('[work_timer] 注册到家族生态失败: $e');
    // 注册失败不影响应用独立运行
  }

    // 启动 IPC 服务端，把进程内能力桥接为跨进程能力
  final ipcServer = IpcServer(appId: 'work_timer', packageName: 'com.qingcheng.worktimer');
  ipcServer.registerCapabilityHandlers(CapabilityRegistry.instance);
  await ipcServer.start();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => QThemeProvider(initialTheme: 'bronze'),
        ),
        ChangeNotifierProvider.value(value: workState),
      ],
      child: const QingChengWorkTimerApp(),
    ),
  );
}

class QingChengWorkTimerApp extends StatelessWidget {
  const QingChengWorkTimerApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<QThemeProvider>();
    return MaterialApp(
      title: '打工计时',
      debugShowCheckedModeBanner: false,
      theme: themeProvider.materialTheme,
      home: const QBaseAppMainScreen(
        screens: [PunchScreen(), SalaryScreen(), RecordsScreen()],
        navItems: [
          QNavItem(
            label: '打卡',
            icon: Icons.fiber_manual_record_outlined,
            activeIcon: Icons.fiber_manual_record,
          ),
          QNavItem(
            label: '薪资',
            icon: Icons.payments_outlined,
            activeIcon: Icons.payments,
          ),
          QNavItem(
            label: '记录',
            icon: Icons.history_outlined,
            activeIcon: Icons.history,
          ),
        ],
      ),
    );
  }
}

class WorkTimerPunchCapability extends CapabilityHandler {
  final WorkState state;
  WorkTimerPunchCapability(this.state);

  @override
  String get app => 'work_timer';
  @override
  CapabilityIdentifier get identifier => CapabilityIdentifier(
    app: 'work_timer',
    action: 'punch',
    description: '打卡',
  );
  @override
  String get description => '打卡';
  @override
  Future<CapabilityResult> handle(Map<String, dynamic> params) async {
    final action = params['action'] as String? ?? 'in';
    if (action == 'out') {
      if (!state.isPunchedIn) return const CapabilityResult.error('当前未打卡');
      await state.punchOut();
      return CapabilityResult.success({
        'action': 'out',
        'todayDuration': state.todayDuration.inMinutes,
        'todayEarnings': state.monthEarnings,
        'message': '下班打卡成功',
      });
    } else {
      if (state.isPunchedIn) return const CapabilityResult.error('已经打卡');
      state.punchIn();
      return CapabilityResult.success({'action': 'in', 'message': '上班打卡成功'});
    }
  }
}

class WorkTimerQueryCapability extends CapabilityHandler {
  final WorkState state;
  WorkTimerQueryCapability(this.state);

  @override
  String get app => 'work_timer';
  @override
  CapabilityIdentifier get identifier => CapabilityIdentifier(
    app: 'work_timer',
    action: 'stats',
    description: '工时统计',
  );
  @override
  String get description => '查询工时';
  @override
  Future<CapabilityResult> handle(Map<String, dynamic> params) async {
    return CapabilityResult.success({
      'todayDuration': state.todayDuration.inMinutes,
      'monthDuration': state.monthWorkDuration.inMinutes,
      'monthEarnings': state.monthEarnings,
      'isPunchedIn': state.isPunchedIn,
      'recordCount': state.records.length,
      'message': '工时统计查询完成',
    });
  }
}
