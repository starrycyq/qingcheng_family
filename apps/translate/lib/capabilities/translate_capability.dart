import 'package:capability/capability.dart';
import '../state/translate_state.dart';

/// 翻译能力处理器
class TranslateCapability extends CapabilityHandler {
  final TranslateState state;
  TranslateCapability(this.state);

  @override
  String get app => 'translate';

  @override
  CapabilityIdentifier get identifier => CapabilityIdentifier(
    app: 'translate',
    action: 'history',
    description: '获取翻译历史',
  );

  @override
  String get description => '获取翻译历史记录';

  @override
  Future<CapabilityResult> handle(Map<String, dynamic> params) async {
    final count = params['count'] as int? ?? 10;
    final records = state.history
        .take(count)
        .map(
          (r) => {
            'id': r.id,
            'tool': r.tool.label,
            'input': r.input,
            'output': r.output,
            'timestamp': r.timestamp.toIso8601String(),
          },
        )
        .toList();

    return CapabilityResult.success({
      'records': records,
      'total': state.history.length,
      'message': '共 ${state.history.length} 条记录',
    });
  }
}
