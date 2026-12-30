import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import 'package:capability/capability.dart';
import 'package:storage/storage.dart';
import 'package:ipc/ipc.dart';
import 'state/notes_state.dart';
import 'screens/home_screen.dart';
import 'screens/notes_list_screen.dart';
import 'screens/settings_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await QingChengStorage.instance.init();
  QingChengStorage.instance.setCurrentAppId('com.qingcheng.notes');

  // 读取主题偏好
  final savedTheme =
      QingChengStorage.instance.getFamilyData<String>('notes_theme_id') ??
      'forest';

  CapabilityRegistry.instance.register(NotesCreateCapability());
  CapabilityRegistry.instance.register(NotesSearchCapability());

  // 注册到家族生态
  try {
    final discovery = IpcDiscovery(appId: 'notes', packageName: 'com.qingcheng.notes');
    await discovery.register(
      FamilyAppInfo(
        appId: 'notes',
        packageName: 'com.qingcheng.notes',
        version: '1.0.0',
        displayName: '清诚笔记',
        capabilities: [
          const AppCapability(method: 'write', description: '创建笔记'),
          const AppCapability(method: 'search', description: '搜索笔记'),
        ],
      ),
    );
  } catch (e) {
    debugPrint('[Notes] 注册到家族生态失败: $e');
  }

    // 启动 IPC 服务端，把进程内能力桥接为跨进程能力
  final ipcServer = IpcServer(appId: 'notes', packageName: 'com.qingcheng.notes');
  ipcServer.registerCapabilityHandlers(CapabilityRegistry.instance);
  await ipcServer.start();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => QThemeProvider(initialTheme: savedTheme),
        ),
        ChangeNotifierProvider(create: (_) => NotesState()..init()),
      ],
      child: const QingChengNotesApp(),
    ),
  );
}

class QingChengNotesApp extends StatelessWidget {
  const QingChengNotesApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<QThemeProvider>();
    final notesState = context.watch<NotesState>();
    return MaterialApp(
      title: '清诚笔记',
      debugShowCheckedModeBanner: false,
      theme: themeProvider.materialTheme,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(notesState.fontScale),
          ),
          child: child!,
        );
      },
      home: const NotesMainScreen(),
    );
  }
}

/// 笔记主屏幕 - 3-Tab 底部导航
class NotesMainScreen extends StatelessWidget {
  const NotesMainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return QBaseAppMainScreen(
      screens: const [
        HomeScreen(),
        NotesListScreen(),
        SettingsScreen(),
      ],
      navItems: const [
        QNavItem(
          label: '笔记',
          icon: Icons.note_alt_outlined,
          activeIcon: Icons.note_alt,
        ),
        QNavItem(
          label: '分类',
          icon: Icons.folder_outlined,
          activeIcon: Icons.folder,
        ),
        QNavItem(
          label: '设置',
          icon: Icons.settings_outlined,
          activeIcon: Icons.settings,
        ),
      ],
    );
  }
}

class NotesCreateCapability extends CapabilityHandler {
  @override
  String get app => 'notes';
  @override
  CapabilityIdentifier get identifier => const CapabilityIdentifier(
    app: 'notes',
    action: 'write',
    description: '写笔记',
  );
  @override
  String get description => '创建笔记';
  @override
  Future<CapabilityResult> handle(Map<String, dynamic> params) async {
    try {
      // rawParam 格式：标题|内容（如 灵感|今天想到一个点子）
      final raw = params['rawParam'] as String? ?? '';
      final parts = raw.split('|');
      final title = (parts.isNotEmpty ? parts.first : '').trim();
      final content = parts.length > 1 ? parts.sublist(1).join('|').trim() : '';
      if (title.isEmpty) {
        return const CapabilityResult.error('缺少笔记标题（格式：标题|内容）');
      }
      final state = NotesState.instance;
      await state.addNote(title, content.isEmpty ? '（无内容）' : content);
      return CapabilityResult.success({'message': '笔记「$title」创建成功'});
    } catch (e) {
      return CapabilityResult.error('创建笔记失败: $e');
    }
  }
}

class NotesSearchCapability extends CapabilityHandler {
  @override
  String get app => 'notes';
  @override
  CapabilityIdentifier get identifier => const CapabilityIdentifier(
    app: 'notes',
    action: 'search',
    description: '搜索笔记',
  );
  @override
  String get description => '搜索笔记';
  @override
  Future<CapabilityResult> handle(Map<String, dynamic> params) async {
    try {
      // rawParam 即搜索关键词
      final keyword = (params['rawParam'] as String? ?? '').trim();
      if (keyword.isEmpty) {
        return const CapabilityResult.error('缺少搜索关键词');
      }
      final state = NotesState.instance;
      final results = state.notes.where((n) {
        final q = keyword.toLowerCase();
        return n.title.toLowerCase().contains(q) ||
            n.content.toLowerCase().contains(q) ||
            n.tags.any((t) => t.toLowerCase().contains(q));
      }).toList();

      if (results.isEmpty) {
        return CapabilityResult.success({
          'message': '未找到包含「$keyword」的笔记',
          'count': 0,
        });
      }

      return CapabilityResult.success({
        'count': results.length,
        'notes': results
            .take(10)
            .map(
              (n) => {
                'title': n.title,
                'content': n.content.length > 100
                    ? '${n.content.substring(0, 100)}...'
                    : n.content,
                'created_at': n.createdAt.toIso8601String(),
              },
            )
            .toList(),
      });
    } catch (e) {
      return CapabilityResult.error('搜索笔记失败: $e');
    }
  }
}
