import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import 'package:capability/capability.dart';
import 'package:storage/storage.dart';
import 'package:ipc/ipc.dart';
import 'state/role_state.dart';
import 'state/teacher_state.dart';
import 'state/student_state.dart';
import 'models/models.dart';
import 'screens/teacher_home_screen.dart';
import 'screens/teacher_sessions_screen.dart';
import 'screens/teacher_students_screen.dart';
import 'screens/teacher_profile_screen.dart';
import 'screens/student_home_screen.dart';
import 'screens/student_sessions_screen.dart';
import 'screens/student_teacher_screen.dart';
import 'screens/student_profile_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await QingChengStorage.instance.init();
  QingChengStorage.instance.setCurrentAppId('com.qingcheng.shisheng');

  // 三态独立初始化
  final roleState = RoleState();
  final teacherState = TeacherState();
  final studentState = StudentState();
  await Future.wait([
    roleState.init(),
    teacherState.init(),
    studentState.init(),
  ]);

  // IPC 能力注册（查询/记录课时为老师域能力）
  CapabilityRegistry.instance.register(ShishengQueryCapability(teacherState));
  CapabilityRegistry.instance.register(ShishengRecordCapability(teacherState));

  try {
    final discovery = IpcDiscovery(appId: 'shisheng', packageName: 'com.qingcheng.shisheng');
    await discovery.register(
      FamilyAppInfo(
        appId: 'shisheng',
        packageName: 'com.qingcheng.shisheng',
        version: '1.0.0',
        displayName: '师生',
        capabilities: [
          const AppCapability(method: 'query', description: '查询课时'),
          const AppCapability(method: 'record', description: '记录课时'),
        ],
      ),
    );
  } catch (e) {
    debugPrint('[shisheng] 注册到家族生态失败: $e');
  }

    // 启动 IPC 服务端，把进程内能力桥接为跨进程能力
  final ipcServer = IpcServer(appId: 'shisheng', packageName: 'com.qingcheng.shisheng');
  ipcServer.registerCapabilityHandlers(CapabilityRegistry.instance);
  await ipcServer.start();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => QThemeProvider(initialTheme: 'sprout'),
        ),
        ChangeNotifierProvider.value(value: roleState),
        ChangeNotifierProvider.value(value: teacherState),
        ChangeNotifierProvider.value(value: studentState),
      ],
      child: const QingChengShishengApp(),
    ),
  );
}

class QingChengShishengApp extends StatelessWidget {
  const QingChengShishengApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<QThemeProvider>();
    return MaterialApp(
      title: '师生',
      debugShowCheckedModeBanner: false,
      theme: themeProvider.materialTheme,
      home: const ShishengMainScreen(),
    );
  }
}

/// 带角色切换的主界面包装组件
class ShishengMainScreen extends StatelessWidget {
  const ShishengMainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final roleState = context.watch<RoleState>();
    final isTeacher = roleState.isTeacher;

    return QBaseAppMainScreen(
      screens: isTeacher
          ? const [
              TeacherHomeScreen(),
              TeacherSessionsScreen(),
              TeacherStudentsScreen(),
              TeacherProfileScreen(),
            ]
          : const [
              StudentHomeScreen(),
              StudentSessionsScreen(),
              StudentTeacherScreen(),
              StudentProfileScreen(),
            ],
      navItems: isTeacher
          ? const [
              QNavItem(
                label: '首页',
                icon: Icons.home_outlined,
                activeIcon: Icons.home,
              ),
              QNavItem(
                label: '课时',
                icon: Icons.event_note_outlined,
                activeIcon: Icons.event_note,
              ),
              QNavItem(
                label: '学生',
                icon: Icons.people_outline,
                activeIcon: Icons.people,
              ),
              QNavItem(
                label: '我的',
                icon: Icons.person_outline,
                activeIcon: Icons.person,
              ),
            ]
          : const [
              QNavItem(
                label: '首页',
                icon: Icons.home_outlined,
                activeIcon: Icons.home,
              ),
              QNavItem(
                label: '课时',
                icon: Icons.event_note_outlined,
                activeIcon: Icons.event_note,
              ),
              QNavItem(
                label: '老师',
                icon: Icons.school_outlined,
                activeIcon: Icons.school,
              ),
              QNavItem(
                label: '我的',
                icon: Icons.person_outline,
                activeIcon: Icons.person,
              ),
            ],
    );
  }
}

/// IPC 能力：查询课时（老师域）
class ShishengQueryCapability extends CapabilityHandler {
  final TeacherState state;
  ShishengQueryCapability(this.state);

  @override
  String get app => 'shisheng';
  @override
  CapabilityIdentifier get identifier => CapabilityIdentifier(
    app: 'shisheng',
    action: 'query',
    description: '查询课时',
  );
  @override
  String get description => '查询课时';
  @override
  Future<CapabilityResult> handle(Map<String, dynamic> params) async {
    final todaySessions = state.todaySessions
        .map(
          (s) => {
            'id': s.id,
            'studentName': s.studentName,
            'subject': s.subject,
            'durationMinutes': s.durationMinutes,
            'amount': s.amount,
          },
        )
        .toList();
    return CapabilityResult.success({
      'monthIncome': state.monthIncome,
      'monthSessionCount': state.monthSessionCount,
      'activeStudentCount': state.activeStudentCount,
      'todaySessions': todaySessions,
      'studentCount': state.students.length,
      'pendingHomeworks': state.pendingHomeworks.length,
      'message':
          '本月 ${state.monthSessionCount} 节课，收入 ¥${state.monthIncome.toStringAsFixed(2)}',
    });
  }
}

/// IPC 能力：记录课时（老师域）
class ShishengRecordCapability extends CapabilityHandler {
  final TeacherState state;
  ShishengRecordCapability(this.state);

  @override
  String get app => 'shisheng';
  @override
  CapabilityIdentifier get identifier => CapabilityIdentifier(
    app: 'shisheng',
    action: 'record',
    description: '记录课时',
  );
  @override
  String get description => '记录课时';
  @override
  Future<CapabilityResult> handle(Map<String, dynamic> params) async {
    final studentId = params['studentId'] as String?;
    final studentName = params['studentName'] as String? ?? '';
    final subject = params['subject'] as String? ?? '';
    final durationMinutes = (params['durationMinutes'] as num?)?.toInt() ?? 60;
    final amount = (params['amount'] as num?)?.toDouble() ?? 0;
    final content = params['content'] as String?;
    final homework = params['homework'] as String?;

    final session = Session(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      studentId: studentId ?? '',
      studentName: studentName,
      subject: subject,
      date: DateTime.now(),
      durationMinutes: durationMinutes,
      amount: amount,
      content: content,
      homework: homework,
    );
    state.addSession(session);
    return CapabilityResult.success({
      'recorded': true,
      'studentName': studentName,
      'subject': subject,
      'durationMinutes': durationMinutes,
      'amount': amount,
      'monthSessionCount': state.monthSessionCount,
      'monthIncome': state.monthIncome,
      'message': '已记录 $studentName 的$durationMinutes分钟课时',
    });
  }
}
