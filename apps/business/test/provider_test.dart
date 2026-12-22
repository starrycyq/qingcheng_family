import 'package:flutter_test/flutter_test.dart';
import 'package:business/providers/business_provider.dart';
import 'package:business/models/generation_state.dart';

void main() {
  group('BusinessProvider', () {
    late BusinessProvider provider;

    setUp(() {
      provider = BusinessProvider();
    });

    tearDown(() {
      provider.dispose();
    });

    test('should initialize with default values', () {
      expect(provider.isGenerating, isFalse);
      expect(provider.useDemoMode, isTrue);
      expect(provider.status, GenerationStatus.idle);
      expect(provider.currentOutput, isEmpty);
      expect(provider.errorMessage, isEmpty);
      expect(provider.currentStep, FlowStep.communicator);
    });

    test('should set mode correctly', () {
      final newMode = MasterMode.all.firstWhere((m) => m.id == 'emotion');
      provider.setMode(newMode);
      expect(provider.currentMode.id, 'emotion');
    });

    test('should start flow at communicator step', () {
      provider.startFlow();
      expect(provider.currentStep, FlowStep.communicator);
      expect(provider.status, GenerationStatus.idle);
      expect(provider.currentOutput, isEmpty);
    });

    test('should not proceed without output', () {
      expect(provider.canProceed, isFalse);
    });

    test('should reset all correctly', () {
      provider.resetAll();
      expect(provider.currentStep, FlowStep.communicator);
      expect(provider.status, GenerationStatus.idle);
      expect(provider.currentOutput, isEmpty);
      expect(provider.errorMessage, isEmpty);
      expect(provider.communicatorMessages, isEmpty);
      expect(provider.masterOutput, isEmpty);
      expect(provider.editorOutput, isEmpty);
    });

    test('should get step title correctly', () {
      expect(provider.stepTitle, contains('沟通师'));
    });

    test('should communicator chat in demo mode', () async {
      await provider.communicatorChat('Hello');

      expect(provider.communicatorOutput, isNotEmpty);
      expect(provider.status, GenerationStatus.done);
      expect(provider.communicatorMessages.length, 2);
      expect(provider.communicatorMessages[0]['role'], 'user');
      expect(provider.communicatorMessages[1]['role'], 'assistant');
    });

    test('should master generate in demo mode', () async {
      await provider.masterGenerate();

      expect(provider.masterOutput, isNotEmpty);
      expect(provider.status, GenerationStatus.done);
    });

    test('should editor refine in demo mode', () async {
      await provider.masterGenerate();

      await provider.editorRefine();

      expect(provider.editorOutput, isNotEmpty);
      expect(provider.status, GenerationStatus.done);
      expect(provider.editorOutput, contains('精修'));
    });
  });
}
