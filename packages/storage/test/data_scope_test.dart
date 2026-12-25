import 'package:flutter_test/flutter_test.dart';
import 'package:storage/storage.dart';

void main() {
  group('DataScope', () {
    test('enum indices are correct', () {
      expect(DataScope.private.index, 0);
      expect(DataScope.shared.index, 1);
      expect(DataScope.public.index, 2);
    });

    test('enum values contain all three scopes', () {
      expect(DataScope.values.length, 3);
      expect(DataScope.values, contains(DataScope.private));
      expect(DataScope.values, contains(DataScope.shared));
      expect(DataScope.values, contains(DataScope.public));
    });
  });

  group('QingChengStorage canAccess', () {
    late QingChengStorage storage;

    setUp(() {
      // Get a fresh instance reference.
      // Note: QingChengStorage is a singleton, so we use the existing instance.
      storage = QingChengStorage.instance;
      storage.setCurrentAppId('com.qingcheng.brain');
    });

    test('public scope always returns true for any appId', () {
      expect(storage.canAccess('com.qingcheng.brain', 'any_key', DataScope.public), isTrue);
      expect(storage.canAccess('com.unknown.app', 'any_key', DataScope.public), isTrue);
      expect(storage.canAccess('', 'any_key', DataScope.public), isTrue);
    });

    test('shared scope returns true for family member apps', () {
      expect(
        storage.canAccess('com.qingcheng.brain', 'some_key', DataScope.shared),
        isTrue,
      );
      expect(
        storage.canAccess('com.qingcheng.quicksearch', 'some_key', DataScope.shared),
        isTrue,
      );
      expect(
        storage.canAccess('com.qingcheng.translate', 'some_key', DataScope.shared),
        isTrue,
      );
      expect(
        storage.canAccess('com.qingcheng.health', 'some_key', DataScope.shared),
        isTrue,
      );
      expect(
        storage.canAccess('com.qingcheng.suiyinzi', 'some_key', DataScope.shared),
        isTrue,
      );
      expect(
        storage.canAccess('com.qingcheng.worktimer', 'some_key', DataScope.shared),
        isTrue,
      );
      expect(
        storage.canAccess('com.qingcheng.zipshare', 'some_key', DataScope.shared),
        isTrue,
      );
      expect(
        storage.canAccess('com.qingcheng.snowwhite', 'some_key', DataScope.shared),
        isTrue,
      );
      expect(
        storage.canAccess('com.qingcheng.shisheng', 'some_key', DataScope.shared),
        isTrue,
      );
      expect(
        storage.canAccess('com.qingcheng.superexecutor', 'some_key', DataScope.shared),
        isTrue,
      );
      expect(
        storage.canAccess('com.qingcheng.myphone', 'some_key', DataScope.shared),
        isTrue,
      );
      expect(
        storage.canAccess('com.qingcheng.calendar', 'some_key', DataScope.shared),
        isTrue,
      );
      expect(
        storage.canAccess('com.qingcheng.notes', 'some_key', DataScope.shared),
        isTrue,
      );
    });

    test('shared scope returns false for unknown appId', () {
      expect(
        storage.canAccess('com.unknown.app', 'some_key', DataScope.shared),
        isFalse,
      );
      expect(
        storage.canAccess('com.evil.hacker', 'some_key', DataScope.shared),
        isFalse,
      );
      expect(
        storage.canAccess('', 'some_key', DataScope.shared),
        isFalse,
      );
    });

    test('private scope returns true when appId matches currentAppId', () {
      storage.setCurrentAppId('com.qingcheng.brain');
      expect(
        storage.canAccess('com.qingcheng.brain', 'private_key', DataScope.private),
        isTrue,
      );

      storage.setCurrentAppId('com.qingcheng.notes');
      expect(
        storage.canAccess('com.qingcheng.notes', 'private_key', DataScope.private),
        isTrue,
      );
    });

    test('private scope returns false when appId does not match currentAppId', () {
      storage.setCurrentAppId('com.qingcheng.brain');
      expect(
        storage.canAccess('com.qingcheng.notes', 'private_key', DataScope.private),
        isFalse,
      );

      storage.setCurrentAppId('com.qingcheng.notes');
      expect(
        storage.canAccess('com.qingcheng.brain', 'private_key', DataScope.private),
        isFalse,
      );

      expect(
        storage.canAccess('com.unknown.app', 'private_key', DataScope.private),
        isFalse,
      );
    });
  });
}
