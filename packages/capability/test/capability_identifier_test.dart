import 'package:flutter_test/flutter_test.dart';
import 'package:capability/capability.dart';

void main() {
  group('CapabilityIdentifier', () {
    test('should create identifier with correct id', () {
      const id = CapabilityIdentifier(
        app: 'travel',
        action: 'searchPoi',
        description: '搜索景点',
      );

      expect(id.id, '[travel:searchPoi]');
      expect(id.registryKey, 'travel:searchPoi');
      expect(id.app, 'travel');
      expect(id.action, 'searchPoi');
    });

    test('should parse identifier from text', () {
      final id = CapabilityIdentifier.parse('[travel:searchPoi]');
      expect(id, isNotNull);
      expect(id!.app, 'travel');
      expect(id.action, 'searchPoi');
    });

    test('should return null for invalid text', () {
      final id = CapabilityIdentifier.parse('invalid');
      expect(id, isNull);
    });

    test('should parse all identifiers from text', () {
      final ids = CapabilityIdentifier.parseAll(
        '[travel:searchPoi] 和 [ai:chat] 以及 [health:recordWater]',
      );
      expect(ids.length, 3);
      expect(ids[0].app, 'travel');
      expect(ids[1].app, 'ai');
      expect(ids[2].app, 'health');
    });

    test('should support equality', () {
      const id1 = CapabilityIdentifier(
        app: 'travel',
        action: 'search',
        description: 'd1',
      );
      const id2 = CapabilityIdentifier(
        app: 'travel',
        action: 'search',
        description: 'd2',
      );
      const id3 = CapabilityIdentifier(
        app: 'travel',
        action: 'other',
        description: 'd1',
      );

      expect(id1, equals(id2));
      expect(id1, isNot(equals(id3)));
      expect(id1.hashCode, equals(id2.hashCode));
    });
  });
}
