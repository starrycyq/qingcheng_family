import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import 'package:capability/capability.dart';
import 'package:storage/storage.dart';
import 'package:ipc/ipc.dart';
import 'state/zipshare_state.dart';
import 'screens/files_screen.dart';
import 'screens/archive_screen.dart';

// file_picker 8.0.7 在桌面平台不会自动注册平台实现，需要手动注册。
// 使用条件导入：dart:ffi 可用时导入桌面注册实现，否则导入 stub。
import 'utils/file_picker_register_stub.dart'
    if (dart.library.ffi) 'utils/file_picker_register_desktop.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 注册 file_picker 桌面平台实现（Windows/Linux/macOS）
  registerFilePicker();

  await QingChengStorage.instance.init();
  QingChengStorage.instance.setCurrentAppId('com.qingcheng.zipshare');

  final zipshareState = ZipshareState();
  await zipshareState.init();

  CapabilityRegistry.instance.register(
    ZipshareCompressCapability(zipshareState),
  );
  CapabilityRegistry.instance.register(ZipshareShareCapability(zipshareState));
  CapabilityRegistry.instance.register(
    ZipshareExtractCapability(zipshareState),
  );

  try {
    final discovery = IpcDiscovery(appId: 'zipshare', packageName: 'com.qingcheng.zipshare');
    await discovery.register(
      FamilyAppInfo(
        appId: 'zipshare',
        packageName: 'com.qingcheng.zipshare',
        version: '1.0.0',
        displayName: '清诚压缩',
        capabilities: [
          const AppCapability(method: 'compress', description: '压缩文件'),
          const AppCapability(method: 'share', description: '分享文件'),
          const AppCapability(method: 'extract', description: '解压文件到固定目录'),
        ],
      ),
    );
  } catch (e) {
    debugPrint('[zipshare] 注册到家族生态失败: $e');
    // 注册失败不影响应用独立运行
  }

    // 启动 IPC 服务端，把进程内能力桥接为跨进程能力
  final ipcServer = IpcServer(appId: 'zipshare', packageName: 'com.qingcheng.zipshare');
  ipcServer.registerCapabilityHandlers(CapabilityRegistry.instance);
  await ipcServer.start();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => QThemeProvider(initialTheme: 'forest'),
        ),
        ChangeNotifierProvider.value(value: zipshareState),
      ],
      child: const QingChengZipShareApp(),
    ),
  );
}

class QingChengZipShareApp extends StatelessWidget {
  const QingChengZipShareApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<QThemeProvider>();
    return MaterialApp(
      title: 'ZipShare',
      debugShowCheckedModeBanner: false,
      theme: themeProvider.materialTheme,
      home: QBaseAppMainScreen(
        screens: const [FilesScreen(), ArchiveScreen()],
        navItems: const [
          QNavItem(
            label: '文件',
            icon: Icons.folder_outlined,
            activeIcon: Icons.folder,
          ),
          QNavItem(
            label: '压缩包',
            icon: Icons.folder_zip_outlined,
            activeIcon: Icons.folder_zip,
          ),
        ],
      ),
    );
  }
}

class ZipshareCompressCapability extends CapabilityHandler {
  final ZipshareState state;
  ZipshareCompressCapability(this.state);

  @override
  String get app => 'zipshare';
  @override
  CapabilityIdentifier get identifier => CapabilityIdentifier(
    app: 'zipshare',
    action: 'compress',
    description: '压缩文件',
  );
  @override
  String get description => '压缩文件';
  @override
  Future<CapabilityResult> handle(Map<String, dynamic> params) async {
    if (state.selectedFiles.isEmpty) {
      return const CapabilityResult.error('没有选中文件');
    }
    await state.compress();
    final latestArchive = state.archives.isNotEmpty
        ? state.archives.first
        : null;
    return CapabilityResult.success({
      'compressed': true,
      'archiveName': latestArchive?.name,
      'fileCount': state.selectedFiles.length,
      'format': state.format.label,
      'message': '压缩完成: ${latestArchive?.name ?? "未知"}',
    });
  }
}

class ZipshareShareCapability extends CapabilityHandler {
  final ZipshareState state;
  ZipshareShareCapability(this.state);

  @override
  String get app => 'zipshare';
  @override
  CapabilityIdentifier get identifier => CapabilityIdentifier(
    app: 'zipshare',
    action: 'share',
    description: '分享文件',
  );
  @override
  String get description => '分享文件';
  @override
  Future<CapabilityResult> handle(Map<String, dynamic> params) async {
    final archives = state.archives
        .map(
          (a) => {
            'name': a.name,
            'path': a.path,
            'size': a.displaySize,
            'fileCount': a.fileCount,
            'format': a.format.label,
            'isEncrypted': a.isEncrypted,
          },
        )
        .toList();
    return CapabilityResult.success({
      'archives': archives,
      'totalArchives': state.archives.length,
      'message': '共 ${state.archives.length} 个压缩包',
    });
  }
}

/// 解压文件到固定目录，供清诚大脑快速调用
class ZipshareExtractCapability extends CapabilityHandler {
  final ZipshareState state;
  ZipshareExtractCapability(this.state);

  @override
  String get app => 'zipshare';
  @override
  CapabilityIdentifier get identifier => CapabilityIdentifier(
    app: 'zipshare',
    action: 'extract',
    description: '解压文件到固定目录',
  );
  @override
  String get description => '解压文件到固定目录';

  @override
  Future<CapabilityResult> handle(Map<String, dynamic> params) async {
    final archiveName = params['archiveName'] as String?;
    final archivePath = params['archivePath'] as String?;

    // 如果指定了压缩包，自动解压
    if (archiveName != null || archivePath != null) {
      ArchiveItem? target;
      if (archivePath != null) {
        target = state.archives.cast<ArchiveItem?>().firstWhere(
          (a) => a?.path == archivePath,
          orElse: () => null,
        );
      } else {
        target = state.archives.cast<ArchiveItem?>().firstWhere(
          (a) => a?.name == archiveName,
          orElse: () => null,
        );
      }

      if (target == null) {
        return const CapabilityResult.error('未找到指定的压缩包');
      }

      await state.decompress(target);
      return CapabilityResult.success({
        'extractDir': state.extractDir,
        'archiveName': target.name,
        'message': '已解压到: ${state.extractDir}',
      });
    }

    // 返回解压目录信息
    return CapabilityResult.success({
      'extractDir': state.extractDir,
      'archivesCount': state.archives.length,
      'message': '解压目录: ${state.extractDir}',
    });
  }
}
