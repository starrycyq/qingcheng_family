import 'package:flutter_test/flutter_test.dart';
import 'package:reminder/reminder.dart';

void main() {
  group('ReminderType Tests', () {
    test('ReminderType values should have correct properties', () {
      expect(ReminderType.MEDICINE.id, equals('medicine'));
      expect(ReminderType.MEDICINE.displayName, equals('吃药提醒'));
      expect(ReminderType.SIT.id, equals('sit'));
      expect(ReminderType.SLEEP.id, equals('sleep'));
      expect(ReminderType.PERIOD.id, equals('period'));
      expect(ReminderType.EYE.id, equals('eye'));
      expect(ReminderType.WATER.id, equals('water'));
    });

    test('ReminderType.fromId should return correct type', () {
      expect(ReminderType.fromId('medicine'), equals(ReminderType.MEDICINE));
      expect(ReminderType.fromId('sit'), equals(ReminderType.SIT));
      expect(ReminderType.fromId('invalid'), isNull);
    });

    test('ReminderType.fromIndex should return correct type', () {
      expect(ReminderType.fromIndex(0), equals(ReminderType.MEDICINE));
      expect(ReminderType.fromIndex(1), equals(ReminderType.SIT));
      expect(ReminderType.fromIndex(-1), isNull);
      expect(ReminderType.fromIndex(100), isNull);
    });
  });

  group('ReminderConfig Tests', () {
    test('ReminderConfig should create with default values', () {
      final config = ReminderConfig(type: ReminderType.MEDICINE);
      
      expect(config.type, equals(ReminderType.MEDICINE));
      expect(config.enabled, isTrue);
      expect(config.hour, equals(8));
      expect(config.minute, equals(0));
      expect(config.repeatType, equals(ReminderRepeatType.DAILY));
    });

    test('ReminderConfig should serialize to JSON correctly', () {
      final config = ReminderConfig(
        type: ReminderType.MEDICINE,
        hour: 9,
        minute: 30,
        enabled: true,
      );
      
      final json = config.toJson();
      
      expect(json['type'], equals('medicine'));
      expect(json['hour'], equals(9));
      expect(json['minute'], equals(30));
      expect(json['enabled'], isTrue);
    });

    test('ReminderConfig should deserialize from JSON correctly', () {
      final json = {
        'type': 'medicine',
        'hour': 10,
        'minute': 15,
        'enabled': false,
      };
      
      final config = ReminderConfig.fromJson(json);
      
      expect(config.type, equals(ReminderType.MEDICINE));
      expect(config.hour, equals(10));
      expect(config.minute, equals(15));
      expect(config.enabled, isFalse);
    });

    test('ReminderConfig.copyWith should create correct copy', () {
      final config = ReminderConfig(type: ReminderType.MEDICINE);
      final copy = config.copyWith(hour: 15, minute: 30);
      
      expect(copy.type, equals(ReminderType.MEDICINE));
      expect(copy.hour, equals(15));
      expect(copy.minute, equals(30));
    });

    test('ReminderConfig.defaultFor should create correct default config', () {
      final config = ReminderConfig.defaultFor(ReminderType.MEDICINE);
      
      expect(config.type, equals(ReminderType.MEDICINE));
      expect(config.title, equals(ReminderType.MEDICINE.defaultTitle));
      expect(config.body, equals(ReminderType.MEDICINE.defaultBody));
    });
  });

  group('ReminderUtils Tests', () {
    test('formatTime should format time correctly', () {
      expect(ReminderUtils.formatTime(8, 30), equals('08:30'));
      expect(ReminderUtils.formatTime(12, 5), equals('12:05'));
      expect(ReminderUtils.formatTime(23, 59), equals('23:59'));
    });

    test('formatDuration should format duration correctly', () {
      expect(ReminderUtils.formatDuration(const Duration(hours: 2, minutes: 30)), equals('2小时30分钟'));
      expect(ReminderUtils.formatDuration(const Duration(minutes: 45)), equals('45分钟'));
      expect(ReminderUtils.formatDuration(const Duration(seconds: 30)), equals('30秒'));
      expect(ReminderUtils.formatDuration(Duration.zero), equals('0秒'));
    });

    test('getSoundFileName should return correct file names', () {
      expect(ReminderUtils.getSoundFileName(ReminderType.MEDICINE), equals('medicine_reminder'));
      expect(ReminderUtils.getSoundFileName(ReminderType.SIT), equals('sit_reminder'));
      expect(ReminderUtils.getSoundFileName(ReminderType.SLEEP), equals('sleep_reminder'));
    });

    test('getVibrationPattern should return non-empty patterns', () {
      for (final type in ReminderType.values) {
        final pattern = ReminderUtils.getVibrationPattern(type);
        expect(pattern.isNotEmpty, isTrue);
      }
    });

    test('isValidTime should validate time correctly', () {
      expect(ReminderUtils.isValidTime(8, 30), isTrue);
      expect(ReminderUtils.isValidTime(23, 59), isTrue);
      expect(ReminderUtils.isValidTime(0, 0), isTrue);
      expect(ReminderUtils.isValidTime(24, 0), isFalse);
      expect(ReminderUtils.isValidTime(12, 60), isFalse);
      expect(ReminderUtils.isValidTime(-1, 30), isFalse);
    });

    test('isValidInterval should validate interval correctly', () {
      expect(ReminderUtils.isValidInterval(15), isTrue);
      expect(ReminderUtils.isValidInterval(60), isTrue);
      expect(ReminderUtils.isValidInterval(0), isFalse);
      expect(ReminderUtils.isValidInterval(-5), isFalse);
    });

    test('getDefaultConfig should create config for each type', () {
      for (final type in ReminderType.values) {
        final config = ReminderUtils.getDefaultConfig(type);
        expect(config.type, equals(type));
        expect(config.title.isNotEmpty, isTrue);
        expect(config.body.isNotEmpty, isTrue);
      }
    });
  });

  group('ReminderRepeatType Tests', () {
    test('ReminderRepeatType should have all expected values', () {
      expect(ReminderRepeatType.values.length, equals(5));
      expect(ReminderRepeatType.values, contains(ReminderRepeatType.NONE));
      expect(ReminderRepeatType.values, contains(ReminderRepeatType.DAILY));
      expect(ReminderRepeatType.values, contains(ReminderRepeatType.WEEKLY));
      expect(ReminderRepeatType.values, contains(ReminderRepeatType.MONTHLY));
      expect(ReminderRepeatType.values, contains(ReminderRepeatType.CUSTOM_INTERVAL));
    });
  });

  group('ReminderPriority Tests', () {
    test('ReminderPriority should have all expected values', () {
      expect(ReminderPriority.values.length, equals(4));
      expect(ReminderPriority.values, contains(ReminderPriority.LOW));
      expect(ReminderPriority.values, contains(ReminderPriority.DEFAULT));
      expect(ReminderPriority.values, contains(ReminderPriority.HIGH));
      expect(ReminderPriority.values, contains(ReminderPriority.MAX));
    });
  });
}