import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import 'package:capability/capability.dart';
import 'package:storage/storage.dart';
import 'package:ipc/ipc.dart';

import 'state/search_state.dart';
import 'screens/search_screen.dart';
import 'screens/history_screen.dart';
import 'screens/ai_chat_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await QingChengStorage.instance.init();
  QingChengStorage.instance.setCurrentAppId('com.qingcheng.quicksearch');

  CapabilityRegistry.instance.register(QuickSearchCapability());

  try {
    final discovery = IpcDiscovery(appId: 'quick_search', packageName: 'com.qingcheng.quicksearch');
    await discovery.register(
      FamilyAppInfo(
        appId: 'quick_search',
        packageName: 'com.qingcheng.quicksearch',
        version: '1.0.0',
        displayName: '清诚快搜',
        capabilities: [
          const AppCapability(method: 'search', description: '搜索互联网'),
        ],
      ),
    );
  } catch (e) {
    debugPrint('[quick_search] 注册到家族生态失败: $e');
    // 注册失败不影响应用独立运行
  }

    // 启动 IPC 服务端，把进程内能力桥接为跨进程能力
  final ipcServer = IpcServer(appId: 'quick_search', packageName: 'com.qingcheng.quicksearch');
  ipcServer.registerCapabilityHandlers(CapabilityRegistry.instance);
  await ipcServer.start();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => QThemeProvider(initialTheme: 'flame')),
        ChangeNotifierProvider(create: (_) => SearchState()..init()),
      ],
      child: const QingChengQuickSearchApp(),
    ),
  );
}

class QingChengQuickSearchApp extends StatelessWidget {
  const QingChengQuickSearchApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<QThemeProvider>();

    return MaterialApp(
      title: '清诚快搜',
      debugShowCheckedModeBanner: false,
      theme: themeProvider.materialTheme,
      home: const QingChengMainScreen(
        config: QingChengMainScreenConfig(
          screens: [SearchScreen(), HistoryScreen(), AiChatScreen()],
          navItems: [
            QNavItem(
              label: '搜索',
              icon: Icons.search_outlined,
              activeIcon: Icons.search,
            ),
            QNavItem(
              label: '历史',
              icon: Icons.history_outlined,
              activeIcon: Icons.history,
            ),
            QNavItem(
              label: 'AI',
              icon: Icons.auto_awesome_outlined,
              activeIcon: Icons.auto_awesome,
            ),
          ],
        ),
      ),
    );
  }
}

class QuickSearchCapability extends CapabilityHandler {
  @override
  String get app => 'quick_search';

  @override
  CapabilityIdentifier get identifier => CapabilityIdentifier(
    app: 'quick_search',
    action: 'search',
    description: '搜索互联网',
  );

  @override
  String get description => '执行搜索查询';

  @override
  Future<CapabilityResult> handle(Map<String, dynamic> params) async {
    final query = params['query'] as String?;
    if (query == null || query.trim().isEmpty) {
      return CapabilityResult.error('搜索关键词不能为空');
    }

    final state = SearchState.instance;
    await state.search(query);
    return CapabilityResult.success({
      'query': query,
      'result_count': state.results.length,
      'summary': state.summary,
    });
  }
}
