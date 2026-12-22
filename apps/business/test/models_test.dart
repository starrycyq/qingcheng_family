import 'package:flutter_test/flutter_test.dart';
import 'package:business/models/business_error.dart';
import 'package:business/models/generation_state.dart';

void main() {
  group('BusinessError', () {
    test('should create error with required fields', () {
      final error = BusinessError(
        message: 'Test error',
        type: BusinessErrorType.unknown,
      );

      expect(error.message, 'Test error');
      expect(error.type, BusinessErrorType.unknown);
      expect(error.details, isNull);
      expect(error.statusCode, isNull);
    });

    test('should create error with all fields', () {
      final error = BusinessError(
        message: 'API error',
        type: BusinessErrorType.api,
        details: 'Detailed error info',
        statusCode: 500,
      );

      expect(error.message, 'API error');
      expect(error.type, BusinessErrorType.api);
      expect(error.details, 'Detailed error info');
      expect(error.statusCode, 500);
    });

    test('should format error message correctly', () {
      final error = BusinessError(
        message: 'Network error',
        type: BusinessErrorType.network,
        details: 'Connection timeout',
      );

      final formatted = error.toString();
      expect(formatted, contains('Network error'));
      expect(formatted, contains('详情: Connection timeout'));
    });

    test('should create from Exception correctly', () {
      final exception = Exception('Test exception');
      final error = BusinessError.fromException(exception);

      expect(error.message, 'Test exception');
      expect(error.type, BusinessErrorType.unknown);
      expect(error.details, contains('Exception'));
    });
  });

  group('MasterMode', () {
    test('should have all required modes', () {
      expect(MasterMode.all.length, greaterThan(0));

      final modeIds = MasterMode.all.map((m) => m.id).toSet();
      expect(modeIds, contains('business'));
      expect(modeIds, contains('emotion'));
      expect(modeIds, contains('anxiety'));
      expect(modeIds, contains('tech'));
      expect(modeIds, contains('story'));
      expect(modeIds, contains('musk'));
    });

    test('should have correct mode properties', () {
      final businessMode = MasterMode.all.firstWhere((m) => m.id == 'business');

      expect(businessMode.id, 'business');
      expect(businessMode.name, isNotEmpty);
      expect(businessMode.icon, isNotNull);
      expect(businessMode.description, isNotEmpty);
    });
  });

  group('GenerationStatus', () {
    test('should have all required statuses', () {
      expect(GenerationStatus.values.length, equals(4));
      expect(GenerationStatus.values, contains(GenerationStatus.idle));
      expect(GenerationStatus.values, contains(GenerationStatus.generating));
      expect(GenerationStatus.values, contains(GenerationStatus.done));
      expect(GenerationStatus.values, contains(GenerationStatus.error));
    });
  });

  group('FlowStep', () {
    test('should have correct step order', () {
      expect(FlowStep.values.length, equals(3));
      expect(FlowStep.values[0], FlowStep.communicator);
      expect(FlowStep.values[1], FlowStep.master);
      expect(FlowStep.values[2], FlowStep.editor);
    });
  });
}
