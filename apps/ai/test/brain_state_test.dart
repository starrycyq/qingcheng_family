import 'package:flutter_test/flutter_test.dart';
import 'package:ai_sdk/ai_sdk.dart';
import 'package:capability/capability.dart';

import 'package:ai/state/brain_state.dart';

void main() {
  group('BrainState', () {
    late BrainState brainState;
    late QingChengAI ai;
    late CapabilityRegistry registry;

    setUp(() {
      ai = QingChengAI();
      registry = CapabilityRegistry.instance;
      brainState = BrainState(ai, registry);
    });

    test('should initialize with default values', () {
      expect(brainState.messages, isEmpty);
      expect(brainState.isGenerating, isFalse);
      expect(brainState.currentSessionId, isNull);
    });

    test('should clear chat', () {
      brainState.clearChat();
      expect(brainState.messages, isEmpty);
      expect(brainState.currentSessionId, isNull);
    });

    test('should stop generating', () {
      brainState.stopGenerating();
      expect(brainState.isGenerating, isFalse);
    });
  });
}