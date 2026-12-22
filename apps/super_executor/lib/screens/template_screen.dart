import 'package:flutter/material.dart' hide ScriptCategory;
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import '../state/executor_state.dart';
import 'script_edit_screen.dart';

/// 模板选择页 - 明亮精美风格
class TemplateScreen extends StatelessWidget {
  const TemplateScreen({super.key});

  static const _primary = Color(0xFF2E7D32);
  static const _primaryLight = Color(0xFF4CAF50);
  static const _primaryLighter = Color(0xFF66BB6A);
  static const _primaryDark = Color(0xFF1B5E20);
  static const _bg = Color(0xFFFAF7F2);
  static const _foreground = Color(0xFF1F1A15);
  static const _cardBg = Colors.white;
  static const _muted = Color(0xFFF1EAE0);
  static const _textMid = Color(0xFF6B5E51);
  static const _textLight = Color(0xFF9C8D7E);
  static const _border = Color(0xFFE8DCCB);
  static const _divider = Color(0xFFEFE6D8);
  static const _success = Color(0xFF10B981);
  static const _warning = Color(0xFFF59E0B);
  static const _error = Color(0xFFEF4444);

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        title: const Text('模板选择', style: TextStyle(color: _foreground, fontWeight: FontWeight.w700)),
        backgroundColor: _cardBg,
        foregroundColor: _foreground,
        elevation: 0,
      ),
      body: Column(
        children: [
          // 创建模式
          Container(
            padding: const EdgeInsets.all(16),
            color: _cardBg,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('创建模式', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: _foreground)),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(child: _modeCard(Icons.edit_rounded, '自由模式', '空白脚本', () => _startFreeMode(context))),
                    const SizedBox(width: 12),
                    Expanded(child: _modeCard(Icons.accessible_rounded, '引导模式', '逐步引导', () => _startGuideMode(context))),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          // 按分类分组展示模板
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _groupedCategories.length,
              itemBuilder: (_, catIndex) {
                final category = _groupedCategories[catIndex];
                final catTemplates = TemplateLibrary.getByCategory(category);
                if (catTemplates.isEmpty) return const SizedBox.shrink();
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _categoryHeader(category, catTemplates.length),
                    ...catTemplates.map((tpl) => _templateCard(context, theme, tpl)),
                    const SizedBox(height: 12),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _modeCard(IconData icon, String title, String subtitle, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [_primary, _primaryLight, _primaryDark]),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [BoxShadow(color: _primary.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 2))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48, height: 48,
              decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(14)),
              child: Icon(icon, color: Colors.white, size: 26),
            ),
            const SizedBox(height: 14),
            Text(title, style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(subtitle, style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 13)),
          ],
        ),
      ),
    );
  }

  static List<ScriptCategory> get _groupedCategories =>
      ScriptCategory.values.where((c) => c != ScriptCategory.custom).toList();

  Widget _categoryHeader(ScriptCategory category, int count) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 16, 4, 10),
      child: Row(
        children: [
          Container(
            width: 32, height: 32,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [_primary, _primaryLight]),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(category.icon, size: 18, color: Colors.white),
          ),
          const SizedBox(width: 10),
          Text(category.label, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: _foreground)),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(color: _primary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
            child: Text('$count', style: const TextStyle(fontSize: 11, color: _primary, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  Widget _templateCard(BuildContext context, QThemeData theme, Script tpl) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _border),
        boxShadow: [BoxShadow(color: _primary.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          width: 52, height: 52,
          decoration: BoxDecoration(
            color: _primary.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Center(child: Icon(tpl.category.icon, size: 28, color: _primary)),
        ),
        title: Text(tpl.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: _foreground)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 6),
            Text(tpl.description, style: const TextStyle(fontSize: 13, color: _textMid)),
            const SizedBox(height: 8),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(gradient: const LinearGradient(colors: [_primary, _primaryLight]), borderRadius: BorderRadius.circular(8)),
                  child: Text(tpl.category.label, style: const TextStyle(fontSize: 11, color: Colors.white, fontWeight: FontWeight.w600)),
                ),
                const SizedBox(width: 10),
                Icon(Icons.playlist_play_rounded, size: 12, color: _textLight),
                const SizedBox(width: 3),
                Text('${tpl.actionCount} 个动作', style: const TextStyle(fontSize: 11, color: _textLight)),
                if (tpl.loopCount > 1) ...[
                  const SizedBox(width: 10),
                  Icon(Icons.loop_rounded, size: 12, color: _textLight),
                  const SizedBox(width: 3),
                  Text('循环${tpl.loopCount}次', style: const TextStyle(fontSize: 11, color: _textLight)),
                ],
              ],
            ),
          ],
        ),
        trailing: const Icon(Icons.chevron_right_rounded, color: _textLight),
        onTap: () => _useTemplate(context, tpl),
      ),
    );
  }

  void _useTemplate(BuildContext context, Script template) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => ScriptEditScreen(template: template)));
  }

  void _startFreeMode(BuildContext context) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => const ScriptEditScreen()));
  }

  void _startGuideMode(BuildContext context) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => GuideModeScreen(templates: TemplateLibrary.allTemplates)));
  }
}

/// 引导模式 - 明亮精美风格
class GuideModeScreen extends StatefulWidget {
  final List<Script> templates;
  const GuideModeScreen({super.key, required this.templates});
  @override
  State<GuideModeScreen> createState() => _GuideModeScreenState();
}

class _GuideModeScreenState extends State<GuideModeScreen> {
  int _currentStep = 0;
  final List<ScriptAction> _recordedActions = [];
  final List<Map<String, dynamic>> _guideSteps = [
    {'type': 'tap', 'instruction': '请点击您想要自动点击的位置', 'hint': '例如：某个按钮的位置'},
    {'type': 'swipe', 'instruction': '请从屏幕底部向上滑动', 'hint': '例如：刷短视频的动作'},
    {'type': 'input', 'instruction': '请输入要自动填写的文字', 'hint': '例如：搜索关键词'},
    {'type': 'delay', 'instruction': '设置每次操作之间的等待时间', 'hint': '建议1-3秒'},
    {'type': 'confirm', 'instruction': '引导完成！是否保存脚本？', 'hint': '您可以稍后在编辑器中继续调整'},
  ];

  static const _primary = Color(0xFF2E7D32);
  static const _primaryLight = Color(0xFF4CAF50);
  static const _primaryLighter = Color(0xFF66BB6A);
  static const _primaryDark = Color(0xFF1B5E20);
  static const _bg = Color(0xFFFAF7F2);
  static const _foreground = Color(0xFF1F1A15);
  static const _cardBg = Colors.white;
  static const _muted = Color(0xFFF1EAE0);
  static const _textMid = Color(0xFF6B5E51);
  static const _textLight = Color(0xFF9C8D7E);
  static const _border = Color(0xFFE8DCCB);
  static const _divider = Color(0xFFEFE6D8);
  static const _success = Color(0xFF10B981);
  static const _warning = Color(0xFFF59E0B);
  static const _error = Color(0xFFEF4444);

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final step = _guideSteps[_currentStep];

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        title: const Text('引导模式', style: TextStyle(color: _foreground, fontWeight: FontWeight.w700)),
        backgroundColor: _cardBg,
        foregroundColor: _foreground,
        elevation: 0,
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('取消', style: TextStyle(color: _foreground)))],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            color: _primary.withValues(alpha: 0.05),
            child: Row(
              children: [
                Container(
                  width: 52, height: 52,
                  decoration: BoxDecoration(gradient: const LinearGradient(colors: [_primary, _primaryLight]), borderRadius: BorderRadius.circular(16)),
                  child: Center(child: Text('${_currentStep + 1}/${_guideSteps.length}', style: const TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.w700))),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(step['instruction'] as String, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: _foreground)),
                      if ((step['hint'] as String).isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(step['hint'] as String, style: const TextStyle(fontSize: 13, color: _textLight)),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _recordedActions.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 80, height: 80,
                          decoration: BoxDecoration(color: _primary.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(40)),
                          child: Icon(Icons.touch_app_rounded, size: 40, color: _primary.withValues(alpha: 0.35)),
                        ),
                        const SizedBox(height: 16),
                        const Text('跟随引导操作', style: TextStyle(fontSize: 16, color: _textLight)),
                        const SizedBox(height: 4),
                        const Text('已记录的操作将显示在这里', style: TextStyle(fontSize: 13, color: _textLight)),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _recordedActions.length,
                    itemBuilder: (_, i) {
                      final action = _recordedActions[i];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: _cardBg,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: _success.withValues(alpha: 0.3)),
                          boxShadow: [BoxShadow(color: _primary.withValues(alpha: 0.04), blurRadius: 6, offset: const Offset(0, 2))],
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 36, height: 36,
                              decoration: BoxDecoration(color: _success.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
                              child: const Icon(Icons.check_rounded, size: 20, color: _success),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(action.type.label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: _foreground)),
                                  Text(action.displayText, style: const TextStyle(fontSize: 12, color: _textLight)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                if (_currentStep > 0) Expanded(child: OutlinedButton(onPressed: () => setState(() => _currentStep--), child: const Text('上一步'))),
                if (_currentStep > 0) const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(gradient: const LinearGradient(colors: [_primary, _primaryLight]), borderRadius: BorderRadius.circular(14), boxShadow: [BoxShadow(color: _primary.withValues(alpha: 0.3), blurRadius: 12, offset: const Offset(0, 4))]),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.transparent, foregroundColor: Colors.white, shadowColor: Colors.transparent, minimumSize: const Size(0, 52), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                      onPressed: _nextStep,
                      child: Text(_currentStep < _guideSteps.length - 1 ? '下一步' : '保存脚本', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _nextStep() {
    final currentStep = _guideSteps[_currentStep];
    final type = currentStep['type'] as String;
    if (type == 'tap') {
      _recordedActions.add(ScriptAction(id: DateTime.now().millisecondsSinceEpoch.toString(), type: ActionType.tap, params: {'x': 540, 'y': 1200}));
    } else if (type == 'swipe') {
      _recordedActions.add(ScriptAction(id: DateTime.now().millisecondsSinceEpoch.toString(), type: ActionType.swipe, params: {'x1': 540, 'y1': 1500, 'x2': 540, 'y2': 500, 'duration': 300}));
    } else if (type == 'input') {
      _recordedActions.add(ScriptAction(id: DateTime.now().millisecondsSinceEpoch.toString(), type: ActionType.input, params: {'text': '示例文字'}));
    } else if (type == 'delay') {
      _recordedActions.add(ScriptAction(id: DateTime.now().millisecondsSinceEpoch.toString(), type: ActionType.delay, params: {'seconds': 2.0}));
    } else if (type == 'confirm') {
      final script = Script(id: DateTime.now().millisecondsSinceEpoch.toString(), name: '引导创建的脚本', actions: _recordedActions, category: ScriptCategory.custom);
      Navigator.pop(context);
      Navigator.push(context, MaterialPageRoute(builder: (_) => ScriptEditScreen(template: script)));
      return;
    }
    if (_currentStep < _guideSteps.length - 1) setState(() => _currentStep++);
  }
}
