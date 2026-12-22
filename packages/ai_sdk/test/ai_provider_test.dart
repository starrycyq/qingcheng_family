import 'package:flutter_test/flutter_test.dart';
import 'package:ai_sdk/ai_sdk.dart';

void main() {
  group('AiMessage', () {
    test('should create message with correct properties', () {
      final msg = AiMessage(
        role: AiRole.user,
        content: 'Hello',
        timestamp: DateTime(2024, 1, 1),
      );

      expect(msg.role, AiRole.user);
      expect(msg.content, 'Hello');
      expect(msg.isStreaming, isFalse);
    });

    test('should copy with new content', () {
      final msg = AiMessage(
        role: AiRole.assistant,
        content: 'Hello',
        timestamp: DateTime(2024, 1, 1),
      );

      final updated = msg.copyWith(content: 'World', isStreaming: true);

      expect(updated.content, 'World');
      expect(updated.isStreaming, isTrue);
      expect(updated.role, AiRole.assistant);
    });

    test('should convert to API format', () {
      final msg = AiMessage(
        role: AiRole.system,
        content: 'You are helpful',
        timestamp: DateTime(2024, 1, 1),
      );

      final api = msg.toApiFormat();
      expect(api['role'], 'system');
      expect(api['content'], 'You are helpful');
    });
  });

  group('AiConfig', () {
    test('should create config with defaults', () {
      const config = AiConfig(
        provider: AiProviderType.dashscope,
        apiKey: 'test-key',
        model: 'qwen-turbo',
        baseUrl: 'https://dashscope.aliyuncs.com',
      );

      expect(config.provider, AiProviderType.dashscope);
      expect(config.temperature, 0.7);
      expect(config.maxTokens, 4096);
      expect(config.systemPrompt, isNull);
    });

    test('should create config with custom values', () {
      const config = AiConfig(
        provider: AiProviderType.deepseek,
        apiKey: 'key',
        model: 'deepseek-chat',
        baseUrl: 'https://api.deepseek.com',
        temperature: 0.5,
        maxTokens: 2048,
        systemPrompt: 'Be concise',
      );

      expect(config.temperature, 0.5);
      expect(config.maxTokens, 2048);
      expect(config.systemPrompt, 'Be concise');
    });
  });

  group('AiResult', () {
    test('should create result with all fields', () {
      const result = AiResult(
        content: 'Response',
        provider: AiProviderType.openai,
        model: 'gpt-4',
        promptTokens: 10,
        completionTokens: 20,
        elapsed: Duration(milliseconds: 500),
      );

      expect(result.content, 'Response');
      expect(result.provider, AiProviderType.openai);
      expect(result.promptTokens, 10);
      expect(result.completionTokens, 20);
    });
  });

  group('AiProviderType', () {
    test('should have correct display names', () {
      expect(AiProviderType.dashscope.displayName, '通义千问');
      expect(AiProviderType.deepseek.displayName, 'DeepSeek');
      expect(AiProviderType.openai.displayName, 'OpenAI');
    });
  });
}
