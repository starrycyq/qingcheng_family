import 'dart:async';

/// AI提供商类型
enum AiProviderType {
  dashscope('通义千问'),
  deepseek('DeepSeek'),
  openai('OpenAI'),
  zhipu('智谱清言'),
  moonshot('月之暗面'),
  baichuan('百川智能'),
  xunfei('讯飞星火'),
  hunyuan('腾讯混元');

  final String displayName;
  const AiProviderType(this.displayName);
}

/// AI消息角色
enum AiRole {
  system,
  user,
  assistant,
}

/// AI消息
class AiMessage {
  final AiRole role;
  final String content;
  final DateTime timestamp;
  final bool isStreaming;

  const AiMessage({
    required this.role,
    required this.content,
    required this.timestamp,
    this.isStreaming = false,
  });

  AiMessage copyWith({String? content, bool? isStreaming}) => AiMessage(
        role: role,
        content: content ?? this.content,
        timestamp: timestamp,
        isStreaming: isStreaming ?? this.isStreaming,
      );

  Map<String, String> toApiFormat() => {
        'role': role.name,
        'content': content,
      };
}

/// AI配置
class AiConfig {
  final AiProviderType provider;
  final String apiKey;
  final String model;
  final String baseUrl;
  final double temperature;
  final int maxTokens;
  final String? systemPrompt;

  const AiConfig({
    required this.provider,
    required this.apiKey,
    required this.model,
    required this.baseUrl,
    this.temperature = 0.7,
    this.maxTokens = 4096,
    this.systemPrompt,
  });

  AiConfig copyWith({
    AiProviderType? provider,
    String? apiKey,
    String? model,
    String? baseUrl,
    double? temperature,
    int? maxTokens,
    String? systemPrompt,
  }) {
    return AiConfig(
      provider: provider ?? this.provider,
      apiKey: apiKey ?? this.apiKey,
      model: model ?? this.model,
      baseUrl: baseUrl ?? this.baseUrl,
      temperature: temperature ?? this.temperature,
      maxTokens: maxTokens ?? this.maxTokens,
      systemPrompt: systemPrompt ?? this.systemPrompt,
    );
  }
}

/// AI调用结果
class AiResult {
  final String content;
  final AiProviderType provider;
  final String model;
  final int? promptTokens;
  final int? completionTokens;
  final Duration? elapsed;

  const AiResult({
    required this.content,
    required this.provider,
    required this.model,
    this.promptTokens,
    this.completionTokens,
    this.elapsed,
  });
}

/// AI提供商抽象接口
abstract class AiProvider {
  AiProviderType get type;
  String get name;

  /// 同步调用
  Future<AiResult> chat(AiConfig config, List<AiMessage> messages);

  /// 流式调用
  Stream<AiResult> chatStream(AiConfig config, List<AiMessage> messages);

  /// 停止当前请求
  void cancel();
}
