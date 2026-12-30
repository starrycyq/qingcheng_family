final _capabilityPattern = RegExp(r'\[(\w+):(\w+)(?:[:|]([^\]]+))?\]');

/// 能力标识符
class CapabilityIdentifier {
  const CapabilityIdentifier({
    required this.app,
    required this.action,
    required this.description,
    this.paramSchema,
    this.param,
  });

  final String app;
  final String action;
  final String description;
  final Map<String, dynamic>? paramSchema;

  /// 标签携带的参数（如 [health:record_water:250] 的 250，支持小数）
  final String? param;

  String get id => '[$app:$action]';

  String get registryKey => '$app:$action';

  @override
  String toString() => id;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CapabilityIdentifier &&
          app == other.app &&
          action == other.action;

  @override
  int get hashCode => Object.hash(app, action);

  static CapabilityIdentifier? parse(String text) {
    final match = _capabilityPattern.firstMatch(text);
    if (match == null) return null;
    return CapabilityIdentifier(
      app: match.group(1)!,
      action: match.group(2)!,
      description: '',
    );
  }

  static List<CapabilityIdentifier> parseAll(String text) {
    return _capabilityPattern
        .allMatches(text)
        .map(
          (m) => CapabilityIdentifier(
            app: m.group(1)!,
            action: m.group(2)!,
            description: '',
            param: m.group(3),
          ),
        )
        .toList();
  }
}
