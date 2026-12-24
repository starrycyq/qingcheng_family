import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import 'package:capability/capability.dart';
import 'package:storage/storage.dart';
import 'package:ipc/ipc.dart';
import 'state/executor_state.dart';
import 'screens/scripts_screen.dart';
import 'screens/logs_screen.dart';
import 'screens/settings_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  debugPrint('[SE] main() start');

  final executorState = ExecutorState();

  try {
    await QingChengStorage.instance.init();
    debugPrint('[SE] storage init done');
    QingChengStorage.instance.setCurrentAppId('com.qingcheng.superexecutor');

    await executorState.init();
    debugPrint('[SE] state init done, scripts=${executorState.scripts.length}');

    CapabilityRegistry.instance.register(
      SuperExecutorRunCapability(executorState),
    );
    CapabilityRegistry.instance.register(
      SuperExecutorStopCapability(executorState),
    );

    try {
      final discovery = IpcDiscovery(appId: 'super_executor', packageName: 'com.qingcheng.superexecutor');
      await discovery.register(
        FamilyAppInfo(
          appId: 'super_executor',
          packageName: 'com.qingcheng.superexecutor',
          version: '1.0.0',
          displayName: '超级执行器',
          capabilities: [
            const AppCapability(method: 'execute', description: '执行脚本'),
            const AppCapability(method: 'stop', description: '停止脚本'),
          ],
        ),
      );
    } catch (e) {
      debugPrint('[SE] IPC注册失败: $e');
    }
  } catch (e, stack) {
    debugPrint('[SE] INIT ERROR: $e');
    debugPrint('[SE] STACK: $stack');
  }

  debugPrint('[SE] calling runApp()');
    // 启动 IPC 服务端，把进程内能力桥接为跨进程能力
  final ipcServer = IpcServer(appId: 'super_executor', packageName: 'com.qingcheng.superexecutor');
  ipcServer.registerCapabilityHandlers(CapabilityRegistry.instance);
  await ipcServer.start();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => QThemeProvider(initialTheme: 'qingcheng'),
        ),
        ChangeNotifierProvider.value(value: executorState),
      ],
      child: const QingChengSuperExecutorApp(),
    ),
  );
}

class QingChengSuperExecutorApp extends StatelessWidget {
  const QingChengSuperExecutorApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<QThemeProvider>();
    return MaterialApp(
      title: '超级执行器',
      debugShowCheckedModeBanner: false,
      theme: themeProvider.materialTheme,
      home: const _MainScreen(),
    );
  }
}

class _MainScreen extends StatefulWidget {
  const _MainScreen();

  @override
  State<_MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<_MainScreen> {
  int _currentIndex = 0;

  // 新芽绿主题色板
  static const _primary = Color(0xFF2E7D32);
  static const _bg = Color(0xFFFAF7F2);
  static const _foreground = Color(0xFF1F1A15);
  static const _textMid = Color(0xFF6B5E51);
  static const _divider = Color(0xFFEFE6D8);

  final List<Widget> _pages = const [
    ScriptsScreen(),
    LogsScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: _primary.withValues(alpha: 0.08),
              blurRadius: 8,
              offset: const Offset(0, -2),
            ),
          ],
          border: Border(top: BorderSide(color: _divider, width: 1)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 64,
            child: Row(
              children: [
                _buildNavItem(0, Icons.playlist_play_rounded, Icons.playlist_play_rounded, '脚本'),
                _buildNavItem(1, Icons.receipt_long_rounded, Icons.receipt_long_rounded, '日志'),
                _buildNavItem(2, Icons.settings_rounded, Icons.settings_rounded, '设置'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, IconData activeIcon, String label) {
    final isSelected = index == _currentIndex;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _currentIndex = index),
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: isSelected ? _primary : null,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                isSelected ? activeIcon : icon,
                size: 22,
                color: isSelected ? Colors.white : _textMid,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: isSelected ? _primary : _textMid,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SuperExecutorRunCapability extends CapabilityHandler {
  final ExecutorState state;
  SuperExecutorRunCapability(this.state);

  @override
  String get app => 'super_executor';
  @override
  CapabilityIdentifier get identifier => CapabilityIdentifier(
    app: 'super_executor',
    action: 'execute',
    description: '执行脚本',
  );
  @override
  String get description => '执行脚本';
  @override
  Future<CapabilityResult> handle(Map<String, dynamic> params) async {
    final scriptId = params['scriptId'] as String?;
    if (scriptId == null || scriptId.isEmpty) {
      return const CapabilityResult.error('缺少脚本ID');
    }
    final script = state.scripts.where((s) => s.id == scriptId).firstOrNull;
    if (script == null) return const CapabilityResult.error('脚本不存在');
    state.runScript(scriptId);
    return CapabilityResult.success({
      'scriptId': scriptId,
      'scriptName': script.name,
      'status': 'running',
      'runningCount': state.runningCount,
      'message': '脚本 "${script.name}" 开始执行',
    });
  }
}

class SuperExecutorStopCapability extends CapabilityHandler {
  final ExecutorState state;
  SuperExecutorStopCapability(this.state);

  @override
  String get app => 'super_executor';
  @override
  CapabilityIdentifier get identifier => CapabilityIdentifier(
    app: 'super_executor',
    action: 'stop',
    description: '停止脚本',
  );
  @override
  String get description => '停止脚本';
  @override
  Future<CapabilityResult> handle(Map<String, dynamic> params) async {
    final scriptId = params['scriptId'] as String?;
    if (scriptId == null || scriptId.isEmpty) {
      return const CapabilityResult.error('缺少脚本ID');
    }
    final script = state.scripts.where((s) => s.id == scriptId).firstOrNull;
    if (script == null) return const CapabilityResult.error('脚本不存在');
    state.stopScript(scriptId);
    return CapabilityResult.success({
      'scriptId': scriptId,
      'scriptName': script.name,
      'status': 'stopped',
      'runningCount': state.runningCount,
      'message': '脚本 "${script.name}" 已停止',
    });
  }
}
