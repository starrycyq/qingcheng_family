import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:engine_bridge/engine_bridge.dart';

void main() {
  group('EngineBridgeEvent', () {
    test('pageReady 事件携带 data', () {
      final event = EngineBridgeEvent(
        type: EngineBridgeEventType.pageReady,
        data: {'appId': 'brain'},
      );
      expect(event.type, EngineBridgeEventType.pageReady);
      expect(event.data?['appId'], 'brain');
    });

    test('pageClosed 事件无 data', () {
      final event = EngineBridgeEvent(type: EngineBridgeEventType.pageClosed);
      expect(event.type, EngineBridgeEventType.pageClosed);
      expect(event.data, isNull);
    });

    test('hostChanged 事件携带 data', () {
      final event = EngineBridgeEvent(
        type: EngineBridgeEventType.hostChanged,
        data: {'hostAppId': 'ai'},
      );
      expect(event.type, EngineBridgeEventType.hostChanged);
      expect(event.data?['hostAppId'], 'ai');
    });
  });

  group('EngineBridge.handleMethodCall', () {
    late List<EngineBridgeEvent> capturedEvents;

    setUp(() {
      capturedEvents = [];
      // eventStream 是实例 getter，通过单例访问
      EngineBridge().eventStream.listen(capturedEvents.add);
    });

    test('onPageReady 回调生成正确事件', () async {
      await EngineBridge.handleMethodCall(MethodCall('onPageReady', {'appId': 'brain'}));
      expect(capturedEvents, hasLength(1));
      expect(capturedEvents.last.type, EngineBridgeEventType.pageReady);
      expect(capturedEvents.last.data?['appId'], 'brain');
    });

    test('onPageClosed 回调生成正确事件', () async {
      await EngineBridge.handleMethodCall(MethodCall('onPageClosed', null));
      expect(capturedEvents, hasLength(1));
      expect(capturedEvents.last.type, EngineBridgeEventType.pageClosed);
    });

    test('onHostChanged 回调生成正确事件', () async {
      await EngineBridge.handleMethodCall(
        MethodCall('onHostChanged', {'hostAppId': 'aiya'}),
      );
      expect(capturedEvents, hasLength(1));
      expect(capturedEvents.last.type, EngineBridgeEventType.hostChanged);
      expect(capturedEvents.last.data?['hostAppId'], 'aiya');
    });

    test('未知 method 不生成事件', () async {
      await EngineBridge.handleMethodCall(MethodCall('unknown', null));
      // 未知 method 不产生新事件
      expect(capturedEvents, hasLength(0));
    });
  });
}
