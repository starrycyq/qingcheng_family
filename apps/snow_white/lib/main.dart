import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import 'package:capability/capability.dart';
import 'package:storage/storage.dart';
import 'package:ipc/ipc.dart';
import 'state/camera_state.dart';
import 'state/beauty_params.dart';
import 'state/voice_state.dart';
import 'screens/mirror_screen.dart';
import 'screens/gallery_screen.dart';
import 'screens/settings_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await QingChengStorage.instance.init();
  QingChengStorage.instance.setCurrentAppId('com.qingcheng.snowwhite');

  final cameraState = CameraState();
  await cameraState.init();

  final voiceState = VoiceState();
  await voiceState.loadSettings();

  CapabilityRegistry.instance.register(SnowWhiteCaptureCapability(cameraState));
  CapabilityRegistry.instance.register(SnowWhiteFilterCapability(cameraState));

  try {
    final discovery = IpcDiscovery(appId: 'snow_white', packageName: 'com.qingcheng.snowwhite');
    await discovery.register(
      FamilyAppInfo(
        appId: 'snow_white',
        packageName: 'com.qingcheng.snowwhite',
        version: '1.0.0',
        displayName: '白雪魔镜',
        capabilities: [
          const AppCapability(method: 'capture', description: '拍照'),
          const AppCapability(method: 'filter', description: '美颜滤镜'),
        ],
      ),
    );
  } catch (_) {}

    // 启动 IPC 服务端，把进程内能力桥接为跨进程能力
  final ipcServer = IpcServer(appId: 'snow_white', packageName: 'com.qingcheng.snowwhite');
  ipcServer.registerCapabilityHandlers(CapabilityRegistry.instance);
  await ipcServer.start();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => QThemeProvider(initialTheme: 'flame'),
        ),
        ChangeNotifierProvider.value(value: cameraState),
        ChangeNotifierProvider.value(value: voiceState),
      ],
      child: const QingChengSnowWhiteApp(),
    ),
  );
}

class QingChengSnowWhiteApp extends StatelessWidget {
  const QingChengSnowWhiteApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<QThemeProvider>();
    return MaterialApp(
      title: '白雪魔镜',
      debugShowCheckedModeBanner: false,
      theme: themeProvider.materialTheme,
      home: const MainScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  final _screens = const [
    MirrorScreen(),
    GalleryScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: QBottomNav(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        items: const [
          QNavItem(
            label: '魔镜',
            icon: Icons.camera_alt_outlined,
            activeIcon: Icons.camera_alt,
          ),
          QNavItem(
            label: '相册',
            icon: Icons.photo_library_outlined,
            activeIcon: Icons.photo_library,
          ),
          QNavItem(
            label: '设置',
            icon: Icons.settings_outlined,
            activeIcon: Icons.settings,
          ),
        ],
      ),
    );
  }
}

class SnowWhiteCaptureCapability extends CapabilityHandler {
  final CameraState state;
  SnowWhiteCaptureCapability(this.state);

  @override
  String get app => 'snow_white';
  @override
  CapabilityIdentifier get identifier => CapabilityIdentifier(
    app: 'snow_white',
    action: 'capture',
    description: '拍照',
  );
  @override
  String get description => '拍照';
  @override
  Future<CapabilityResult> handle(Map<String, dynamic> params) async {
    await state.takePhoto();
    return CapabilityResult.success({
      'captured': true,
      'style': state.currentStyle?.label ?? '自定义',
      'intensity': state.beautyIntensity,
      'totalPhotos': state.totalPhotos,
      'message': '拍照成功，当前风格: ${state.currentStyle?.label ?? '自定义'}',
    });
  }
}

class SnowWhiteFilterCapability extends CapabilityHandler {
  final CameraState state;
  SnowWhiteFilterCapability(this.state);

  @override
  String get app => 'snow_white';
  @override
  CapabilityIdentifier get identifier => CapabilityIdentifier(
    app: 'snow_white',
    action: 'filter',
    description: '美颜滤镜',
  );
  @override
  String get description => '美颜滤镜';
  @override
  Future<CapabilityResult> handle(Map<String, dynamic> params) async {
    final styleName = params['style'] as String?;
    final intensity = (params['intensity'] as num?)?.toInt();
    if (styleName != null) {
      final style = BeautyStyle.values.firstWhere(
        (s) => s.name == styleName,
        orElse: () => BeautyStyle.natural,
      );
      state.setStyle(style);
    }
    if (intensity != null) {
      state.setBeautyIntensity(intensity);
    }
    return CapabilityResult.success({
      'style': state.currentStyle?.label ?? '自定义',
      'intensity': state.beautyIntensity,
      'availableStyles': BeautyStyle.values.map((s) => s.label).toList(),
      'totalPhotos': state.totalPhotos,
      'message':
          '美颜已切换为: ${state.currentStyle?.label ?? '自定义'} (强度: ${state.beautyIntensity})',
    });
  }
}
