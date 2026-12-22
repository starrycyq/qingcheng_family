import 'dart:async';
import 'package:ai_sdk/ai_sdk.dart';
import '../../config/api_config.dart';
import '../../prompts/core_prompt.dart';
import '../../prompts/roast_templates.dart';
import '../../models/message.dart';
import '../../models/ai_response.dart';

/// AI服务 - 基于清诚 AI SDK 的统一AI调用层
class AIService {
  final QingChengAI _ai = QingChengAI();

  /// 当前配置
  String? _currentProviderId;
  String? _apiKey;
  String? _model;
  String? _baseUrl;

  /// 设置当前提供商
  void setProvider(String providerId, String apiKey, [String? model]) {
    _currentProviderId = providerId;
    _apiKey = apiKey;
    final provider = ApiConfig.getProvider(providerId);
    _model = model ?? provider?.defaultModel;
    _baseUrl = provider?.apiBaseUrl;
  }

  /// 检查配置是否完整
  bool get isConfigured => _apiKey != null && _currentProviderId != null;

  /// 映射提供商ID到SDK的AiProviderType
  AiProviderType? get _aiProviderType {
    switch (_currentProviderId) {
      case 'alibaba':
        return AiProviderType.dashscope;
      case 'deepseek':
        return AiProviderType.deepseek;
      case 'zhipu':
        return AiProviderType.zhipu;
      case 'kimi':
        return AiProviderType.moonshot;
      case 'bytedance':
        return null; // 豆包需要用 OpenAI-compatible provider
      default:
        return null;
    }
  }

  /// 构建 AiConfig
  AiConfig _buildConfig() {
    return AiConfig(
      provider: _aiProviderType ?? AiProviderType.deepseek,
      apiKey: _apiKey ?? '',
      model: _model ?? 'deepseek-chat',
      baseUrl: _baseUrl ?? '',
    );
  }

  /// 通用聊天接口 - 流式输出
  Stream<AIResponse> chatStream({
    required String featureId,
    required String userInput,
    String level = 'gentle',
    List<Message>? history,
  }) async* {
    if (!isConfigured) {
      yield AIResponse.error('请先配置API Key');
      return;
    }

    try {
      final systemPrompt = _buildSystemPrompt(featureId, level);
      final messages = _buildAiMessages(systemPrompt, userInput, history);
      final config = _buildConfig();

      final stream = _ai.chatStream(config, messages);
      await for (final result in stream) {
        yield AIResponse.success(result.content, isStream: true);
      }
    } catch (e) {
      yield AIResponse.error('请求失败: $e');
    }
  }

  /// 简单对话（不带功能模板）
  Future<AIResponse> simpleChat({
    required String userInput,
    List<Message>? history,
    bool useBasePersona = true,
  }) async {
    if (!isConfigured) {
      return AIResponse.error('请先配置API Key');
    }

    try {
      final systemPrompt = useBasePersona ? CorePrompt.basePersona : '';
      final messages = _buildAiMessages(systemPrompt, userInput, history);
      final config = _buildConfig();

      final result = await _ai.chat(config, messages);
      return AIResponse.success(result.content);
    } catch (e) {
      return AIResponse.error('请求失败: $e');
    }
  }

  /// AIYA时刻
  Future<AIResponse> requestAiyaMoment({
    required String contextSummary,
  }) async {
    if (!isConfigured) {
      return AIResponse.error('请先配置API Key');
    }

    try {
      final systemPrompt = '${CorePrompt.aiyaMomentPersona}$contextSummary';
      final messages = [
        AiMessage(
            role: AiRole.system,
            content: systemPrompt,
            timestamp: DateTime.now()),
        AiMessage(
            role: AiRole.user,
            content: '请给我一个AIYA时刻的治愈总结。',
            timestamp: DateTime.now()),
      ];
      final config = _buildConfig();

      final result = await _ai.chat(config, messages);
      return AIResponse.success(result.content);
    } catch (e) {
      return AIResponse.error('请求失败: $e');
    }
  }

  /// 热点新闻清洗
  Future<AIResponse> cleanNewsData({
    required String rawNewsData,
  }) async {
    if (!isConfigured) {
      return AIResponse.error('请先配置API Key');
    }

    try {
      final messages = [
        AiMessage(
            role: AiRole.system,
            content: CorePrompt.newsCleanerPersona,
            timestamp: DateTime.now()),
        AiMessage(
            role: AiRole.user, content: rawNewsData, timestamp: DateTime.now()),
      ];
      final config = _buildConfig();

      final result = await _ai.chat(config, messages);
      return AIResponse.success(result.content);
    } catch (e) {
      return AIResponse.error('请求失败: $e');
    }
  }

  /// 热点新闻吐槽
  Future<AIResponse> roastNews({
    required String cleanedNewsData,
  }) async {
    if (!isConfigured) {
      return AIResponse.error('请先配置API Key');
    }

    try {
      final messages = [
        AiMessage(
            role: AiRole.system,
            content: CorePrompt.newsRoastPersona,
            timestamp: DateTime.now()),
        AiMessage(
            role: AiRole.user,
            content: cleanedNewsData,
            timestamp: DateTime.now()),
      ];
      final config = _buildConfig();

      final result = await _ai.chat(config, messages);
      return AIResponse.success(result.content);
    } catch (e) {
      return AIResponse.error('请求失败: $e');
    }
  }

  /// 构建系统提示词
  String _buildSystemPrompt(String featureId, String level) {
    final feature = RoastTemplates.features[featureId];
    if (feature == null) {
      return CorePrompt.basePersona;
    }

    final levelInfo = RoastTemplates.levels[level];
    final levelText = levelInfo?.name ?? '温和 😊';

    return '''
${CorePrompt.basePersona}

${feature.promptTemplate}

吐槽强度：$levelText
''';
  }

  /// 构建 SDK 消息列表
  List<AiMessage> _buildAiMessages(
    String systemPrompt,
    String userInput,
    List<Message>? history,
  ) {
    final messages = <AiMessage>[
      AiMessage(
          role: AiRole.system,
          content: systemPrompt,
          timestamp: DateTime.now()),
    ];

    if (history != null && history.isNotEmpty) {
      for (final msg in history) {
        messages.add(AiMessage(
          role: msg.isUser ? AiRole.user : AiRole.assistant,
          content: msg.content,
          timestamp: msg.timestamp,
        ));
      }
    }

    messages.add(AiMessage(
        role: AiRole.user, content: userInput, timestamp: DateTime.now()));

    return messages;
  }
}
