import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import '../state/search_state.dart';

/// 搜索历史页面 - 底部导航 Tab，按日期分组展示
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final state = context.watch<SearchState>();

    return Scaffold(
      backgroundColor: theme.backgroundColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildHeader(context, theme, state),
            Expanded(
              child: state.history.isEmpty
                  ? _buildEmpty(theme)
                  : _buildList(context, theme, state),
            ),
          ],
        ),
      ),
    );
  }

  // ==================== 顶部标题栏 ====================

  Widget _buildHeader(BuildContext context, QThemeData theme, SearchState state) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: theme.backgroundColor,
        border: Border(bottom: BorderSide(color: theme.textHint.withAlpha(15))),
      ),
      child: Row(
        children: [
          const SizedBox(width: 40),
          Expanded(
            child: Text(
              '搜索历史',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: theme.textPrimary),
            ),
          ),
          SizedBox(
            width: 40,
            child: state.history.isEmpty
                ? null
                : IconButton(
                    icon: Icon(Icons.delete_sweep_outlined, size: 20, color: theme.textSecondary),
                    onPressed: () => _confirmClear(context, state),
                    tooltip: '清空历史',
                  ),
          ),
        ],
      ),
    );
  }

  void _confirmClear(BuildContext context, SearchState state) {
    final theme = QThemeProvider.of(context);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: theme.cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('清空历史', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: theme.textPrimary)),
        content: Text('确定要清空全部搜索历史吗？', style: TextStyle(fontSize: 14, color: theme.textSecondary)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text('取消', style: TextStyle(color: theme.textSecondary))),
          TextButton(
            onPressed: () {
              state.clearHistory();
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('已清空全部历史'),
                  duration: const Duration(milliseconds: 1200),
                  behavior: SnackBarBehavior.floating,
                  backgroundColor: theme.primaryColor,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              );
            },
            child: Text('清空', style: TextStyle(color: theme.primaryColor, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  // ==================== 空状态 ====================

  Widget _buildEmpty(QThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.history_rounded, size: 48, color: theme.textHint.withAlpha(80)),
          const SizedBox(height: 12),
          Text('暂无搜索历史', style: TextStyle(fontSize: 14, color: theme.textHint)),
          const SizedBox(height: 6),
          Text('去搜索页搜索内容吧', style: TextStyle(fontSize: 12.5, color: theme.textHint.withAlpha(120))),
        ],
      ),
    );
  }

  // ==================== 分组列表 ====================

  Widget _buildList(BuildContext context, QThemeData theme, SearchState state) {
    final groups = state.groupedHistory;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
      children: [
        for (final entry in groups.entries) ...[
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              entry.key.label,
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: theme.textSecondary),
            ),
          ),
          Container(
            margin: const EdgeInsets.only(bottom: 20),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: theme.textHint.withAlpha(20)),
              boxShadow: [
                BoxShadow(color: theme.textPrimary.withAlpha(4), blurRadius: 2, offset: const Offset(0, 1)),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: List.generate(entry.value.length, (i) {
                final item = entry.value[i];
                final isLast = i == entry.value.length - 1;
                return _historyTile(context, item, theme, isLast, state);
              }),
            ),
          ),
        ],
        Center(
          child: Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text('已显示全部历史记录', style: TextStyle(fontSize: 12.5, color: theme.textHint)),
          ),
        ),
      ],
    );
  }

  Widget _historyTile(BuildContext context, HistoryItem item, QThemeData theme, bool isLast, SearchState state) {
    return InkWell(
      onTap: () {
        state.search(item.query);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('已搜索「${item.query}」，切到搜索页查看'),
            duration: const Duration(milliseconds: 1500),
            behavior: SnackBarBehavior.floating,
            backgroundColor: theme.primaryColor,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: isLast
            ? null
            : BoxDecoration(border: Border(bottom: BorderSide(color: theme.textHint.withAlpha(15)))),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.query,
                    style: TextStyle(fontSize: 14, color: theme.textPrimary),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _formatTime(item.dateTime),
                    style: TextStyle(fontSize: 11.5, color: theme.textHint),
                  ),
                ],
              ),
            ),
            Icon(Icons.search, size: 16, color: theme.textHint),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime t) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tDay = DateTime(t.year, t.month, t.day);
    final hm = '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
    if (tDay == today) return hm;
    final diff = now.difference(t).inDays;
    if (diff < 7) {
      const weekdays = ['周一', '周二', '周三', '周四', '周五', '周六', '周日'];
      return '${weekdays[t.weekday - 1]} $hm';
    }
    return '${t.month}月${t.day}日';
  }
}
