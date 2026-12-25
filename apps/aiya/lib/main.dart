import 'package:flutter/material.dart';
import 'package:storage/storage.dart';
import 'package:capability/capability.dart';
import 'package:ipc/ipc.dart';
import 'app.dart';
import 'services/service_locator.dart';
import 'prompts/knowledge_articles.dart';

/// AIYA - 能力：吐槽
///
/// 接收 [topic]（吐槽对象/内容）和可选 [feature]（功能模块 ID），
/// 调用 AIService 生成吐槽回复。
class AiyaRoastCapability extends CapabilityHandler {
  AiyaRoastCapability();
  @override
  String get app => 'aiya';
  @override
  CapabilityIdentifier get identifier => const CapabilityIdentifier(
    app: 'aiya',
    action: 'roast',
    description: 'AI吐槽',
  );
  @override
  String get description => 'AI吐槽';
  @override
  Future<CapabilityResult> handle(Map<String, dynamic> params) async {
    final topic = params['topic'] as String? ?? '';
    if (topic.trim().isEmpty) {
      return const CapabilityResult.error('吐槽内容不能为空');
    }

    final featureId = params['feature'] as String? ?? 'jargon-buster';
    final level = params['level'] as String? ?? 'gentle';

    final aiService = ServiceLocator().aiService;
    if (!aiService.isConfigured) {
      return const CapabilityResult.error('AI 尚未配置 API Key，请在设置中配置后再使用吐槽功能');
    }

    final buffer = StringBuffer();
    await for (final response in aiService.chatStream(
      featureId: featureId,
      userInput: topic,
      level: level,
    )) {
      if (response.success) {
        buffer.write(response.content);
      }
    }

    final content = buffer.toString();
    if (content.isEmpty) {
      return const CapabilityResult.error('AI 生成失败，请稍后重试');
    }

    return CapabilityResult.success({
      'topic': topic,
      'feature': featureId,
      'level': level,
      'response': content,
      'message': '吐槽生成成功',
    });
  }
}

/// AIYA - 能力：科普
///
/// 接收可选 [category]（分类）或 [id]（文章 ID），
/// 返回内置科普文章内容。不依赖网络，打开就能看。
class AiyaKnowledgeCapability extends CapabilityHandler {
  AiyaKnowledgeCapability();
  @override
  String get app => 'aiya';
  @override
  CapabilityIdentifier get identifier => const CapabilityIdentifier(
    app: 'aiya',
    action: 'knowledge',
    description: 'AI科普',
  );
  @override
  String get description => 'AI科普';
  @override
  Future<CapabilityResult> handle(Map<String, dynamic> params) async {
    final id = params['id'] as String?;
    final category = params['category'] as String?;

    List<KnowledgeArticle> articles = KnowledgeArticles.articles;

    // 按 ID 查询单篇
    if (id != null) {
      final article = articles.where((a) => a.id == id).firstOrNull;
      if (article == null) {
        return CapabilityResult.error('未找到 ID 为 "$id" 的科普文章');
      }
      return CapabilityResult.success({
        'id': article.id,
        'title': article.title,
        'subtitle': article.subtitle,
        'category': article.category,
        'content': article.content,
        'message': '科普文章查询成功',
      });
    }

    // 按分类过滤
    if (category != null) {
      final filtered = articles.where((a) => a.category == category).toList();
      if (filtered.isEmpty) {
        return CapabilityResult.success({
          'message': '分类「$category」下暂无文章',
          'categories': articles.map((a) => a.category).toSet().toList(),
        });
      }
      return CapabilityResult.success({
        'category': category,
        'count': filtered.length,
        'articles': filtered
            .map((a) => {
                  'id': a.id,
                  'title': a.title,
                  'subtitle': a.subtitle,
                  'icon': a.icon,
                })
            .toList(),
        'message': '找到 ${filtered.length} 篇「$category」科普文章',
      });
    }

    // 返回全部文章列表
    return CapabilityResult.success({
      'count': articles.length,
      'categories': articles.map((a) => a.category).toSet().toList(),
      'articles': articles
          .map((a) => {
                'id': a.id,
                'title': a.title,
                'subtitle': a.subtitle,
                'icon': a.icon,
                'category': a.category,
              })
          .toList(),
      'message': '共 ${articles.length} 篇科普文章',
    });
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await QingChengStorage.instance.init();
  QingChengStorage.instance.setCurrentAppId('com.qingcheng.aiya');

  // 注册能力
  CapabilityRegistry.instance.register(AiyaRoastCapability());
  CapabilityRegistry.instance.register(AiyaKnowledgeCapability());

  // 注册 IPC 发现
  try {
    final discovery = IpcDiscovery(appId: 'aiya', packageName: 'com.qingcheng.aiya');
    await discovery.register(
      const FamilyAppInfo(
        appId: 'aiya',
        packageName: 'com.qingcheng.aiya',
        version: '1.0.0',
        displayName: '哎呀吐槽',
        capabilities: [
          AppCapability(method: 'roast', description: 'AI吐槽'),
          AppCapability(method: 'knowledge', description: 'AI科普'),
        ],
      ),
    );
  } catch (e) {
    debugPrint('[aiya] 注册到家族生态失败: $e');
    // 注册失败不影响应用独立运行
  }

  // 启动 IPC 服务端，把进程内能力桥接为跨进程能力
  final ipcServer = IpcServer(appId: 'aiya', packageName: 'com.qingcheng.aiya');
  ipcServer.registerCapabilityHandlers(CapabilityRegistry.instance);
  await ipcServer.start();

  // 初始化 AI 服务
  await ServiceLocator().init();

  runApp(const AIYAApp());
}
