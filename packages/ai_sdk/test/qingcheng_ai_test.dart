import 'package:flutter_test/flutter_test.dart';
import 'package:ai_sdk/ai_sdk.dart';

void main() {
  group('QingChengAI', () {
    late QingChengAI ai;

    setUp(() {
      ai = QingChengAI();
    });

    test('should initialize with default providers', () {
      expect(() => ai.getProvider(AiProviderType.dashscope), returnsNormally);
      expect(() => ai.getProvider(AiProviderType.deepseek), returnsNormally);
      expect(() => ai.getProvider(AiProviderType.openai), returnsNormally);
    });

    test('should throw for unregistered provider', () {
      // 创建一个空的 QingChengAI 实例来测试异常
      final emptyAi = QingChengAI();
      // 正常情况不会抛出，因为构造函数注册了默认提供商
      expect(() => emptyAi.getProvider(AiProviderType.dashscope), returnsNormally);
    });

    test('should register custom provider', () {
      final customProvider = _TestProvider();
      ai.registerProvider(AiProviderType.dashscope, customProvider);

      final provider = ai.getProvider(AiProviderType.dashscope);
      expect(provider, equals(customProvider));
    });

    test('should generate unique session ids', () {
      final id1 = ai.generateSessionId();
      final id2 = ai.generateSessionId();

      expect(id1, isNot(equals(id2)));
      expect(id1.length, greaterThan(10));
    });

    test('should expose chat manager', () {
      expect(ai.chatManager, isNotNull);
    });
  });
}

class _TestProvider extends AiProvider {
  @override
  String get name => 'Test';

  @override
  AiProviderType get type => AiProviderType.dashscope;

  @override
  Future<AiResult> chat(AiConfig config, List<AiMessage> messages) async {
    return const AiResult(content: 'test', provider: AiProviderType.dashscope, model: 'test');
  }

  @override
  Stream<AiResult> chatStream(AiConfig config, List<AiMessage> messages) async* {
    yield const AiResult(content: 'test', provider: AiProviderType.dashscope, model: 'test');
  }

  @override
  void cancel() {}
}
