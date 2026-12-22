import 'dart:math';
import 'package:flutter/material.dart' hide ScriptCategory;
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import '../state/executor_state.dart';
import 'script_edit_screen.dart';
import 'template_screen.dart';

/// 脚本列表页 - 明亮精美风格
class ScriptsScreen extends StatefulWidget {
  const ScriptsScreen({super.key});
  @override
  State<ScriptsScreen> createState() => _ScriptsScreenState();
}

class _ScriptsScreenState extends State<ScriptsScreen>
    with SingleTickerProviderStateMixin {
  final Set<String> _selectedIds = {};
  bool get _batchMode => _selectedIds.isNotEmpty;

  late AnimationController _pulseCtrl;
  late Animation<double> _pulseAnim;

  // 新芽绿主题色板 (app-sprout) — 对齐家族视觉系统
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
  static const _highlight = Color(0xFFFFB800);

  @override
  void initState() {
    super.initState();
    final state = context.read<ExecutorState>();
    if (state.scripts.isEmpty) state.init();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _pulseAnim = Tween(begin: 0.92, end: 1.08).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  void _toggleSelect(String id) {
    setState(() {
      _selectedIds.contains(id) ? _selectedIds.remove(id) : _selectedIds.add(id);
    });
  }

  void _clearSelection() => setState(() => _selectedIds.clear());

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final state = context.watch<ExecutorState>();

    return Scaffold(
      backgroundColor: _bg,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: _buildHeader(theme, state)),
              if (!_batchMode) SliverToBoxAdapter(child: _buildSearchBar(state)),
              if (state.filteredScripts.isEmpty)
                SliverFillRemaining(child: _buildEmptyState())
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (_, i) => _buildCard(state.filteredScripts[i], state),
                      childCount: state.filteredScripts.length,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      floatingActionButton: _batchMode
          ? null
          : Container(
              decoration: BoxDecoration(
                color: _primary,
                borderRadius: BorderRadius.circular(28),
                boxShadow: [BoxShadow(color: _primary.withValues(alpha: 0.30), blurRadius: 16, offset: const Offset(0, 6))],
              ),
              child: FloatingActionButton(
                backgroundColor: Colors.transparent,
                elevation: 0,
                onPressed: () => _navigateToAdd(context),
                child: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
              ),
            ),
    );
  }

  // ===== 头部 =====
  Widget _buildHeader(QThemeData theme, ExecutorState state) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xCCFAF7F2),
        border: Border(bottom: BorderSide(color: _divider)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 52, 24, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: () => _showQuickPanel(context, state),
                child: AnimatedBuilder(
                  animation: _pulseAnim,
                  builder: (ctx, child) => Transform.scale(
                    scale: _pulseAnim.value,
                    child: Container(
                      width: 48, height: 48,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [_primary, _primaryLight]),
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: _primary.withValues(alpha: 0.3 * _pulseAnim.value),
                            blurRadius: 12,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                      child: const Icon(Icons.auto_fix_high_rounded, color: Colors.white, size: 26),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('超级执行器', style: TextStyle(color: _foreground, fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
                    SizedBox(height: 4),
                    Text('自动化脚本 · 解放双手', style: TextStyle(color: _textMid, fontSize: 14, letterSpacing: 0.2)),
                  ],
                ),
              ),
              if (_batchMode)
                Container(
                  decoration: BoxDecoration(color: _muted, borderRadius: BorderRadius.circular(12)),
                  child: IconButton(
                    icon: const Icon(Icons.close_rounded, color: _foreground, size: 22),
                    onPressed: _clearSelection,
                    visualDensity: VisualDensity.compact,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          if (_batchMode) _buildBatchActions(state) else _buildStats(state),
        ],
      ),
    );
  }

  Widget _buildStats(ExecutorState state) {
    return Row(
      children: [
        _statItem(Icons.playlist_play_rounded, '${state.filteredScripts.length}', '脚本', primary: true),
        const SizedBox(width: 12),
        _statItem(Icons.play_circle_rounded, '${state.runningCount}', '运行中'),
        const SizedBox(width: 12),
        _statItem(Icons.check_circle_rounded, '${state.totalRuns}', '总执行'),
      ],
    );
  }

  Widget _statItem(IconData icon, String value, String label, {bool primary = false}) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        decoration: BoxDecoration(
          color: _cardBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _border),
          boxShadow: [BoxShadow(color: _primary.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 2))],
        ),
        child: Column(
          children: [
            Icon(icon, color: primary ? _primary : _textMid, size: 20),
            const SizedBox(height: 6),
            Text(value, style: TextStyle(color: primary ? _primary : _foreground, fontSize: 22, fontWeight: FontWeight.w800, height: 1.1)),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(color: _textMid, fontSize: 12, letterSpacing: 0.3)),
          ],
        ),
      ),
    );
  }

  Widget _buildBatchActions(ExecutorState state) {
    return Column(
      children: [
        Text('已选 ${_selectedIds.length} 个脚本', style: const TextStyle(color: _foreground, fontSize: 18, fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),
        Row(
          children: [
            _batchBtn('运行', Icons.play_arrow_rounded, _success, () { state.batchRun(_selectedIds.toList()); _clearSelection(); }),
            const SizedBox(width: 10),
            _batchBtn('停止', Icons.stop_rounded, _warning, () { state.batchStop(_selectedIds.toList()); _clearSelection(); }),
            const SizedBox(width: 10),
            _batchBtn('删除', Icons.delete_outline_rounded, _error, () { state.batchDelete(_selectedIds.toList()); _clearSelection(); }),
          ],
        ),
      ],
    );
  }

  Widget _batchBtn(String label, IconData icon, Color color, VoidCallback onTap) {
    return Expanded(
      child: Material(
        color: color,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: Colors.white, size: 20),
                const SizedBox(width: 6),
                Text(label, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ===== 搜索栏 =====
  Widget _buildSearchBar(ExecutorState state) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Container(
        decoration: BoxDecoration(
          color: _cardBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _border),
          boxShadow: [BoxShadow(color: _primary.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 2))],
        ),
        child: TextField(
          onChanged: state.setSearchQuery,
          style: const TextStyle(fontSize: 15, color: _foreground),
          decoration: InputDecoration(
            hintText: '搜索脚本...',
            hintStyle: const TextStyle(fontSize: 15, color: _textLight),
            prefixIcon: const Icon(Icons.search_rounded, size: 22, color: _textLight),
            filled: true, fillColor: Colors.transparent,
            contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: _primary.withValues(alpha: 0.4))),
          ),
        ),
      ),
    );
  }

  // ===== 脚本卡片 =====
  Widget _buildCard(Script script, ExecutorState state) {
    final isRunning = script.status == ScriptStatus.running;
    final isSelected = _selectedIds.contains(script.id);

    Color statusColor;
    String statusText;
    switch (script.status) {
      case ScriptStatus.running: statusColor = _warning; statusText = '运行中'; break;
      case ScriptStatus.completed: statusColor = _success; statusText = '已完成'; break;
      case ScriptStatus.paused: statusColor = _warning; statusText = '已暂停'; break;
      case ScriptStatus.error: statusColor = _error; statusText = '错误'; break;
      default: statusColor = _success; statusText = '就绪';
    }

    return GestureDetector(
      onTap: () => _batchMode ? _toggleSelect(script.id) : _navigateToEdit(script.id),
      onLongPress: () { if (!_batchMode) _toggleSelect(script.id); },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isRunning ? statusColor.withValues(alpha: 0.5) : isSelected ? _primary.withValues(alpha: 0.5) : _border,
            width: isRunning || isSelected ? 1.5 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: _primary.withValues(alpha: 0.04),
              blurRadius: 8, offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            if (_batchMode) ...[
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 24, height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected ? _primary : Colors.transparent,
                  border: Border.all(color: isSelected ? _primary : _border, width: 2),
                ),
                child: isSelected ? const Icon(Icons.check_rounded, size: 14, color: Colors.white) : null,
              ),
              const SizedBox(width: 14),
            ],
            // 图标
            Container(
              width: 50, height: 50,
              decoration: BoxDecoration(
                color: isRunning
                    ? statusColor.withValues(alpha: 0.12)
                    : _primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: isRunning
                  ? Center(child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2.5, valueColor: AlwaysStoppedAnimation(statusColor))))
                  : Icon(script.category.icon, size: 24, color: _primary),
            ),
            const SizedBox(width: 14),
            // 信息
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(script.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: _foreground, letterSpacing: -0.2), maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(9999),
                        ),
                        child: Text(statusText, style: TextStyle(fontSize: 11, color: statusColor, fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _info(script.category.icon, script.category.label),
                      const SizedBox(width: 12),
                      _info(Icons.playlist_play_rounded, '${script.actionCount}动作'),
                      const SizedBox(width: 12),
                      _info(Icons.repeat_rounded, '${script.loopCount}次/${script.runCount}次'),
                      if (script.voiceTrigger.isNotEmpty) ...[
                        const SizedBox(width: 12),
                        _info(Icons.mic_rounded, script.voiceTrigger, accent: true),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            // 操作按钮
            if (!_batchMode) ...[
              const SizedBox(width: 6),
              _btn(Icons.edit_outlined, _textMid, () => _navigateToEdit(script.id), '编辑'),
              _btn(Icons.delete_outline, _error, () => _confirmDelete(script, state), '删除'),
              _btn(
                isRunning ? Icons.stop_rounded : Icons.play_arrow_rounded,
                isRunning ? _warning : _primary,
                () { isRunning ? state.stopScript(script.id) : state.runScript(script.id); },
                isRunning ? '停止' : '执行',
                filled: true,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _info(IconData icon, String text, {bool accent = false}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: accent ? _highlight : _textLight),
        const SizedBox(width: 3),
        Text(text, style: TextStyle(fontSize: 11, color: accent ? _highlight : _textLight, fontWeight: accent ? FontWeight.w600 : FontWeight.w400)),
      ],
    );
  }

  Widget _btn(IconData icon, Color color, VoidCallback onTap, String tooltip, {bool filled = false}) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: filled ? color : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Icon(icon, size: 20, color: filled ? Colors.white : color),
          ),
        ),
      ),
    );
  }

  void _confirmDelete(Script script, ExecutorState state) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('删除脚本', style: TextStyle(fontWeight: FontWeight.w700)),
        content: Text('确定删除 "${script.name}"？此操作不可恢复。'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('取消')),
          TextButton(
            onPressed: () { state.deleteScript(script.id); Navigator.pop(ctx); },
            child: const Text('删除', style: TextStyle(color: _error, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120, height: 120,
            decoration: BoxDecoration(
              color: _primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(60),
            ),
            child: Icon(Icons.auto_fix_high_rounded, size: 52, color: _primary.withValues(alpha: 0.4)),
          ),
          const SizedBox(height: 24),
          const Text('暂无脚本', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: _foreground)),
          const SizedBox(height: 8),
          const Text('点击右下角按钮添加第一个脚本', style: TextStyle(fontSize: 15, color: _textMid)),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            icon: const Icon(Icons.add_rounded, size: 20),
            label: const Text('创建脚本', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
            onPressed: () => _navigateToAdd(context),
            style: OutlinedButton.styleFrom(
              foregroundColor: _primary,
              side: BorderSide(color: _primary.withValues(alpha: 0.4)),
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ],
      ),
    );
  }

  void _navigateToEdit(String id) => Navigator.push(context, MaterialPageRoute(builder: (_) => ScriptEditScreen(scriptId: id)));
  void _navigateToAdd(BuildContext context) => Navigator.push(context, MaterialPageRoute(builder: (_) => const TemplateScreen()));

  // ===== 快速执行面板（原悬浮球功能迁移至此） =====
  void _showQuickPanel(BuildContext context, ExecutorState state) {
    final scripts = state.filteredScripts;
    showModalBottomSheet(
      context: context,
      backgroundColor: _cardBg,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => Container(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            Container(width: 40, height: 4, decoration: BoxDecoration(color: _primary.withValues(alpha: 0.25), borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 18),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Container(
                    width: 44, height: 44,
                    decoration: BoxDecoration(gradient: const LinearGradient(colors: [_primary, _primaryLight]), borderRadius: BorderRadius.circular(14)),
                    child: const Icon(Icons.auto_fix_high_rounded, color: Colors.white, size: 24),
                  ),
                  const SizedBox(width: 14),
                  const Text('快速执行', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: _foreground)),
                  const Spacer(),
                  if (state.runningCount > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(color: _success.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(14)),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _pulseDot(),
                          const SizedBox(width: 6),
                          Text('${state.runningCount} 运行中', style: const TextStyle(color: _success, fontSize: 13, fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            if (scripts.isEmpty)
              Padding(
                padding: const EdgeInsets.all(48),
                child: Column(
                  children: [
                    Container(
                      width: 80, height: 80,
                      decoration: BoxDecoration(gradient: LinearGradient(colors: [_primaryLight.withValues(alpha: 0.12), _primaryLighter.withValues(alpha: 0.06)]), borderRadius: BorderRadius.circular(40)),
                      child: Icon(Icons.playlist_remove_rounded, size: 40, color: _primaryLight.withValues(alpha: 0.45)),
                    ),
                    const SizedBox(height: 16),
                    const Text('暂无脚本', style: TextStyle(fontSize: 16, color: _textLight)),
                    const SizedBox(height: 4),
                    const Text('点击右下角按钮创建你的第一个脚本', style: TextStyle(fontSize: 13, color: _textLight)),
                  ],
                ),
              )
            else
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: min(scripts.length, 8),
                  itemBuilder: (ctx, i) {
                    final script = scripts[i];
                    final isRunning = script.status == ScriptStatus.running;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        color: isRunning ? _success.withValues(alpha: 0.04) : _cardBg,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: isRunning ? _success.withValues(alpha: 0.3) : _border),
                        boxShadow: [BoxShadow(color: _primary.withValues(alpha: 0.03), blurRadius: 6, offset: const Offset(0, 2))],
                      ),
                      child: ListTile(
                        dense: true,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                        leading: Container(
                          width: 44, height: 44,
                          decoration: BoxDecoration(
                            gradient: isRunning
                                ? LinearGradient(colors: [_success.withValues(alpha: 0.15), _success.withValues(alpha: 0.06)])
                                : LinearGradient(colors: [_primaryLight.withValues(alpha: 0.12), _primaryLighter.withValues(alpha: 0.06)]),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(isRunning ? Icons.hourglass_top_rounded : Icons.play_arrow_rounded, size: 22, color: isRunning ? _success : _primary),
                        ),
                        title: Text(script.name, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: isRunning ? _success : _foreground)),
                        subtitle: Text('${script.actionCount}动作 · ${script.category.label}', style: const TextStyle(fontSize: 12, color: _textLight)),
                        trailing: isRunning
                            ? IconButton(icon: const Icon(Icons.stop_circle_rounded, color: _error, size: 28), onPressed: () { state.stopScript(script.id); Navigator.pop(ctx); })
                            : IconButton(icon: const Icon(Icons.play_circle_rounded, color: _primary, size: 28), onPressed: () { state.runScript(script.id); Navigator.pop(ctx); }),
                        onTap: () { isRunning ? state.stopScript(script.id) : state.runScript(script.id); Navigator.pop(ctx); },
                      ),
                    );
                  },
                ),
              ),
            const SizedBox(height: 14),
          ],
        ),
      ),
    );
  }

  Widget _pulseDot() {
    return SizedBox(
      width: 8, height: 8,
      child: TweenAnimationBuilder(
        tween: Tween(begin: 0.3, end: 1.0),
        duration: const Duration(milliseconds: 800),
        builder: (ctx, double value, _) => Container(decoration: BoxDecoration(shape: BoxShape.circle, color: _success.withValues(alpha: value))),
        onEnd: () => setState(() {}),
      ),
    );
  }
}
