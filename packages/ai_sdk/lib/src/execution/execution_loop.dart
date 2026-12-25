import 'package:capability/capability.dart';
import '../providers/ai_provider.dart';

class ParsedCapability {
  const ParsedCapability({
    required this.app,
    required this.action,
    this.params,
  });

  factory ParsedCapability.fromIdentifier(CapabilityIdentifier id) {
    return ParsedCapability(app: id.app, action: id.action);
  }

  factory ParsedCapability.parse(String text) {
    final id = CapabilityIdentifier.parse(text);
    if (id == null) {
      return const ParsedCapability(app: '', action: '');
    }
    return ParsedCapability.fromIdentifier(id);
  }

  final String app;
  final String action;
  final Map<String, dynamic>? params;

  @override
  String toString() => '[$app:$action]';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ParsedCapability && app == other.app && action == other.action;

  @override
  int get hashCode => Object.hash(app, action);

  static List<ParsedCapability> parseAll(String text) {
    return CapabilityIdentifier.parseAll(text)
        .map(ParsedCapability.fromIdentifier)
        .where((c) => c.app.isNotEmpty && c.action.isNotEmpty)
        .toList();
  }
}

class ExecutionResult {
  const ExecutionResult({
    required this.userOutput,
    this.executedCapabilities = const [],
    this.errors = const [],
    this.rounds = 0,
  });

  final String userOutput;
  final List<ParsedCapability> executedCapabilities;
  final List<String> errors;
  final int rounds;
}

class ExecutionLoop {
  ExecutionLoop({
    required AiProvider provider,
    required AiConfig config,
    required Future<String?> Function(ParsedCapability capability)
    onCapabilityCall,
    this.maxRounds = 5,
  }) : _provider = provider,
       _config = config,
       _onCapabilityCall = onCapabilityCall;

  final AiProvider _provider;
  final AiConfig _config;
  final Future<String?> Function(ParsedCapability capability) _onCapabilityCall;
  final int maxRounds;

  Future<ExecutionResult> execute(
    String userInput, {
    List<AiMessage>? history,
  }) async {
    final messages = <AiMessage>[
      ...(history ?? []),
      AiMessage(
        role: AiRole.user,
        content: userInput,
        timestamp: DateTime.now(),
      ),
    ];

    final executedCapabilities = <ParsedCapability>[];
    final errors = <String>[];
    String lastResponse = '';
    var actualRounds = 0;

    for (var round = 0; round < maxRounds; round++) {
      actualRounds++;

      try {
        final result = await _provider.chat(_config, messages);
        lastResponse = result.content;
      } catch (e) {
        errors.add('AI调用失败: $e');
        break;
      }

      final capabilities = ParsedCapability.parseAll(lastResponse);
      if (capabilities.isEmpty) break;

      final executedSet = executedCapabilities.toSet();
      final newCapabilities = capabilities
          .where((cap) => !executedSet.contains(cap))
          .toList();

      if (newCapabilities.isEmpty) break;

      // AI 本轮回复每轮只追加一次，避免 N 个能力导致全文重复 N 份
      messages.add(
        AiMessage(
          role: AiRole.assistant,
          content: lastResponse,
          timestamp: DateTime.now(),
        ),
      );

      for (final cap in newCapabilities) {
        executedCapabilities.add(cap);
        try {
          final capResult = await _onCapabilityCall(cap);
          messages.add(
            AiMessage(
              role: AiRole.user,
              content: '[$cap] 执行结果: ${capResult ?? "无返回数据"}',
              timestamp: DateTime.now(),
            ),
          );
        } catch (e) {
          errors.add('能力 [$cap] 执行失败: $e');
          messages.add(
            AiMessage(
              role: AiRole.user,
              content: '[$cap] 执行失败: $e',
              timestamp: DateTime.now(),
            ),
          );
        }
      }
    }

    return ExecutionResult(
      userOutput: lastResponse,
      executedCapabilities: executedCapabilities,
      errors: errors,
      rounds: actualRounds,
    );
  }
}
