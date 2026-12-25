import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:capability/capability.dart';
import 'package:design/design.dart';
import 'package:ipc/ipc.dart';
import 'package:storage/storage.dart';
import 'state/translate_state.dart';
import 'capabilities/translate_capability.dart';
import 'screens/translate_home.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. 初始化存储
  await QingChengStorage.instance.init();
  QingChengStorage.instance.setCurrentAppId('com.qingcheng.translate');

  // 2. 初始化状态
  final translateState = TranslateState();
  await translateState.init();

  // 3. 注册能力
  CapabilityRegistry.instance.register(TranslateCapability(translateState));

  // 4. IPC 注册
  try {
    final discovery = IpcDiscovery(appId: 'translate', packageName: 'com.qingcheng.translate');
    await discovery.register(
      FamilyAppInfo(
        appId: 'translate',
        packageName: 'com.qingcheng.translate',
        version: '1.0.0',
        displayName: '清诚翻译',
        capabilities: [
          const AppCapability(method: 'history', description: '历史记录'),
        ],
      ),
    );
  } catch (e) {
    debugPrint('[translate] IPC 注册失败: $e');
  }

  // 5. 启动 IPC 服务端，把进程内能力桥接为跨进程能力
  final ipcServer = IpcServer(appId: 'translate', packageName: 'com.qingcheng.translate');
  ipcServer.registerCapabilityHandlers(CapabilityRegistry.instance);
  await ipcServer.start();

  // 6. 运行
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => QThemeProvider(initialTheme: 'modern'),
        ),
        ChangeNotifierProvider.value(value: translateState),
      ],
      child: const QingChengTranslateApp(),
    ),
  );
}

class QingChengTranslateApp extends StatelessWidget {
  const QingChengTranslateApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<QThemeProvider>();
    return MaterialApp(
      title: '清诚翻译',
      debugShowCheckedModeBanner: false,
      theme: themeProvider.materialTheme,
      home: const TranslateHome(),
    );
  }
}
