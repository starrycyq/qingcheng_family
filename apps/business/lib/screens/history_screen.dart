import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:design/design.dart';
import '../core/business_core.dart';
import '../models/history_item.dart';
import '../services/history_service.dart';

/// 历史记录页面
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<HistoryItem> _history = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    setState(() => _isLoading = true);
    final history = await HistoryService.getHistory();
    setState(() {
      _history = history;
      _isLoading = false;
    });
  }

  Future<void> _deleteHistory(String id) async {
    await HistoryService.deleteHistory(id);
    await _loadHistory();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('已删除'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _clearAllHistory() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: BusinessColors.surface,
        title: const Text('确认清空'),
        content: const Text('确定要清空所有历史记录吗？此操作不可恢复。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              '取消',
              style: TextStyle(color: BusinessColors.textSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              await HistoryService.clearHistory();
              await _loadHistory();
              if (mounted) Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: BusinessColors.error,
              foregroundColor: Colors.white,
            ),
            child: const Text('清空'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('历史记录'),
        backgroundColor: BusinessColors.surface,
        elevation: 0,
        actions: [
          if (_history.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded),
              tooltip: '清空全部',
              onPressed: _clearAllHistory,
            ),
        ],
      ),
      backgroundColor: BusinessColors.background,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _history.isEmpty
          ? _buildEmptyState()
          : _buildHistoryList(),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.history_rounded,
            size: 80,
            color: BusinessColors.textTertiary,
          ),
          const SizedBox(height: 24),
          Text(
            '暂无历史记录',
            style: TextStyle(fontSize: 16, color: BusinessColors.textSecondary),
          ),
          const SizedBox(height: 8),
          Text(
            '开始创作你的第一篇文案吧',
            style: TextStyle(fontSize: 14, color: BusinessColors.textTertiary),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _history.length,
      itemBuilder: (context, index) {
        final item = _history[index];
        return _buildHistoryCard(item);
      },
    );
  }

  Widget _buildHistoryCard(HistoryItem item) {
    return Dismissible(
      key: Key(item.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: BusinessColors.error,
          borderRadius: QRadii.cardRadius(),
        ),
        child: const Icon(Icons.delete_rounded, color: Colors.white),
      ),
      onDismissed: (_) => _deleteHistory(item.id),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: BusinessColors.surface,
          borderRadius: QRadii.cardRadius(),
          border: Border.all(color: BusinessColors.border, width: 1.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 头部信息
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: BusinessColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.auto_awesome_rounded,
                      size: 24,
                      color: BusinessColors.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.modeName,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: BusinessColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Icons.access_time_rounded,
                              size: 14,
                              color: BusinessColors.textTertiary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              item.formattedDate,
                              style: TextStyle(
                                fontSize: 12,
                                color: BusinessColors.textTertiary,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Icon(
                              Icons.text_fields_rounded,
                              size: 14,
                              color: BusinessColors.textTertiary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${item.wordCount}字',
                              style: TextStyle(
                                fontSize: 12,
                                color: BusinessColors.textTertiary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert_rounded),
                    onSelected: (value) {
                      if (value == 'copy') {
                        _copyContent(item.output);
                      } else if (value == 'delete') {
                        _deleteHistory(item.id);
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'copy',
                        child: Row(
                          children: [
                            Icon(Icons.copy_rounded, size: 20),
                            SizedBox(width: 8),
                            Text('复制内容'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(
                              Icons.delete_rounded,
                              size: 20,
                              color: BusinessColors.error,
                            ),
                            SizedBox(width: 8),
                            Text(
                              '删除',
                              style: TextStyle(color: BusinessColors.error),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // 主题
            if (item.topic.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: BusinessColors.inputBackground,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '创作主题',
                        style: TextStyle(
                          fontSize: 12,
                          color: BusinessColors.textTertiary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.topic.length > 100
                            ? '${item.topic.substring(0, 100)}...'
                            : item.topic,
                        style: const TextStyle(
                          fontSize: 14,
                          color: BusinessColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            // 预览
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '内容预览',
                    style: TextStyle(
                      fontSize: 12,
                      color: BusinessColors.textTertiary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    item.preview,
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.6,
                      color: BusinessColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            // 底部按钮
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _copyContent(item.output),
                      icon: const Icon(Icons.copy_rounded, size: 18),
                      label: const Text('复制'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: BusinessColors.primary,
                        side: const BorderSide(color: BusinessColors.primary),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _shareContent(item),
                      icon: const Icon(Icons.share_rounded, size: 18),
                      label: const Text('分享'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: BusinessColors.primary,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _copyContent(String content) {
    Clipboard.setData(ClipboardData(text: content));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('已复制到剪贴板'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: BusinessColors.success,
      ),
    );
  }

  void _shareContent(HistoryItem item) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('分享功能开发中...'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
