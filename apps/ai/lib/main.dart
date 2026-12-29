import 'dart:convert';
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
import 'package:keepalive/keepalive.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'state/brain_state.dart';
import 'config/brain_config_file.dart';
import 'database/database_service.dart';
import 'screens/app_specific_chat_screen.dart';
import 'screens/chat_screen.dart';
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
    await ipcServer.start();

    // 前台服务保活：防止系统 Doze/待机杀掉 brain 进程，IPC 轮询停摆
    try {
      await KeepaliveService.start(
        notificationTitle: '清诚 AI',
        notificationText: '正在运行，点击打开',
      );
    } catch (e) {
      debugPrint('[brain] 保活启动失败: $e');
    }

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
        ],
      ),
    );

    final engineBridge = EngineBridge();
    await engineBridge.initialize(asHost: true, appId: 'com.qingcheng.brain');
    await engineBridge.registerAsHost();

    // brain 只做一件事：提供 AI 接口（IPC handler 'ask'）
    // 旧架构的 think/summarize/translate/analyze 等编排能力已移除——
    // AI 自身就会做这些事，不应由 brain 作为能力暴露。

    // 启动参数
    Map<String, dynamic>? launchParams;
    try {
      launchParams = await QingChengStorage.instance.getLaunchParams();
    } catch (_) {}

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
      screens: const [ChatScreen(), SettingsScreen(), ConfigManagerScreen()],
      navItems: const [
        QNavItem(
          label: '对话',
          icon: Icons.chat_bubble_outline,
          activeIcon: Icons.chat_bubble,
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

// ==================== IPC 跨进程能力处理器 ====================

/// 构建 AI 消息列表（含会话历史——brain 侧共享层记忆）
List<AiMessage> _buildMessages(
  String question,
  String? systemPrompt, {
  Map<String, dynamic>? context,
  List<Map<String, dynamic>> history = const [],
}) {
  final messages = <AiMessage>[];
  final now = DateTime.now();

  if (systemPrompt != null && systemPrompt.isNotEmpty) {
    messages.add(
      AiMessage(role: AiRole.system, content: systemPrompt, timestamp: now),
    );
  }

  // 会话历史（brain 侧按 app_id 维护的共享层记忆）
  for (final h in history) {
    final role = h['role'] as String? ?? 'user';
    final content = h['content'] as String? ?? '';
    if (content.isEmpty) continue;
    messages.add(AiMessage(
      role: role == 'assistant' ? AiRole.assistant : AiRole.user,
      content: content,
      timestamp: DateTime.tryParse(h['ts'] as String? ?? '') ?? now,
    ));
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
    final config = await BrainConfigFile.load();
    if (config == null) {
      debugPrint('[BrainAskIpcHandler] 配置文件读取返回 null');
    } else {
      debugPrint('[BrainAskIpcHandler] 配置读取成功: provider=${config.provider.name} model=${config.model} apiKey长度=${config.apiKey.length}');
    }
    return config;
  } catch (e) {
    debugPrint('[BrainAskIpcHandler] 配置读取异常: $e');
    return null;
  }
}

class BrainAskIpcHandler extends IpcHandler {
  BrainAskIpcHandler(this.ai, this.registry);
  final QingChengAI ai;
  final CapabilityRegistry registry;

  /// 会话记忆（共享层）：按 app_id 维护对话历史，brain 不再是无状态网关。
  /// 真机反馈：此前每次调用都失忆——app 侧记忆只是 UI 显示，AI 侧零记忆。
  static const _historyKeyPrefix = 'brain_session_';
  static const _maxHistory = 20; // 最近 20 条参与上下文

  List<Map<String, dynamic>> _sessionHistory(String appId) {
    final raw = QingChengStorage.instance.getFamilyData<String>(
      '$_historyKeyPrefix$appId',
    );
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List;
      return list
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> _appendHistory(String appId, String userMsg, String answer) async {
    final history = _sessionHistory(appId);
    final now = DateTime.now().toIso8601String();
    history.add({'role': 'user', 'content': userMsg, 'ts': now});
    history.add({'role': 'assistant', 'content': answer, 'ts': now});
    final trimmed = history.length > _maxHistory
        ? history.sublist(history.length - _maxHistory)
        : history;
    await QingChengStorage.instance.setFamilyData(
      '$_historyKeyPrefix$appId',
      jsonEncode(trimmed),
    );
  }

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
        history: _sessionHistory(appId),
      );

      final result = await ai.chat(config, messages);

      // 会话记忆落盘：这次问答进入该 app 的会话历史
      await _appendHistory(appId, question, result.content);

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
