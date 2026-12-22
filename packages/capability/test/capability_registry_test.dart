import 'package:flutter_test/flutter_test.dart';
import 'package:capability/capability.dart';

class TestHandler extends CapabilityHandler {
  @override
  String get app => 'test';

  @override
  CapabilityIdentifier get identifier => const CapabilityIdentifier(
    app: 'test',
    action: 'echo',
    description: '回显测试',
  );

  @override
  String get description => '回显测试能力';

  @override
  Future<CapabilityResult> handle(Map<String, dynamic> params) async {
    return CapabilityResult.success(params['message']);
  }
}

class ErrorHandler extends CapabilityHandler {
  @override
  String get app => 'test';

  @override
  CapabilityIdentifier get identifier => const CapabilityIdentifier(
    app: 'test',
    action: 'error',
    description: '错误测试',
  );

  @override
  String get description => '错误测试能力';

  @override
  Future<CapabilityResult> handle(Map<String, dynamic> params) async {
    throw Exception('测试错误');
  }
}

void main() {
  group('CapabilityRegistry', () {
    late CapabilityRegistry registry;

    setUp(() {
      // 通过反射重置单例（测试需要）
      registry = CapabilityRegistry.instance;
    });

    test('should register and invoke capability', () async {
      final handler = TestHandler();
      registry.register(handler);

      final result = await registry.invoke('test:echo', {'message': 'hello'});

      expect(result.success, isTrue);
      expect(result.data, 'hello');
    });

    test('should return error for unregistered capability', () async {
      final result = await registry.invoke('test:unknown', {});

      expect(result.success, isFalse);
      expect(result.error, contains('未注册'));
    });

    test('should handle execution errors', () async {
      final handler = ErrorHandler();
      registry.register(handler);

      final result = await registry.invoke('test:error', {});

      expect(result.success, isFalse);
      expect(result.error, contains('测试错误'));
    });

    test('should unregister capability', () async {
      final handler = TestHandler();
      registry.register(handler);
      registry.unregister('test:echo');

      final result = await registry.invoke('test:echo', {});
      expect(result.success, isFalse);
    });

    test('should batch register handlers', () {
      registry.registerAll([TestHandler(), ErrorHandler()]);

      expect(registry.hasCapability('test:echo'), isTrue);
      expect(registry.hasCapability('test:error'), isTrue);
    });

    test('should invoke by identifier', () async {
      final handler = TestHandler();
      registry.register(handler);

      final result = await registry.invokeCapability(
        const CapabilityIdentifier(
          app: 'test',
          action: 'echo',
          description: '',
        ),
        {'message': 'world'},
      );

      expect(result.success, isTrue);
      expect(result.data, 'world');
    });
  });
}
