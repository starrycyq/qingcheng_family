import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:storage/storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('QingChengStorage', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      await QingChengStorage.instance.init();
    });

    tearDown(() async {
      await QingChengStorage.instance.dispose();
    });

    test('should check access permissions', () {
      final storage = QingChengStorage.instance;
      storage.setCurrentAppId('test_app');

      expect(storage.canAccess('test_app', 'key', DataScope.private), isTrue);
      expect(storage.canAccess('other_app', 'key', DataScope.private), isFalse);
      expect(storage.canAccess('other_app', 'key', DataScope.public), isTrue);
    });

    test('should identify family members', () {
      final storage = QingChengStorage.instance;

      expect(
        storage.canAccess('com.qingcheng.brain', 'key', DataScope.shared),
        isTrue,
      );
      expect(
        storage.canAccess('unknown_app', 'key', DataScope.shared),
        isFalse,
      );
    });

    test('should set and get config', () async {
      final storage = QingChengStorage.instance;
      await storage.setConfig('test_key', 'test_value');
      expect(storage.getConfig('test_key'), 'test_value');
    });
  });

  group('FamilyStorage', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      await QingChengStorage.instance.init();
    });

    tearDown(() async {
      await QingChengStorage.instance.dispose();
    });

    test('should save and retrieve shared config', () async {
      await FamilyStorage.setSharedConfig('theme', 'dark');
      expect(FamilyStorage.getSharedConfig('theme'), 'dark');
    });
  });
}
