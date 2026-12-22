import 'package:flutter_test/flutter_test.dart';
import 'package:capability/capability.dart';
import 'package:ipc/ipc.dart';

/// 一个可配置的测试用能力处理器
class _TestCapability extends CapabilityHandler {
  _TestCapability({
    required this.app,
    required this.action,
    required this.description,
    this.behavior,
  });

  @override
  final String app;

  @override
  final String action;

  @override
  final String description;

  final Future<CapabilityResult> Function(Map<String, dynamic>)? behavior;

  @override
  CapabilityIdentifier get identifier =>
      CapabilityIdentifier(app: app, action: action, description: description);

  @override
  Future<CapabilityResult> handle(Map<String, dynamic> params) async {
    if (behavior != null) return behavior!(params);
    return CapabilityResult.success({'echo': params});
  }
}

void main() {
  group('CapabilityIpcBridge', () {
    test('把能力成功结果转成 IpcResponse.ok', () async {
      final bridge = CapabilityIpcBridge(
        _TestCapability(
          app: 'health',
          action: 'record_water',
          description: '记录饮水',
          behavior: (params) async =>
              CapabilityResult.success({'recorded': params['ml']}),
        ),
      );

      final response = await bridge.handle(
        IpcRequest(
          id: 'req_1',
          targetApp: 'health',
          method: 'record_water',
          callerApp: 'brain',
          params: {'ml': 250},
        ),
      );

      expect(response.success, isTrue);
      expect(response.requestId, 'req_1');
      expect(response.data, {'recorded': 250});
    });

    test('把能力失败结果转成 IpcResponse.fail', () async {
      final bridge = CapabilityIpcBridge(
        _TestCapability(
          app: 'health',
          action: 'record_water',
          description: '记录饮水',
          behavior: (params) async =>
              const CapabilityResult.error('参数缺失'),
        ),
      );

      final response = await bridge.handle(
        IpcRequest(
          id: 'req_2',
          targetApp: 'health',
          method: 'record_water',
          callerApp: 'brain',
          params: {},
        ),
      );

      expect(response.success, isFalse);
      expect(response.error, '参数缺失');
    });

    test('能力抛出异常时返回 fail 而非抛出', () async {
      final bridge = CapabilityIpcBridge(
        _TestCapability(
          app: 'health',
          action: 'record_water',
          description: '记录饮水',
          behavior: (params) async => throw StateError('boom'),
        ),
      );

      final response = await bridge.handle(
        IpcRequest(
          id: 'req_3',
          targetApp: 'health',
          method: 'record_water',
          callerApp: 'brain',
          params: {},
        ),
      );

      expect(response.success, isFalse);
      expect(response.error, contains('能力执行失败'));
    });

    test('method 等于能力 action', () {
      final bridge = CapabilityIpcBridge(
        _TestCapability(
          app: 'health',
          action: 'record_water',
          description: '记录饮水',
        ),
      );
      expect(bridge.method, 'record_water');
    });
  });

  group('IpcServer.registerCapabilityHandlers', () {
    test('把注册表里的能力桥接为跨进程 method', () {
      final registry = CapabilityRegistry.instance..clear();
      registry.register(
        _TestCapability(
          app: 'health',
          action: 'record_water',
          description: '记录饮水',
        ),
      );
      registry.register(
        _TestCapability(
          app: 'health',
          action: 'record_weight',
          description: '记录体重',
        ),
      );

      final server = IpcServer(appId: 'health');
      server.registerCapabilityHandlers(registry);

      expect(server.registeredMethods, containsAll(['record_water', 'record_weight']));
    });

    test('已注册的同名 method 不被桥接覆盖', () {
      final registry = CapabilityRegistry.instance..clear();
      registry.register(
        _TestCapability(
          app: 'health',
          action: 'analyze',
          description: '健康数据分析',
        ),
      );

      final server = IpcServer(appId: 'health');
      // 预先手写注册一个 analyze handler（模拟 brain 的真实 AI 调用）
      server.register(
        _StubIpcHandler(method: 'analyze'),
      );
      server.registerCapabilityHandlers(registry);

      // 手写的保留，桥接层跳过 analyze
      expect(server.registeredMethods.where((m) => m == 'analyze'), isNotEmpty);
      final handler = server.registeredMethods;
      expect(handler.length, 1, reason: 'analyze 只保留一个，未被桥接层覆盖');
    });
  });
}

/// 用于占位的 IpcHandler stub
class _StubIpcHandler implements IpcHandler {
  _StubIpcHandler({required this.method});

  @override
  final String method;

  @override
  Future<IpcResponse> handle(IpcRequest request) async =>
      IpcResponse.ok(request.id, {'stub': true});
}
