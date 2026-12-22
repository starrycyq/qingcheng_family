import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import '../state/executor_state.dart';

/// 执行日志页 - 新芽绿主题
class LogsScreen extends StatefulWidget {
  const LogsScreen({super.key});
  @override
  State<LogsScreen> createState() => _LogsScreenState();
}

class _LogsScreenState extends State<LogsScreen> {
  final _searchCtrl = TextEditingController();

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
  static const _info = Color(0xFF3B82F6);

  @override
  void dispose() { _searchCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final state = context.watch<ExecutorState>();
    final logs = state.logSearchQuery.isNotEmpty ? state.filteredLogs : state.logs;

    return Scaffold(
      backgroundColor: _bg,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _buildHeader(theme, state)),
          SliverToBoxAdapter(child: _buildSearchBar(state)),
          if (logs.isEmpty)
            SliverFillRemaining(child: _buildEmptyState(state))
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
              sliver: SliverList(delegate: SliverChildBuilderDelegate((_, i) => _buildLogCard(logs[i]), childCount: logs.length)),
            ),
        ],
      ),
    );
  }

  Widget _buildHeader(QThemeData theme, ExecutorState state) {
    final topPad = MediaQuery.of(context).padding.top;
    return Container(
      decoration: const BoxDecoration(
        color: _bg,
        border: Border(bottom: BorderSide(color: _divider, width: 1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(16, topPad + 12, 4, 12),
            child: Row(
              children: [
                Container(
                  width: 32, height: 32,
                  decoration: BoxDecoration(
                    color: _primary,
                    borderRadius: BorderRadius.circular(9),
                    boxShadow: [BoxShadow(color: _primary.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 2))],
                  ),
                  child: const Icon(Icons.terminal_rounded, color: Colors.white, size: 18),
                ),
                const SizedBox(width: 10),
                const Text('运行日志', style: TextStyle(color: _foreground, fontSize: 17, fontWeight: FontWeight.w800, letterSpacing: 0.2)),
                const Spacer(),
                if (state.logs.isNotEmpty)
                  IconButton(
                    icon: const Icon(Icons.delete_outline_rounded, color: _foreground, size: 21),
                    onPressed: () => _clearConfirm(state),
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Row(
              children: [
                _statItem('日志总数', '${state.logs.length}', _primary),
                const SizedBox(width: 8),
                _statItem('成功', '${state.successLogs}', _success),
                const SizedBox(width: 8),
                _statItem('失败', '${state.errorLogs}', _error),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statItem(String label, String value, Color valueColor) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
        decoration: BoxDecoration(
          color: _cardBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _border),
          boxShadow: [BoxShadow(color: _primary.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 2))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(color: _textMid, fontSize: 11, fontWeight: FontWeight.w600)),
            const SizedBox(height: 3),
            Text(value, style: TextStyle(color: valueColor, fontSize: 22, fontWeight: FontWeight.w800, height: 1.1, letterSpacing: -0.01)),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar(ExecutorState state) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Container(
        decoration: BoxDecoration(
          color: _cardBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _border),
          boxShadow: [BoxShadow(color: _primary.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 2))],
        ),
        child: TextField(
          controller: _searchCtrl,
          onChanged: state.setLogSearchQuery,
          style: const TextStyle(fontSize: 15, color: _foreground),
          decoration: InputDecoration(
            hintText: '搜索日志...',
            hintStyle: const TextStyle(fontSize: 15, color: _textLight),
            prefixIcon: const Icon(Icons.search_rounded, size: 22, color: _textLight),
            suffixIcon: state.logSearchQuery.isNotEmpty
                ? IconButton(icon: const Icon(Icons.close_rounded, size: 18, color: _textMid), onPressed: () { _searchCtrl.clear(); state.setLogSearchQuery(''); })
                : null,
            filled: true, fillColor: Colors.transparent,
            contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: _primary, width: 1.5)),
          ),
        ),
      ),
    );
  }

  Widget _buildLogCard(ExecutionLog log) {
    Color levelColor;
    IconData levelIcon;
    switch (log.level) {
      case 'error': levelColor = _error; levelIcon = Icons.error_rounded; break;
      case 'success': levelColor = _success; levelIcon = Icons.check_circle_rounded; break;
      case 'warning': levelColor = _warning; levelIcon = Icons.warning_rounded; break;
      default: levelColor = _info; levelIcon = Icons.info_rounded;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _border),
        boxShadow: [BoxShadow(color: _primary.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: 4, color: levelColor),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 40, height: 40,
                      decoration: BoxDecoration(
                        color: levelColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(child: Icon(levelIcon, color: levelColor, size: 20)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(child: Text(log.scriptName, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: _foreground))),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(color: levelColor.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(9999)),
                                child: Text(log.level.toUpperCase(), style: TextStyle(fontSize: 11, color: levelColor, fontWeight: FontWeight.w600)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(log.message, style: const TextStyle(fontSize: 12.5, color: _textMid, fontFamily: 'monospace', height: 1.4)),
                          const SizedBox(height: 6),
                          Text(_formatTime(log.timestamp), style: const TextStyle(fontSize: 11.5, color: _textLight)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime t) {
    final diff = DateTime.now().difference(t);
    if (diff.inMinutes < 1) return '刚刚';
    if (diff.inHours < 1) return '${diff.inMinutes}分钟前';
    if (diff.inDays < 1) return '${diff.inHours}小时前';
    if (diff.inDays < 7) return '${diff.inDays}天前';
    return '${t.month}月${t.day}日 ${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
  }

  Widget _buildEmptyState(ExecutorState state) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120, height: 120,
            decoration: BoxDecoration(
              color: _primaryLight.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(60),
            ),
            child: Icon(Icons.terminal_rounded, size: 52, color: _primaryLight.withValues(alpha: 0.5)),
          ),
          const SizedBox(height: 24),
          Text(state.logSearchQuery.isNotEmpty ? '没有匹配的日志' : '暂无执行日志', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: _foreground)),
          const SizedBox(height: 8),
          Text(state.logSearchQuery.isNotEmpty ? '尝试其他搜索词' : '运行脚本后将显示执行记录', style: const TextStyle(fontSize: 15, color: _textMid)),
        ],
      ),
    );
  }

  void _clearConfirm(ExecutorState state) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('清空日志', style: TextStyle(fontWeight: FontWeight.w700, color: _foreground)),
        content: const Text('确定要清空所有执行日志吗？此操作不可恢复。', style: TextStyle(color: _textMid)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('取消', style: TextStyle(color: _textMid))),
          TextButton(onPressed: () { state.clearLogs(); Navigator.pop(ctx); }, child: const Text('清空', style: TextStyle(color: _error, fontWeight: FontWeight.w600))),
        ],
      ),
    );
  }
}
