import 'package:flutter_test/flutter_test.dart';
import 'package:ipc/ipc.dart';

void main() {
  group('IpcRequest', () {
    test('should create with correct fields', () {
      final request = IpcRequest(
        id: 'test_123',
        targetApp: 'brain',
        method: 'ask',
        callerApp: 'health',
        params: {'question': 'hello'},
      );

      expect(request.id, 'test_123');
      expect(request.targetApp, 'brain');
      expect(request.method, 'ask');
      expect(request.callerApp, 'health');
      expect(request.params['question'], 'hello');
      expect(request.capabilityId, '[brain:ask]');
    });

    test('should serialize to JSON and back', () {
      final original = IpcRequest(
        id: 'req_001',
        targetApp: 'translate',
        method: 'translate',
        callerApp: 'brain',
        params: {'text': 'hello', 'target_lang': 'zh'},
      );

      final json = original.toJson();
      final restored = IpcRequest.fromJson(json);

      // Note: createdAt will differ, so we check other fields
      expect(restored.id, original.id);
      expect(restored.targetApp, original.targetApp);
      expect(restored.method, original.method);
      expect(restored.callerApp, original.callerApp);
      expect(restored.params['text'], 'hello');
      expect(restored.params['target_lang'], 'zh');
    });

    test('should handle empty params', () {
      final request = IpcRequest(
        id: 'req_002',
        targetApp: 'calendar',
        method: 'list',
        callerApp: 'brain',
      );

      expect(request.params, isEmpty);
      final json = request.toJson();
      final restored = IpcRequest.fromJson(json);
      expect(restored.params, isEmpty);
    });
  });

  group('IpcResponse', () {
    test('ok constructor should set success to true', () {
      final response = IpcResponse.ok('req_001', {'result': 'done'});
      expect(response.success, isTrue);
      expect(response.requestId, 'req_001');
      expect(response.data, {'result': 'done'});
      expect(response.error, isNull);
    });

    test('fail constructor should set success to false', () {
      final response = IpcResponse.fail('req_001', 'not found');
      expect(response.success, isFalse);
      expect(response.requestId, 'req_001');
      expect(response.error, 'not found');
      expect(response.data, isNull);
    });

    test('should serialize ok to JSON and back', () {
      final original = IpcResponse.ok('req_001', {'key': 'value'});
      final json = original.toJson();
      final restored = IpcResponse.fromJson(json);

      expect(restored.success, isTrue);
      expect(restored.requestId, 'req_001');
      expect(restored.data, {'key': 'value'});
    });

    test('should serialize fail to JSON and back', () {
      final original = IpcResponse.fail('req_001', 'timeout');
      final json = original.toJson();
      final restored = IpcResponse.fromJson(json);

      expect(restored.success, isFalse);
      expect(restored.error, 'timeout');
    });

    test('toString should be readable', () {
      final ok = IpcResponse.ok('req_001', 'data');
      final fail = IpcResponse.fail('req_002', 'error');

      expect(ok.toString(), contains('ok'));
      expect(ok.toString(), contains('req_001'));
      expect(fail.toString(), contains('fail'));
      expect(fail.toString(), contains('error'));
    });
  });

  group('IpcEvent', () {
    test('should create with correct fields', () {
      final event = IpcEvent(
        type: 'water_recorded',
        sourceApp: 'health',
        data: {'amount': 250},
      );

      expect(event.type, 'water_recorded');
      expect(event.sourceApp, 'health');
      expect(event.data['amount'], 250);
      expect(event.timestamp, isNotNull);
    });

    test('should serialize to JSON and back', () {
      final original = IpcEvent(
        type: 'expense_added',
        sourceApp: 'suiyinzi',
        data: {'amount': 100, 'category': 'food'},
      );

      final json = original.toJson();
      final restored = IpcEvent.fromJson(json);

      expect(restored.type, original.type);
      expect(restored.sourceApp, original.sourceApp);
      expect(restored.data['amount'], 100);
      expect(restored.data['category'], 'food');
    });
  });

  group('IpcException', () {
    test('IpcException should carry code and message', () {
      final ex = IpcException('test message', code: 'TEST_ERROR');
      expect(ex.code, 'TEST_ERROR');
      expect(ex.message, 'test message');
      expect(ex.toString(), contains('TEST_ERROR'));
      expect(ex.toString(), contains('test message'));
    });

    test('IpcTimeoutException should have correct code', () {
      final ex = IpcTimeoutException('brain', 'ask');
      expect(ex.code, 'TIMEOUT');
      expect(ex.toString(), contains('brain'));
      expect(ex.toString(), contains('ask'));
    });

    test('IpcCapabilityNotFoundException should have correct code', () {
      final ex = IpcCapabilityNotFoundException('[brain:unknown]');
      expect(ex.code, 'CAPABILITY_NOT_FOUND');
      expect(ex.toString(), contains('brain'));
      expect(ex.toString(), contains('unknown'));
    });
  });

  group('IpcMessageQueue', () {
    test('generateId should produce unique IDs', () {
      final ids = <String>{};
      for (var i = 0; i < 100; i++) {
        final id = IpcMessageQueue.generateId();
        expect(ids.contains(id), isFalse);
        ids.add(id);
        expect(id, startsWith('req_'));
      }
    });
  });
}
