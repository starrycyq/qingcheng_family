import 'ai_provider.dart';
import 'openai_compatible_provider.dart';

/// OpenAI 提供商
///
/// 继承自 OpenAICompatibleProvider，使用相同的 API 格式
class OpenAiProvider extends OpenAICompatibleProvider {
  OpenAiProvider()
    : super(AiProviderType.openai, 'OpenAI');
}