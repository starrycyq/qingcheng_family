import 'package:ai_sdk/ai_sdk.dart';
import '../models/business_error.dart';

/// LLM 服务 - 基于清诚 AI SDK 的统一 AI 调用层
class LLMService {
  final QingChengAI _ai = QingChengAI();
  final AiConfig _config;

  LLMService({
    required String apiKey,
    required String baseUrl,
    String model = 'deepseek-chat',
  }) : _config = AiConfig(
         provider: AiProviderType.deepseek,
         apiKey: apiKey,
         baseUrl: baseUrl,
         model: model,
       );

  /// 测试 API 连通性
  Future<ConnectivityResult> testConnectivity() async {
    try {
      final messages = [
        AiMessage(role: AiRole.user, content: 'Hi', timestamp: DateTime.now()),
      ];

      await _ai.chat(_config, messages);
      return ConnectivityResult(
        success: true,
        message: '连接成功',
        model: _config.model,
        statusCode: 200,
      );
    } catch (e) {
      return ConnectivityResult(
        success: false,
        message: '连接失败: $e',
        model: _config.model,
        statusCode: null,
      );
    }
  }

  /// 流式对话 - 核心方法
  Stream<String> chatStream({
    required List<Map<String, String>> messages,
  }) async* {
    try {
      final aiMessages = messages
          .map(
            (m) => AiMessage(
              role: _toAiRole(m['role'] ?? 'user'),
              content: m['content'] ?? '',
              timestamp: DateTime.now(),
            ),
          )
          .toList();

      final stream = _ai.chatStream(_config, aiMessages);

      await for (final result in stream) {
        yield result.content;
      }
    } catch (e) {
      if (e is BusinessError) rethrow;
      throw BusinessError.fromException(
        e is Exception ? e : Exception(e.toString()),
      );
    }
  }

  AiRole _toAiRole(String role) {
    switch (role) {
      case 'system':
        return AiRole.system;
      case 'assistant':
        return AiRole.assistant;
      default:
        return AiRole.user;
    }
  }
}

/// API 连通性测试结果
class ConnectivityResult {
  final bool success;
  final String message;
  final String model;
  final int? statusCode;

  const ConnectivityResult({
    required this.success,
    required this.message,
    required this.model,
    this.statusCode,
  });
}
