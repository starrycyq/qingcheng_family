import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import 'package:ai_sdk/ai_sdk.dart';
import 'package:capability/capability.dart';
import 'package:ipc/ipc.dart';
import 'package:storage/storage.dart';
import 'package:engine_bridge/engine_bridge.dart'
    hide AppSpecificConfigs;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'state/brain_state.dart';
import 'config/brain_config_file.dart';
import 'database/database_service.dart';
import 'screens/app_specific_chat_screen.dart';
import 'screens/chat_screen.dart';
import 'screens/capabilities_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/config_manager_screen.dart';
import 'config/brain_http_server.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 仅桌面端初始化 sqflite FFI 数据库工厂（Android/iOS 用原生 sqflite）
  if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  try {
    await QingChengStorage.instance.init();
    QingChengStorage.instance.setCurrentAppId('com.qingcheng.brain');

    final ai = QingChengAI();
    final registry = CapabilityRegistry.instance;

    // 提前初始化数据库，确保 IPC Handler 可以读取配置
    await DatabaseService.instance.initialize();

    // IPC 服务端：注册本应用到生态，监听跨进程能力调用
    final ipcServer = IpcServer(appId: 'brain', packageName: 'com.qingcheng.brain');
    ipcServer.register(BrainAskIpcHandler(ai, registry));
    ipcServer.register(BrainThinkIpcHandler(ai, registry));
    ipcServer.register(BrainSummarizeIpcHandler(ai, registry));
    ipcServer.register(BrainTranslateIpcHandler(ai, registry));
    ipcServer.register(BrainAnalyzeIpcHandler(ai, registry));
    ipcServer.register(BrainListCapabilitiesIpcHandler(registry));
    await ipcServer.start();

    // 应用发现：注册应用元信息
    final discovery = IpcDiscovery(appId: 'brain', packageName: 'com.qingcheng.brain');
    await discovery.register(
      FamilyAppInfo(
        appId: 'brain',
        packageName: 'com.qingcheng.brain',
        version: '1.0.0',
        displayName: 'AI 助手',
        capabilities: [
          const AppCapability(method: 'ask', description: '向AI提问'),
          const AppCapability(method: 'think', description: 'AI深度思考'),
          const AppCapability(method: 'summarize', description: 'AI总结内容'),
          const AppCapability(method: 'translate', description: 'AI翻译'),
          const AppCapability(method: 'analyze', description: 'AI分析数据'),
          const AppCapability(
            method: 'list_capabilities',
            description: '列出所有能力',
          ),
        ],
      ),
    );

    final engineBridge = EngineBridge();
    await engineBridge.initialize(asHost: true, appId: 'com.qingcheng.brain');
    await engineBridge.registerAsHost();

    // 进程内能力注册（同进程 AI 编排使用）
    registry.register(BrainAskCapability());
    registry.register(BrainThinkCapability());
    registry.register(BrainSummarizeCapability());
    registry.register(BrainTranslateCapability());
    registry.register(BrainAnalyzeCapability());
    registry.register(BrainListCapabilitiesCapability());

    // 把进程内能力桥接为跨进程能力（手写 IpcHandler 已注册同名 method，桥接层自动跳过）
    ipcServer.registerCapabilityHandlers(registry);

    // 通过应用发现获取启动参数
    Map<String, dynamic>? launchParams;
    try {
      await discovery.discoverAll();
      // 启动参数可通过 openAppWithParams 中的 app_launch_intent key 获取
      // 此处保留从 storage 读取的兼容逻辑
      launchParams = await QingChengStorage.instance.getLaunchParams();
    } catch (_) {
      // 启动参数获取失败不影响主流程
    }

    final brainState = BrainState(ai, registry);
    await brainState.initialize();

    // 启动 HTTP 配置服务（agent POST 配置到此地址）
    BrainHttpServer.onConfigPosted((config) {
      brainState.setConfig(config);
    });
    BrainHttpServer.setCurrentConfig(brainState.currentConfig);
    await BrainHttpServer.start();

    runApp(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) => QThemeProvider(initialTheme: 'flame'),
          ),
          ChangeNotifierProvider.value(value: brainState),
        ],
        child: QingChengAIApp(launchParams: launchParams),
      ),
    );
  } catch (e, stackTrace) {
    runApp(ErrorApp(error: e.toString(), stackTrace: stackTrace.toString()));
  }
}

class QingChengAIApp extends StatelessWidget {
  final Map<String, dynamic>? launchParams;

  const QingChengAIApp({super.key, this.launchParams});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<QThemeProvider>();

    Widget home;
    if (launchParams != null && launchParams!['sourceAppId'] != null) {
      home = AppSpecificChatScreen(
        sourceAppId: launchParams!['sourceAppId'] as String,
        initialContext: launchParams!['context'] as String?,
        mode: launchParams!['mode'] as String?,
      );
    } else {
      home = const MainScreen();
    }

    return MaterialApp(
      title: 'AI 助手',
      debugShowCheckedModeBanner: false,
      theme: themeProvider.materialTheme,
      home: home,
    );
  }
}

class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return QBaseAppMainScreen(
      screens: const [ChatScreen(), CapabilitiesScreen(), SettingsScreen(), ConfigManagerScreen()],
      navItems: const [
        QNavItem(
          label: '对话',
          icon: Icons.chat_bubble_outline,
          activeIcon: Icons.chat_bubble,
        ),
        QNavItem(
          label: '能力',
          icon: Icons.apps_outlined,
          activeIcon: Icons.apps,
        ),
        QNavItem(
          label: '设置',
          icon: Icons.settings_outlined,
          activeIcon: Icons.settings,
        ),
        QNavItem(
          label: '配置',
          icon: Icons.dns_outlined,
          activeIcon: Icons.dns,
        ),
      ],
    );
  }
}

/// 错误页面 - 当初始化失败时显示
class ErrorApp extends StatelessWidget {
  final String error;
  final String stackTrace;

  const ErrorApp({super.key, required this.error, required this.stackTrace});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('初始化失败'), backgroundColor: Colors.red),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.error_outline, color: Colors.red, size: 48),
              const SizedBox(height: 16),
              const Text(
                '应用初始化失败:',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(error, style: const TextStyle(color: Colors.red)),
              const SizedBox(height: 16),
              const Text(
                '堆栈信息:',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                stackTrace,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ==================== 进程内能力处理器 ====================

class BrainAskCapability implements CapabilityHandler {
  @override
  String get app => 'brain';

  @override
  CapabilityIdentifier get identifier => const CapabilityIdentifier(
    app: 'brain',
    action: 'ask',
    description: '向AI提问',
  );

  @override
  String get description => '向AI提问';

  @override
  Future<CapabilityResult> handle(Map<String, dynamic> params) async {
    final question = params['question'] as String? ?? '';
    if (question.isEmpty) {
      return const CapabilityResult.error('问题不能为空');
    }
    return CapabilityResult.success({'question': question, 'status': 'ready'});
  }
}

class BrainThinkCapability implements CapabilityHandler {
  @override
  String get app => 'brain';

  @override
  CapabilityIdentifier get identifier => const CapabilityIdentifier(
    app: 'brain',
    action: 'think',
    description: 'AI深度思考',
  );

  @override
  String get description => 'AI深度思考';

  @override
  Future<CapabilityResult> handle(Map<String, dynamic> params) async {
    final topic = params['topic'] as String? ?? '';
    return CapabilityResult.success({'topic': topic, 'mode': 'deep_think'});
  }
}

class BrainSummarizeCapability implements CapabilityHandler {
  @override
  String get app => 'brain';

  @override
  CapabilityIdentifier get identifier => const CapabilityIdentifier(
    app: 'brain',
    action: 'summarize',
    description: 'AI总结内容',
  );

  @override
  String get description => 'AI总结内容';

  @override
  Future<CapabilityResult> handle(Map<String, dynamic> params) async {
    final content = params['content'] as String? ?? '';
    return CapabilityResult.success({
      'content_length': content.length,
      'status': 'summarizing',
    });
  }
}

class BrainTranslateCapability implements CapabilityHandler {
  @override
  String get app => 'brain';

  @override
  CapabilityIdentifier get identifier => const CapabilityIdentifier(
    app: 'brain',
    action: 'translate',
    description: 'AI翻译',
  );

  @override
  String get description => 'AI翻译';

  @override
  Future<CapabilityResult> handle(Map<String, dynamic> params) async {
    final text = params['text'] as String? ?? '';
    final targetLang = params['target_lang'] as String? ?? 'zh';
    return CapabilityResult.success({'text': text, 'target_lang': targetLang});
  }
}

class BrainAnalyzeCapability implements CapabilityHandler {
  @override
  String get app => 'brain';

  @override
  CapabilityIdentifier get identifier => const CapabilityIdentifier(
    app: 'brain',
    action: 'analyze',
    description: 'AI分析数据',
  );

  @override
  String get description => 'AI分析数据';

  @override
  Future<CapabilityResult> handle(Map<String, dynamic> params) async {
    final data = params['data'];
    return CapabilityResult.success({
      'data_type': data.runtimeType.toString(),
      'status': 'analyzing',
    });
  }
}

class BrainListCapabilitiesCapability implements CapabilityHandler {
  @override
  String get app => 'brain';

  @override
  CapabilityIdentifier get identifier => const CapabilityIdentifier(
    app: 'brain',
    action: 'list_capabilities',
    description: '列出所有能力',
  );

  @override
  String get description => '列出所有能力';

  @override
  Future<CapabilityResult> handle(Map<String, dynamic> params) async {
    final all = CapabilityRegistry.instance.allIdentifiers;
    return CapabilityResult.success({
      'capabilities': all
          .map((i) => {'app': i.app, 'action': i.action, 'desc': i.description})
          .toList(),
    });
  }
}

// ==================== IPC 跨进程能力处理器 ====================

/// 构建 AI 消息列表
List<AiMessage> _buildMessages(
  String question,
  String? systemPrompt, {
  Map<String, dynamic>? context,
}) {
  final messages = <AiMessage>[];
  final now = DateTime.now();

  if (systemPrompt != null && systemPrompt.isNotEmpty) {
    messages.add(
      AiMessage(role: AiRole.system, content: systemPrompt, timestamp: now),
    );
  }

  var content = question;
  if (context != null && context.isNotEmpty) {
    final ctxStr = context.entries
        .map((e) => '${e.key}: ${e.value}')
        .join('\n');
    content = '用户上下文数据：\n$ctxStr\n\n用户问题：$question';
  }

  messages.add(AiMessage(role: AiRole.user, content: content, timestamp: now));
  return messages;
}

/// 从配置文件加载 AI 配置（agent 交付的 ai_config.json）
Future<AiConfig?> _loadActiveConfig() async {
  try {
    return await BrainConfigFile.load();
  } catch (_) {
    return null;
  }
}

class BrainAskIpcHandler extends IpcHandler {
  BrainAskIpcHandler(this.ai, this.registry);
  final QingChengAI ai;
  final CapabilityRegistry registry;

  @override
  String get method => 'ask';

  @override
  Future<IpcResponse> handle(IpcRequest request) async {
    try {
      final question = request.params['question'] as String? ?? '';
      if (question.isEmpty) {
        return IpcResponse.fail(request.id, '问题不能为空');
      }

      final config = await _loadActiveConfig();
      if (config == null || config.apiKey.isEmpty) {
        return IpcResponse.fail(
          request.id,
          'AI大脑尚未配置API Key。请打开AI 助手，在"设置"中配置AI提供商和API Key。',
        );
      }

      final appId = request.params['app_id'] as String? ?? request.callerApp;
      final appConfig =
          QAppConfigs.getConfig(appId) ?? QAppConfigs.getGenericConfig();
      final messages = _buildMessages(
        question,
        appConfig.systemPrompt,
        context: request.params['context'] as Map<String, dynamic>?,
      );

      final result = await ai.chat(config, messages);

      return IpcResponse.ok(request.id, {
        'answer': result.content,
        'provider': result.provider.displayName,
        'model': result.model,
      });
    } catch (e) {
      return IpcResponse.fail(request.id, 'AI调用失败: $e');
    }
  }
}

class BrainThinkIpcHandler extends IpcHandler {
  BrainThinkIpcHandler(this.ai, this.registry);
  final QingChengAI ai;
  final CapabilityRegistry registry;

  @override
  String get method => 'think';

  @override
  Future<IpcResponse> handle(IpcRequest request) async {
    try {
      final topic = request.params['topic'] as String? ?? '';
      if (topic.isEmpty) {
        return IpcResponse.fail(request.id, '思考主题不能为空');
      }

      final config = await _loadActiveConfig();
      if (config == null || config.apiKey.isEmpty) {
        return IpcResponse.fail(
          request.id,
          'AI大脑尚未配置API Key。请打开AI 助手，在"设置"中配置AI提供商和API Key。',
        );
      }

      const systemPrompt =
          '你是一个深度思考助手。请对用户提出的主题进行深入分析和多角度思考，'
          '给出结构化的分析结果。思考过程应包括：问题定义、关键因素、不同视角、潜在结论。';

      final messages = _buildMessages('请对以下主题进行深度思考：$topic', systemPrompt);
      final result = await ai.chat(config, messages);

      return IpcResponse.ok(request.id, {
        'answer': result.content,
        'provider': result.provider.displayName,
        'model': result.model,
      });
    } catch (e) {
      return IpcResponse.fail(request.id, 'AI思考失败: $e');
    }
  }
}

class BrainSummarizeIpcHandler extends IpcHandler {
  BrainSummarizeIpcHandler(this.ai, this.registry);
  final QingChengAI ai;
  final CapabilityRegistry registry;

  @override
  String get method => 'summarize';

  @override
  Future<IpcResponse> handle(IpcRequest request) async {
    try {
      final content = request.params['content'] as String? ?? '';
      if (content.isEmpty) {
        return IpcResponse.fail(request.id, '待总结内容不能为空');
      }

      final config = await _loadActiveConfig();
      if (config == null || config.apiKey.isEmpty) {
        return IpcResponse.fail(
          request.id,
          'AI大脑尚未配置API Key。请打开AI 助手，在"设置"中配置AI提供商和API Key。',
        );
      }

      final maxLength = request.params['max_length'] as int? ?? 200;
      final systemPrompt =
          '你是一个专业的内容总结助手。请用简洁的语言总结以下内容，'
          '控制在$maxLength字以内，抓住核心要点。';

      final messages = _buildMessages('请总结以下内容：\n\n$content', systemPrompt);
      final result = await ai.chat(config, messages);

      return IpcResponse.ok(request.id, {
        'summary': result.content,
        'original_length': content.length,
        'provider': result.provider.displayName,
      });
    } catch (e) {
      return IpcResponse.fail(request.id, 'AI总结失败: $e');
    }
  }
}

class BrainTranslateIpcHandler extends IpcHandler {
  BrainTranslateIpcHandler(this.ai, this.registry);
  final QingChengAI ai;
  final CapabilityRegistry registry;

  @override
  String get method => 'translate';

  @override
  Future<IpcResponse> handle(IpcRequest request) async {
    try {
      final text = request.params['text'] as String? ?? '';
      if (text.isEmpty) {
        return IpcResponse.fail(request.id, '待翻译文本不能为空');
      }

      final config = await _loadActiveConfig();
      if (config == null || config.apiKey.isEmpty) {
        return IpcResponse.fail(
          request.id,
          'AI大脑尚未配置API Key。请打开AI 助手，在"设置"中配置AI提供商和API Key。',
        );
      }

      final targetLang = request.params['target_lang'] as String? ?? '中文';
      final systemPrompt =
          '你是一个专业翻译助手。请将用户提供的文本翻译成$targetLang，'
          '只输出翻译结果，不要添加任何解释。';

      final messages = _buildMessages('请翻译以下文本：\n\n$text', systemPrompt);
      final result = await ai.chat(config, messages);

      return IpcResponse.ok(request.id, {
        'translation': result.content,
        'target_lang': targetLang,
        'provider': result.provider.displayName,
      });
    } catch (e) {
      return IpcResponse.fail(request.id, 'AI翻译失败: $e');
    }
  }
}

class BrainAnalyzeIpcHandler extends IpcHandler {
  BrainAnalyzeIpcHandler(this.ai, this.registry);
  final QingChengAI ai;
  final CapabilityRegistry registry;

  @override
  String get method => 'analyze';

  @override
  Future<IpcResponse> handle(IpcRequest request) async {
    try {
      final data = request.params['data'];
      if (data == null) {
        return IpcResponse.fail(request.id, '分析数据不能为空');
      }

      final config = await _loadActiveConfig();
      if (config == null || config.apiKey.isEmpty) {
        return IpcResponse.fail(
          request.id,
          'AI大脑尚未配置API Key。请打开AI 助手，在"设置"中配置AI提供商和API Key。',
        );
      }

      final analysisType = request.params['analysis_type'] as String? ?? '通用分析';

      final systemPrompt =
          '你是一个数据分析助手。请对用户提供的数据进行$analysisType，'
          '给出清晰的分析结论和可操作的建议。';

      final messages = _buildMessages(
        '请分析以下数据：\n\n${data.toString()}',
        systemPrompt,
      );
      final result = await ai.chat(config, messages);

      return IpcResponse.ok(request.id, {
        'analysis': result.content,
        'data_type': data.runtimeType.toString(),
        'provider': result.provider.displayName,
      });
    } catch (e) {
      return IpcResponse.fail(request.id, 'AI分析失败: $e');
    }
  }
}

class BrainListCapabilitiesIpcHandler extends IpcHandler {
  BrainListCapabilitiesIpcHandler(this.registry);
  final CapabilityRegistry registry;

  @override
  String get method => 'list_capabilities';

  @override
  Future<IpcResponse> handle(IpcRequest request) async {
    try {
      final discovery = IpcDiscovery(appId: 'brain', packageName: 'com.qingcheng.brain');
      final apps = await discovery.discoverAll();

      final capabilities = <Map<String, dynamic>>[];
      for (final app in apps) {
        for (final cap in app.capabilities) {
          capabilities.add({
            'app_id': app.appId,
            'app_name': app.displayLabel,
            'method': cap.method,
            'description': cap.description,
          });
        }
      }

      return IpcResponse.ok(request.id, {
        'capabilities': capabilities,
        'app_count': apps.length,
      });
    } catch (e) {
      return IpcResponse.fail(request.id, '获取能力列表失败: $e');
    }
  }
}
