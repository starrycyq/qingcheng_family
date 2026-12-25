import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import 'package:storage/storage.dart';
import 'package:capability/capability.dart';
import 'package:ipc/ipc.dart';
import 'package:ai_sdk/ai_sdk.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/business_core.dart';
import 'providers/business_provider.dart';
import 'screens/home_screen.dart';
import 'services/template_loader.dart';
import 'models/template.dart';

/// 清诚商业 - 能力：商业文案生成
///
/// 接收 [topic]（文案主题）和可选 [mode]（大师模式），
/// 读取已保存的 AI 配置，调用 LLM 生成商业文案。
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
    final topic = params['topic'] as String? ?? '';
    if (topic.trim().isEmpty) {
      return const CapabilityResult.error('文案主题不能为空');
    }

    final prefs = await SharedPreferences.getInstance();
    final apiKey = prefs.getString('api_key') ?? '';
    final baseUrl = prefs.getString('base_url') ?? 'https://api.deepseek.com/v1';
    final modelName = prefs.getString('model_name') ?? 'deepseek-chat';

    if (apiKey.isEmpty) {
      return const CapabilityResult.error(
        '尚未配置 API Key，请在设置中配置后再生成文案',
      );
    }

    final ai = QingChengAI();
    final config = AiConfig(
      provider: AiProviderType.deepseek,
      apiKey: apiKey,
      baseUrl: baseUrl,
      model: modelName,
    );

    final systemPrompt = '你是一位世界顶级的商业文案大师。'
        '把普通的事情讲得像改变世界，用数据和愿景制造冲击力。'
        '输出专业、性感、有野心的商业文案。';
    final messages = [
      AiMessage(
        role: AiRole.system,
        content: systemPrompt,
        timestamp: DateTime.now(),
      ),
      AiMessage(
        role: AiRole.user,
        content: topic,
        timestamp: DateTime.now(),
      ),
    ];

    try {
      final result = await ai.chat(config, messages);
      return CapabilityResult.success({
        'topic': topic,
        'content': result.content,
        'model': result.model,
        'provider': result.provider.displayName,
        'message': '商业文案生成成功',
      });
    } catch (e) {
      return CapabilityResult.error('文案生成失败: $e');
    }
  }
}

/// 清诚商业 - 能力：模板查询
///
/// 接收可选 [category]（模板分类），
/// 从模板库加载并返回匹配的文案模板。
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
    final category = params['category'] as String?;

    final templates = await TemplateLoader.loadAllTemplates();
    if (templates.isEmpty) {
      return const CapabilityResult.error('模板库为空，请检查资源文件');
    }

    List<CopywritingTemplate> filtered = templates;
    if (category != null) {
      final cat = TemplateCategory.values.firstWhere(
        (c) => c.name == category,
        orElse: () => TemplateCategory.moments,
      );
      filtered = templates.where((t) => t.category == cat).toList();
    }

    return CapabilityResult.success({
      'count': filtered.length,
      'total': templates.length,
      'category': category,
      'templates': filtered
          .take(20)
          .map((t) => {
                'id': t.id,
                'title': t.title,
                'description': t.description,
                'category': t.category.name,
                'tags': t.tags,
                'rating': t.rating,
              })
          .toList(),
      'message': category != null
          ? '找到 ${filtered.length} 篇「$category」模板'
          : '共 ${templates.length} 篇模板，返回前 ${filtered.length} 篇',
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
