import 'package:flutter/material.dart' hide ScriptCategory;
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import '../state/executor_state.dart';

/// 脚本编辑器 - 新芽绿主题
class ScriptEditScreen extends StatefulWidget {
  final String? scriptId;
  final Script? template;
  const ScriptEditScreen({super.key, this.scriptId, this.template});
  @override
  State<ScriptEditScreen> createState() => _ScriptEditScreenState();
}

class _ScriptEditScreenState extends State<ScriptEditScreen> {
  late Script _script;
  late List<ScriptAction> _actions;
  final _nameCtrl = TextEditingController();
  final _loopCtrl = TextEditingController();
  final _voiceCtrl = TextEditingController();
  bool _scheduleEnabled = false;
  TimeOfDay _scheduleTime = const TimeOfDay(hour: 8, minute: 0);
  bool get _isNew => widget.scriptId == null;

  // 配色系统 · 新芽绿 + 暖中性色板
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
  void initState() {
    super.initState();
    final state = context.read<ExecutorState>();
    if (widget.template != null) {
      _script = widget.template!;
      _actions = List.from(_script.actions);
      _nameCtrl.text = _script.name;
      _loopCtrl.text = _script.loopCount.toString();
      _voiceCtrl.text = _script.voiceTrigger;
      _initSchedule();
    } else if (widget.scriptId != null) {
      _script = state.scripts.firstWhere((s) => s.id == widget.scriptId);
      _actions = List.from(_script.actions);
      _nameCtrl.text = _script.name;
      _loopCtrl.text = _script.loopCount.toString();
      _voiceCtrl.text = _script.voiceTrigger;
      _initSchedule();
    } else {
      _script = Script(id: DateTime.now().millisecondsSinceEpoch.toString(), name: '新脚本');
      _actions = [];
    }
  }

  void _initSchedule() {
    final s = _script.scheduled;
    if (s != null && s.length == 5) {
      _scheduleEnabled = true;
      _scheduleTime = TimeOfDay(hour: int.parse(s.substring(0, 2)), minute: int.parse(s.substring(3, 5)));
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose(); _loopCtrl.dispose(); _voiceCtrl.dispose();
    super.dispose();
  }

  String? get _scheduleStr => _scheduleEnabled
      ? '${_scheduleTime.hour.toString().padLeft(2, '0')}:${_scheduleTime.minute.toString().padLeft(2, '0')}'
      : null;

  void _save() {
    final state = context.read<ExecutorState>();
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('请输入脚本名称'), duration: Duration(seconds: 1)));
      return;
    }
    final loopCount = (int.tryParse(_loopCtrl.text) ?? 1).clamp(1, 9999);
    if (_isNew) {
      state.addScript(Script(id: _script.id, name: name, actions: _actions, loopCount: loopCount, screenOn: true, voiceTrigger: _voiceCtrl.text.trim(), scheduled: _scheduleStr));
    } else {
      state.updateScript(_script.id, name: name, actions: _actions, loopCount: loopCount, voiceTrigger: _voiceCtrl.text.trim(), scheduled: _scheduleStr);
    }
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        title: Text(_isNew ? '创建脚本' : '编辑脚本', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: _foreground)),
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: _foreground), onPressed: () => Navigator.pop(context)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: TextButton(
              onPressed: _save,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(color: _primary, borderRadius: BorderRadius.circular(12)),
                child: const Text('保存', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white)),
              ),
            ),
          ),
        ],
        backgroundColor: _cardBg,
        elevation: 0,
        scrolledUnderElevation: 0.5,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _sectionHeader('基本设置'),
                const SizedBox(height: 8),
                _formField('脚本名称', _nameCtrl, Icons.edit_rounded, hint: '输入脚本名称'),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(child: _formField('循环次数', _loopCtrl, Icons.repeat_rounded, keyboardType: TextInputType.number, hint: '1')),
                    const SizedBox(width: 10),
                    Expanded(child: _formField('语音触发词', _voiceCtrl, Icons.mic_rounded, hint: '可选')),
                  ],
                ),
                const SizedBox(height: 16),
                _scheduleCard(),
                const SizedBox(height: 24),
                // 动作列表标题
                Row(
                  children: [
                    const Text('动作列表', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: _foreground)),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(color: _primary, borderRadius: BorderRadius.circular(10)),
                      child: Text(
                        '${_actions.where((a) => a.type != ActionType.loopStart && a.type != ActionType.loopEnd).length} 个有效动作',
                        style: const TextStyle(fontSize: 11, color: Colors.white, fontWeight: FontWeight.w600),
                      ),
                    ),
                    const Spacer(),
                    const Text('点击编辑 · 长按插入', style: TextStyle(fontSize: 11, color: _textLight)),
                  ],
                ),
                const SizedBox(height: 10),
                if (_actions.isEmpty) _emptyActions() else ..._actionItems(),
              ],
            ),
          ),
          _addActionBar(),
        ],
      ),
    );
  }

  // ===== 区块标题 =====
  Widget _sectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Container(
            width: 4, height: 18,
            decoration: BoxDecoration(color: _primary, borderRadius: BorderRadius.circular(2)),
          ),
          const SizedBox(width: 10),
          Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: _foreground)),
        ],
      ),
    );
  }

  // ===== 表单字段 =====
  Widget _formField(String label, TextEditingController ctrl, IconData icon, {TextInputType keyboardType = TextInputType.text, String? hint}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: _textMid)),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: _cardBg,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [BoxShadow(color: _primary.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 2))],
          ),
          child: TextField(
            controller: ctrl,
            keyboardType: keyboardType,
            style: const TextStyle(fontSize: 15, color: _foreground),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(fontSize: 14, color: _textLight),
              prefixIcon: Icon(icon, size: 18, color: _textLight),
              filled: true, fillColor: Colors.transparent,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: _border)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: _border)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: _primary, width: 1.5)),
            ),
          ),
        ),
      ],
    );
  }

  // ===== 定时执行 =====
  Widget _scheduleCard() {
    return Container(
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _border),
        boxShadow: [BoxShadow(color: _primary.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 40, height: 40,
                decoration: BoxDecoration(color: _primary, borderRadius: BorderRadius.circular(12)),
                child: const Icon(Icons.schedule_rounded, size: 22, color: Colors.white),
              ),
              const SizedBox(width: 12),
              const Text('定时执行', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: _foreground)),
              const Spacer(),
              SizedBox(
                height: 32,
                child: Switch(value: _scheduleEnabled, onChanged: (v) => setState(() => _scheduleEnabled = v), activeColor: _primary),
              ),
            ],
          ),
          if (_scheduleEnabled) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: _primary.withValues(alpha: 0.04), borderRadius: BorderRadius.circular(12)),
              child: Row(
                children: [
                  const Icon(Icons.access_time_rounded, size: 20, color: _primary),
                  const SizedBox(width: 10),
                  const Text('执行时间', style: TextStyle(fontSize: 14, color: _textMid)),
                  const SizedBox(width: 10),
                  GestureDetector(
                    onTap: _pickTime,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(color: _primary, borderRadius: BorderRadius.circular(10)),
                      child: Text(
                        '${_scheduleTime.hour.toString().padLeft(2, '0')}:${_scheduleTime.minute.toString().padLeft(2, '0')}',
                        style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Text('每天重复', style: TextStyle(fontSize: 13, color: _textLight)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: _scheduleTime,
      builder: (ctx, child) => MediaQuery(data: MediaQuery.of(ctx).copyWith(alwaysUse24HourFormat: true), child: child!),
    );
    if (time != null) setState(() => _scheduleTime = time);
  }

  // ===== 空状态 =====
  Widget _emptyActions() {
    return Container(
      padding: const EdgeInsets.all(48),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
      ),
      child: Column(
        children: [
          Container(
            width: 80, height: 80,
            decoration: BoxDecoration(color: _primaryLighter.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(40)),
            child: Icon(Icons.touch_app_rounded, size: 40, color: _primaryLight.withValues(alpha: 0.55)),
          ),
          const SizedBox(height: 16),
          const Text('暂无动作', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: _textLight)),
          const SizedBox(height: 6),
          const Text('点击下方按钮添加第一个动作', style: TextStyle(fontSize: 13, color: _textLight)),
        ],
      ),
    );
  }

  // ===== 动作列表项 =====
  List<Widget> _actionItems() {
    final widgets = <Widget>[];
    for (var i = 0; i < _actions.length; i++) {
      final action = _actions[i];
      final isLoop = action.type == ActionType.loopStart || action.type == ActionType.loopEnd;
      final isLoopStart = action.type == ActionType.loopStart;
      final isLoopEnd = action.type == ActionType.loopEnd;

      final Color bg = isLoop ? _primary.withValues(alpha: 0.04) : _cardBg;
      final Color borderC = isLoopStart ? _primary.withValues(alpha: 0.35) : isLoopEnd ? _primary.withValues(alpha: 0.2) : _border;

      widgets.add(
        GestureDetector(
          onTap: () => _editAction(i),
          onLongPress: () => _showInsertDialog(i),
          child: Container(
            margin: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: borderC),
              boxShadow: [BoxShadow(color: _primary.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 2))],
            ),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 30, height: 30,
                  decoration: BoxDecoration(
                    color: isLoop ? _primary : _muted,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '${i + 1}',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: isLoop ? Colors.white : _textMid),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(action.type.icon, size: 16, color: _primary),
                          const SizedBox(width: 6),
                          Text(action.type.label, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: isLoop ? _primary : _foreground)),
                          if (isLoopStart) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(color: _primary.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(6)),
                              child: Text('${(action.params['count'] as num?)?.toInt() ?? 1}次', style: const TextStyle(fontSize: 11, color: _primary, fontWeight: FontWeight.w700)),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(action.displayText, style: const TextStyle(fontSize: 12, color: _textLight), maxLines: 1, overflow: TextOverflow.ellipsis),
                    ],
                  ),
                ),
                if (!isLoopEnd) _actBtn(Icons.add_circle_outline_rounded, _textLight, () => _showInsertDialog(i), '插入'),
                if (!isLoopEnd) _actBtn(Icons.edit_rounded, _primary, () => _editAction(i), '编辑'),
                _actBtn(Icons.delete_outline_rounded, _error, () => _deleteAction(i), '删除'),
              ],
            ),
          ),
        ),
      );
    }
    return widgets;
  }

  Widget _actBtn(IconData icon, Color color, VoidCallback onTap, String tooltip) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onTap,
          child: Padding(padding: const EdgeInsets.all(6), child: Icon(icon, size: 18, color: color)),
        ),
      ),
    );
  }

  // ===== 底部添加动作栏 =====
  Widget _addActionBar() {
    return Container(
      decoration: BoxDecoration(
        color: _cardBg,
        border: const Border(top: BorderSide(color: _divider)),
        boxShadow: [BoxShadow(color: _primary.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, -2))],
      ),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 36,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: ActionType.values.where((t) => t != ActionType.loopEnd).map((type) {
                final isLoop = type == ActionType.loopStart;
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ActionChip(
                    avatar: Icon(type.icon, size: 15, color: isLoop ? _primary : _textMid),
                    label: Text(type.label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: isLoop ? _primary : _foreground)),
                    backgroundColor: isLoop ? _primary.withValues(alpha: 0.08) : _cardBg,
                    side: BorderSide(color: isLoop ? _primary.withValues(alpha: 0.3) : _border),
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    onPressed: () => _addAction(type),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity, height: 44,
            child: OutlinedButton.icon(
              icon: const Icon(Icons.add_rounded, size: 20),
              label: const Text('添加动作', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
              onPressed: () => _showAddActionDialog(),
              style: OutlinedButton.styleFrom(
                foregroundColor: _primary,
                side: BorderSide(color: _primary.withValues(alpha: 0.4)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ===== 动作操作 =====
  void _addAction(ActionType type, {int? insertAfter}) {
    final action = ScriptAction(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: type,
      params: Map<String, dynamic>.from(ScriptAction.defaultParams(type)),
    );
    setState(() {
      if (insertAfter != null) { _actions.insert(insertAfter + 1, action); } else { _actions.add(action); }
    });
    if (type == ActionType.loopStart) {
      final end = ScriptAction(id: (DateTime.now().millisecondsSinceEpoch + 1).toString(), type: ActionType.loopEnd);
      setState(() {
        if (insertAfter != null) { _actions.insert(insertAfter + 2, end); } else { _actions.add(end); }
      });
    }
    if (_needsEdit(type)) {
      Future.delayed(const Duration(milliseconds: 150), () {
        final idx = _actions.indexWhere((a) => a.id == action.id);
        if (idx >= 0) _editAction(idx);
      });
    }
  }

  bool _needsEdit(ActionType type) =>
      type == ActionType.tap || type == ActionType.swipe || type == ActionType.input ||
      type == ActionType.delay || type == ActionType.speak || type == ActionType.loopStart || type == ActionType.openApp;

  void _showInsertDialog(int index) => _showAddActionDialog(insertAfter: index);

  void _showAddActionDialog({int? insertAfter}) {
    final actions = ActionType.values.where((t) => t != ActionType.loopEnd).toList();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: _cardBg,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: _textLight.withValues(alpha: 0.3), borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 18),
            Text(insertAfter != null ? '在第 ${insertAfter + 1} 项之后插入' : '选择动作类型', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: _foreground)),
            const SizedBox(height: 4),
            Text('共 ${actions.length} 种动作类型', style: const TextStyle(fontSize: 12, color: _textLight)),
            const SizedBox(height: 16),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: actions.length,
                itemBuilder: (ctx, i) {
                  final type = actions[i];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 4),
                    child: ListTile(
                      dense: true,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                      leading: Container(
                        width: 40, height: 40,
                        decoration: BoxDecoration(color: _primary, borderRadius: BorderRadius.circular(12)),
                        child: Icon(type.icon, size: 20, color: Colors.white),
                      ),
                      title: Text(type.label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: _foreground)),
                      subtitle: Text(type.description, style: const TextStyle(fontSize: 12, color: _textLight)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      onTap: () { Navigator.pop(ctx); _addAction(type, insertAfter: insertAfter); },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _editAction(int index) {
    final action = _actions[index];
    if (action.type == ActionType.loopEnd) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('循环结束标记无需编辑'), duration: Duration(seconds: 1)));
      return;
    }
    if (action.type == ActionType.back || action.type == ActionType.home || action.type == ActionType.showKeyboard || action.type == ActionType.readScreen) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${action.type.label} 无需配置参数'), duration: const Duration(seconds: 1)));
      return;
    }
    switch (action.type) {
      case ActionType.tap: _showTapDialog(index); break;
      case ActionType.swipe: _showSwipeDialog(index); break;
      case ActionType.input: _showInputDialog(index); break;
      case ActionType.delay: _showDelayDialog(index); break;
      case ActionType.speak: _showSpeakDialog(index); break;
      case ActionType.loopStart: _showLoopDialog(index); break;
      case ActionType.openApp: _showAppDialog(index); break;
      default: break;
    }
  }

  void _deleteAction(int index) {
    final action = _actions[index];
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('删除动作', style: TextStyle(fontWeight: FontWeight.w700)),
        content: Text('确定删除 "${action.type.label}" 动作？'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('取消')),
          TextButton(
            onPressed: () {
              setState(() {
                if (action.type == ActionType.loopStart) {
                  var depth = 1; var endIdx = index + 1;
                  while (endIdx < _actions.length && depth > 0) {
                    if (_actions[endIdx].type == ActionType.loopStart) depth++;
                    if (_actions[endIdx].type == ActionType.loopEnd) depth--;
                    if (depth > 0) endIdx++;
                  }
                  if (endIdx < _actions.length) _actions.removeAt(endIdx);
                } else if (action.type == ActionType.loopEnd) {
                  var depth = 1; var startIdx = index - 1;
                  while (startIdx >= 0 && depth > 0) {
                    if (_actions[startIdx].type == ActionType.loopEnd) depth++;
                    if (_actions[startIdx].type == ActionType.loopStart) depth--;
                    if (depth > 0) startIdx--;
                  }
                  if (startIdx >= 0) _actions.removeAt(startIdx);
                }
                _actions.removeAt(index);
              });
              Navigator.pop(ctx);
            },
            child: const Text('删除', style: TextStyle(color: _error, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  // ===== 编辑对话框 =====
  void _showTapDialog(int index) {
    final action = _actions[index];
    final xCtrl = TextEditingController(text: '${(action.params['x'] as num?)?.toInt() ?? 540}');
    final yCtrl = TextEditingController(text: '${(action.params['y'] as num?)?.toInt() ?? 1200}');
    _editDialog('编辑点击坐标', [
      _label('X 坐标 (像素)'), const SizedBox(height: 6), _editField(xCtrl, TextInputType.number, '540'),
      const SizedBox(height: 16), _label('Y 坐标 (像素)'), const SizedBox(height: 6), _editField(yCtrl, TextInputType.number, '1200'),
    ], () {
      setState(() => _actions[index] = action.copyWith(params: {'x': int.tryParse(xCtrl.text) ?? 540, 'y': int.tryParse(yCtrl.text) ?? 1200}));
      xCtrl.dispose(); yCtrl.dispose();
    });
  }

  void _showSwipeDialog(int index) {
    final action = _actions[index];
    final x1 = TextEditingController(text: '${(action.params['x1'] as num?)?.toInt() ?? 540}');
    final y1 = TextEditingController(text: '${(action.params['y1'] as num?)?.toInt() ?? 1500}');
    final x2 = TextEditingController(text: '${(action.params['x2'] as num?)?.toInt() ?? 540}');
    final y2 = TextEditingController(text: '${(action.params['y2'] as num?)?.toInt() ?? 500}');
    final dur = TextEditingController(text: '${(action.params['duration'] as num?)?.toInt() ?? 300}');
    _editDialog('编辑滑动参数', [
      _label('起点 X'), _editField(x1, TextInputType.number, '540'), const SizedBox(height: 12),
      _label('起点 Y'), _editField(y1, TextInputType.number, '1500'), const SizedBox(height: 12),
      _label('终点 X'), _editField(x2, TextInputType.number, '540'), const SizedBox(height: 12),
      _label('终点 Y'), _editField(y2, TextInputType.number, '500'), const SizedBox(height: 12),
      _label('滑动时长 (毫秒)'), _editField(dur, TextInputType.number, '300'),
    ], () {
      setState(() => _actions[index] = action.copyWith(params: {'x1': int.tryParse(x1.text) ?? 540, 'y1': int.tryParse(y1.text) ?? 1500, 'x2': int.tryParse(x2.text) ?? 540, 'y2': int.tryParse(y2.text) ?? 500, 'duration': int.tryParse(dur.text) ?? 300}));
      x1.dispose(); y1.dispose(); x2.dispose(); y2.dispose(); dur.dispose();
    });
  }

  void _showInputDialog(int index) {
    final action = _actions[index];
    final ctrl = TextEditingController(text: action.params['text'] as String? ?? '');
    _editDialog('编辑输入内容', [_label('输入内容'), const SizedBox(height: 6), _editField(ctrl, TextInputType.text, '输入文字', maxLines: 2)], () {
      setState(() => _actions[index] = action.copyWith(params: {...action.params, 'text': ctrl.text}));
      ctrl.dispose();
    });
  }

  void _showSpeakDialog(int index) {
    final action = _actions[index];
    final ctrl = TextEditingController(text: action.params['text'] as String? ?? '');
    _editDialog('设置播报内容', [_label('要播报的内容'), const SizedBox(height: 6), _editField(ctrl, TextInputType.text, '输入要播报的文字', maxLines: 2)], () {
      setState(() => _actions[index] = action.copyWith(params: {...action.params, 'text': ctrl.text}));
      ctrl.dispose();
    });
  }

  void _showLoopDialog(int index) {
    final action = _actions[index];
    final ctrl = TextEditingController(text: '${(action.params['count'] as num?)?.toInt() ?? 3}');
    _editDialog('设置循环次数', [_label('循环次数'), const SizedBox(height: 6), _editField(ctrl, TextInputType.number, '3')], () {
      setState(() => _actions[index] = action.copyWith(params: {'count': (int.tryParse(ctrl.text) ?? 3).clamp(1, 1000)}));
      ctrl.dispose();
    });
  }

  void _showDelayDialog(int index) {
    final action = _actions[index];
    final seconds = (action.params['seconds'] as num?)?.toDouble() ?? 1.0;
    showDialog(
      context: context,
      builder: (ctx) {
        double s = seconds;
        return StatefulBuilder(
          builder: (ctx, setLocal) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: const Text('设置延迟时间', style: TextStyle(fontWeight: FontWeight.w700)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('${s.toStringAsFixed(1)} 秒', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w800, color: _primaryDark)),
                const SizedBox(height: 16),
                SliderTheme(
                  data: SliderThemeData(
                    activeTrackColor: _primary,
                    inactiveTrackColor: _primary.withValues(alpha: 0.15),
                    thumbColor: _primary,
                    overlayColor: _primary.withValues(alpha: 0.1),
                    trackHeight: 6,
                    thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
                  ),
                  child: Slider(value: s.clamp(0.5, 10.0), min: 0.5, max: 10.0, divisions: 19, label: '${s.toStringAsFixed(1)}秒', onChanged: (v) => setLocal(() => s = v)),
                ),
                const SizedBox(height: 4),
                const Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text('0.5秒', style: TextStyle(fontSize: 11, color: _textLight)),
                  Text('10秒', style: TextStyle(fontSize: 11, color: _textLight)),
                ]),
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('取消')),
              TextButton(
                onPressed: () { setState(() => _actions[index] = action.copyWith(params: {'seconds': s})); Navigator.pop(ctx); },
                child: const Text('保存', style: TextStyle(fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showAppDialog(int index) {
    final action = _actions[index];
    final pkgCtrl = TextEditingController(text: action.params['packageName'] as String? ?? '');
    final nameCtrl = TextEditingController(text: action.params['appName'] as String? ?? '');
    _editDialog('编辑打开应用', [
      _label('应用包名'), const SizedBox(height: 6), _editField(pkgCtrl, TextInputType.text, 'com.example.app'),
      const SizedBox(height: 16), _label('应用名称'), const SizedBox(height: 6), _editField(nameCtrl, TextInputType.text, '应用名称'),
    ], () {
      setState(() => _actions[index] = action.copyWith(params: {'packageName': pkgCtrl.text, 'appName': nameCtrl.text}));
      pkgCtrl.dispose(); nameCtrl.dispose();
    });
  }

  // ===== 通用编辑组件 =====
  Widget _label(String text) => Text(text, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: _textMid));

  Widget _editField(TextEditingController ctrl, TextInputType type, String hint, {int maxLines = 1}) {
    return Container(
      decoration: BoxDecoration(
        color: _bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _border),
      ),
      child: TextField(
        controller: ctrl,
        keyboardType: type,
        maxLines: maxLines,
        style: const TextStyle(fontSize: 15, color: _foreground),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(fontSize: 14, color: _textLight),
          filled: true, fillColor: Colors.transparent,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: _primary, width: 1.5)),
        ),
      ),
    );
  }

  void _editDialog(String title, List<Widget> children, VoidCallback onSave) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
        titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
        contentPadding: const EdgeInsets.fromLTRB(24, 16, 24, 4),
        content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: children)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('取消')),
          TextButton(onPressed: () { onSave(); Navigator.pop(ctx); }, child: const Text('保存', style: TextStyle(fontWeight: FontWeight.w700))),
        ],
      ),
    );
  }
}
