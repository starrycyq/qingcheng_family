import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import 'package:storage/storage.dart';
import 'package:capability/capability.dart';
import 'package:ipc/ipc.dart';
import 'core/business_core.dart';
import 'providers/business_provider.dart';
import 'screens/home_screen.dart';

/// 清诚商业 - 能力：商业文案生成
class BusinessGenerateCapability extends CapabilityHandler {
  @override
  String get app => 'business';
  @override
  CapabilityIdentifier get identifier => CapabilityIdentifier(
    app: 'business',
    action: 'generate',
    description: '生成商业文案',
  );
  @override
  String get description => '商业文案生成';
  @override
  Future<CapabilityResult> handle(Map<String, dynamic> params) async {
    return CapabilityResult.success({
      'message': '清诚商业文案生成功能已就绪',
      'available': true,
    });
  }
}

/// 清诚商业 - 能力：模板查询
class BusinessTemplateCapability extends CapabilityHandler {
  @override
  String get app => 'business';
  @override
  CapabilityIdentifier get identifier => CapabilityIdentifier(
    app: 'business',
    action: 'template',
    description: '查询模板',
  );
  @override
  String get description => '模板查询';
  @override
  Future<CapabilityResult> handle(Map<String, dynamic> params) async {
    return CapabilityResult.success({
      'message': '清诚商业模板查询功能已就绪',
      'available': true,
    });
  }
}

/// 固定使用火焰主题
final QThemeData _flameTheme = QThemes.flame;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Storage 初始化
  await QingChengStorage.instance.init();
  QingChengStorage.instance.setCurrentAppId('com.qingcheng.business');

  // 2. Capability 注册
  CapabilityRegistry.instance.register(BusinessGenerateCapability());
  CapabilityRegistry.instance.register(BusinessTemplateCapability());

  // 3. IPC 注册(带错误处理)
  try {
    final discovery = IpcDiscovery(appId: 'business', packageName: 'com.preboot.preboot');
    await discovery.register(
      FamilyAppInfo(
        appId: 'business',
        packageName: 'com.qingcheng.business',
        version: '1.0.0',
        displayName: '清诚商业',
        capabilities: [
          const AppCapability(method: 'generate', description: '生成商业文案'),
          const AppCapability(method: 'template', description: '查询模板'),
        ],
      ),
    );
  } catch (e) {
    debugPrint('[business] 注册到家族生态失败: $e');
    // 注册失败不影响应用独立运行
  }

  // 启动 IPC 服务端，把进程内能力桥接为跨进程能力
  final ipcServer = IpcServer(appId: 'business', packageName: 'com.preboot.preboot');
  ipcServer.registerCapabilityHandlers(CapabilityRegistry.instance);
  await ipcServer.start();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => BusinessProvider()..initializeSettings(),
        ),
      ],
      child: const QingChengBusinessApp(),
    ),
  );
}

class QingChengBusinessApp extends StatelessWidget {
  const QingChengBusinessApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '清诚商业',
      debugShowCheckedModeBanner: false,
      theme: _buildTheme(),
      home: const HomeScreen(),
    );
  }

  ThemeData _buildTheme() {
    final baseTheme = _flameTheme.toMaterialTheme();

    return baseTheme.copyWith(
      scaffoldBackgroundColor: BusinessColors.background,
      appBarTheme: baseTheme.appBarTheme.copyWith(
        backgroundColor: BusinessColors.surface,
        foregroundColor: BusinessColors.textPrimary,
        titleTextStyle: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: BusinessColors.textPrimary,
        ),
      ),
      colorScheme: baseTheme.colorScheme.copyWith(
        surface: BusinessColors.surface,
        onSurface: BusinessColors.textPrimary,
      ),
      cardTheme: baseTheme.cardTheme.copyWith(color: BusinessColors.surface),
      inputDecorationTheme: baseTheme.inputDecorationTheme.copyWith(
        filled: true,
        fillColor: BusinessColors.inputBackground,
        border: OutlineInputBorder(
          borderRadius: QRadii.inputRadius(),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: QRadii.inputRadius(),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: QRadii.inputRadius(),
          borderSide: BorderSide(color: _flameTheme.primaryColor, width: 2),
        ),
        hintStyle: const TextStyle(color: BusinessColors.textHint),
      ),
      snackBarTheme: baseTheme.snackBarTheme.copyWith(
        backgroundColor: BusinessColors.surface,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
