import 'package:flutter_test/flutter_test.dart';
import 'package:capability/capability.dart';

void main() {
  group('CapabilityIdentifier', () {
    test('should create with app, action, description', () {
      const id = CapabilityIdentifier(
        app: 'brain',
        action: 'ask',
        description: '向AI提问',
      );
      expect(id.app, 'brain');
      expect(id.action, 'ask');
      expect(id.description, '向AI提问');
    });

    test('id should format as [app:action]', () {
      const id = CapabilityIdentifier(
        app: 'health',
        action: 'record_water',
        description: '记录饮水',
      );
      expect(id.id, '[health:record_water]');
    });

    test('registryKey should format as app:action', () {
      const id = CapabilityIdentifier(
        app: 'health',
        action: 'record_water',
        description: '记录饮水',
      );
      expect(id.registryKey, 'health:record_water');
    });

    test('should be equal when app and action match', () {
      const id1 = CapabilityIdentifier(
        app: 'brain',
        action: 'ask',
        description: '提问',
      );
      const id2 = CapabilityIdentifier(
        app: 'brain',
        action: 'ask',
        description: '不同的描述',
      );
      expect(id1, equals(id2));
    });

    test('should not be equal when app differs', () {
      const id1 = CapabilityIdentifier(
        app: 'brain',
        action: 'ask',
        description: '提问',
      );
      const id2 = CapabilityIdentifier(
        app: 'health',
        action: 'ask',
        description: '提问',
      );
      expect(id1, isNot(equals(id2)));
    });

    test('should not be equal when action differs', () {
      const id1 = CapabilityIdentifier(
        app: 'brain',
        action: 'ask',
        description: '提问',
      );
      const id2 = CapabilityIdentifier(
        app: 'brain',
        action: 'think',
        description: '提问',
      );
      expect(id1, isNot(equals(id2)));
    });

    test('parse should extract from [app:action]', () {
      final id = CapabilityIdentifier.parse('[brain:think]');
      expect(id, isNotNull);
      expect(id!.app, 'brain');
      expect(id!.action, 'think');
    });

    test('parse should return null for invalid format', () {
      expect(CapabilityIdentifier.parse('brain:think'), isNull);
      expect(CapabilityIdentifier.parse('nope'), isNull);
    });

    test('parseAll should extract multiple identifiers', () {
      const text = '可用: [brain:ask] 和 [health:record_water]';
      final ids = CapabilityIdentifier.parseAll(text);
      expect(ids.length, 2);
      expect(ids[0].app, 'brain');
      expect(ids[0].action, 'ask');
      expect(ids[1].app, 'health');
      expect(ids[1].action, 'record_water');
    });

    test('toString should return id', () {
      const id = CapabilityIdentifier(
        app: 'brain',
        action: 'ask',
        description: '提问',
      );
      expect(id.toString(), '[brain:ask]');
    });
  });

  group('CapabilityResult', () {
    test('success constructor should set success=true', () {
      const result = CapabilityResult.success('data');
      expect(result.success, isTrue);
      expect(result.data, 'data');
      expect(result.error, isNull);
    });

    test('success without data should work', () {
      const result = CapabilityResult.success();
      expect(result.success, isTrue);
      expect(result.data, isNull);
    });

    test('error constructor should set success=false', () {
      const result = CapabilityResult.error('something went wrong');
      expect(result.success, isFalse);
      expect(result.error, 'something went wrong');
      expect(result.data, isNull);
    });

    test('fromMap should parse success response', () {
      final result = CapabilityResult.fromMap({
        'success': true,
        'data': {'key': 'value'},
      });
      expect(result.success, isTrue);
      expect(result.data, {'key': 'value'});
    });

    test('fromMap should parse error response', () {
      final result = CapabilityResult.fromMap({
        'success': false,
        'error': 'not found',
      });
      expect(result.success, isFalse);
      expect(result.error, 'not found');
    });
  });

  group('CapabilityRegistry', () {
    test('should be singleton', () {
      final r1 = CapabilityRegistry.instance;
      final r2 = CapabilityRegistry.instance;
      expect(identical(r1, r2), isTrue);
    });

    test('should register and retrieve handler', () {
      final registry = CapabilityRegistry.instance;
      registry.clear();

      final handler = _TestHandler();
      registry.register(handler);

      expect(registry.hasCapability('test:echo'), isTrue);
      expect(registry.getByApp('test').length, 1);
      expect(registry.allIdentifiers.length, 1);

      registry.clear();
    });

    test('should invoke registered handler', () async {
      final registry = CapabilityRegistry.instance;
      registry.clear();

      registry.register(_TestHandler());
      final result = await registry.invoke('test:echo', {'msg': 'hello'});

      expect(result.success, isTrue);
      expect(result.data, {'echo': 'hello'});

      registry.clear();
    });

    test('should return error for unregistered capability', () async {
      final registry = CapabilityRegistry.instance;
      registry.clear();

      final result = await registry.invoke('nonexistent:action', {});
      expect(result.success, isFalse);
      expect(result.error, contains('未注册'));

      registry.clear();
    });

    test('should catch handler exception', () async {
      final registry = CapabilityRegistry.instance;
      registry.clear();

      registry.register(_FailingHandler());
      final result = await registry.invoke('test:fail', {});

      expect(result.success, isFalse);
      expect(result.error, contains('能力执行失败'));

      registry.clear();
    });

    test('should unregister handler', () {
      final registry = CapabilityRegistry.instance;
      registry.clear();

      registry.register(_TestHandler());
      expect(registry.hasCapability('test:echo'), isTrue);

      registry.unregister('test:echo');
      expect(registry.hasCapability('test:echo'), isFalse);

      registry.clear();
    });

    test('should register multiple handlers at once', () {
      final registry = CapabilityRegistry.instance;
      registry.clear();

      registry.registerAll([_TestHandler(), _FailingHandler()]);
      expect(registry.allHandlers.length, 2);

      registry.clear();
    });
  });
}

class _TestHandler extends CapabilityHandler {
  @override
  String get app => 'test';

  @override
  CapabilityIdentifier get identifier => const CapabilityIdentifier(
        app: 'test',
        action: 'echo',
        description: '测试回显',
      );

  @override
  String get description => '测试回显';

  @override
  Future<CapabilityResult> handle(Map<String, dynamic> params) async {
    return CapabilityResult.success({'echo': params['msg']});
  }
}

class _FailingHandler extends CapabilityHandler {
  @override
  String get app => 'test';

  @override
  CapabilityIdentifier get identifier => const CapabilityIdentifier(
        app: 'test',
        action: 'fail',
        description: '必定失败',
      );

  @override
  String get description => '必定失败';

  @override
  Future<CapabilityResult> handle(Map<String, dynamic> params) async {
    throw Exception('intentional failure');
  }
}
