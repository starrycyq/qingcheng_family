import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import '../state/translate_state.dart';

/// 历史记录页面
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  static const _accentColor = Color(0xFF4A90D9);

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final state = context.watch<TranslateState>();
    final records = state.filteredHistory;

    return Scaffold(
      backgroundColor: theme.backgroundColor,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: QAppHeader.gradient(
              icon: Icons.history,
              title: '转换历史',
              subtitle: '${state.history.length} 条记录',
              showBackButton: true,
              iconGradient: const [_accentColor, Color(0xFF6BB5FF)],
              backgroundGradient: [
                _accentColor.withValues(alpha: 0.06),
                theme.backgroundColor,
              ],
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 8)),

          // 搜索栏
          SliverToBoxAdapter(child: _buildSearchBar(state, theme)),

          // 历史列表
          if (records.isEmpty)
            SliverFillRemaining(child: _buildEmptyState(theme, state))
          else
            SliverPadding(
              padding: QSpacing.pagePadding.copyWith(top: 0, bottom: 0),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate((context, index) {
                  final record = records[index];
                  return _buildHistoryItem(record, state, theme, context);
                }, childCount: records.length),
              ),
            ),

          const SliverPadding(padding: EdgeInsets.only(bottom: 32)),
        ],
      ),
    );
  }

  Widget _buildSearchBar(TranslateState state, QThemeData theme) {
    return Padding(
      padding: QSpacing.pagePadding.copyWith(top: 0, bottom: 12),
      child: QTextField(
        label: '',
        hint: '搜索历史记录...',
        onChanged: state.setSearchQuery,
        suffix: state.searchQuery.isNotEmpty
            ? GestureDetector(
                onTap: () => state.setSearchQuery(''),
                child: const Icon(
                  Icons.clear_rounded,
                  size: 18,
                  color: QColors.mediumGray,
                ),
              )
            : null,
      ),
    );
  }

  Widget _buildEmptyState(QThemeData theme, TranslateState state) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: _accentColor.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(40),
            ),
            child: Icon(
              state.searchQuery.isNotEmpty
                  ? Icons.search_off_rounded
                  : Icons.history,
              size: 40,
              color: _accentColor,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            state.searchQuery.isNotEmpty ? '未找到匹配记录' : '暂无历史记录',
            style: QTextStyles.titleLarge.copyWith(
              color: theme.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            state.searchQuery.isNotEmpty ? '试试其他关键词' : '使用工具后记录将显示在这里',
            style: QTextStyles.bodyMedium.copyWith(color: theme.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryItem(
    TranslateRecord record,
    TranslateState state,
    QThemeData theme,
    BuildContext context,
  ) {
    final color = _toolColor(record.tool);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.textHint.withValues(alpha: 0.06)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => _showDetail(context, record, theme),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(record.tool.icon, size: 14, color: color),
                        const SizedBox(width: 4),
                        Text(
                          record.tool.label,
                          style: QTextStyles.labelSmall.copyWith(
                            color: color,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Text(
                    _formatTime(record.timestamp),
                    style: QTextStyles.labelSmall.copyWith(
                      color: theme.textHint,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                record.input,
                style: QTextStyles.bodySmall.copyWith(
                  color: theme.textSecondary,
                  height: 1.4,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 6),
              Text(
                record.output,
                style: QTextStyles.bodyMedium.copyWith(
                  color: theme.textPrimary,
                  height: 1.4,
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  _MiniButton(
                    icon: Icons.copy,
                    label: '复制',
                    onTap: () {
                      Clipboard.setData(ClipboardData(text: record.output));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('已复制到剪贴板'),
                          duration: Duration(seconds: 1),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                    theme: theme,
                  ),
                  const SizedBox(width: 8),
                  _MiniButton(
                    icon: Icons.delete_outline,
                    label: '删除',
                    onTap: () => state.deleteRecord(record.id),
                    theme: theme,
                    isDestructive: true,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDetail(
    BuildContext context,
    TranslateRecord record,
    QThemeData theme,
  ) {
    final color = _toolColor(record.tool);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: theme.textHint.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(record.tool.icon, color: color, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    record.tool.label,
                    style: QTextStyles.titleLarge.copyWith(
                      color: theme.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                '输入',
                style: QTextStyles.labelLarge.copyWith(color: theme.textHint),
              ),
              const SizedBox(height: 6),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: SelectableText(
                  record.input,
                  style: QTextStyles.bodyMedium.copyWith(
                    color: theme.textPrimary,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                '输出',
                style: QTextStyles.labelLarge.copyWith(color: theme.textHint),
              ),
              const SizedBox(height: 6),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: color.withValues(alpha: 0.1)),
                ),
                child: SelectableText(
                  record.output,
                  style: QTextStyles.bodyMedium.copyWith(
                    color: theme.textPrimary,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        Clipboard.setData(ClipboardData(text: record.output));
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('已复制到剪贴板'),
                            duration: Duration(seconds: 1),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [_accentColor, Color(0xFF6BB5FF)],
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        alignment: Alignment.center,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.copy,
                              size: 18,
                              color: QColors.pureWhite,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '复制结果',
                              style: QTextStyles.titleSmall.copyWith(
                                color: QColors.pureWhite,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }

  Color _toolColor(ToolType tool) {
    switch (tool) {
      case ToolType.unit:
        return const Color(0xFF4CAF50);
      case ToolType.encode:
        return const Color(0xFFFF9800);
      case ToolType.color:
        return const Color(0xFFE91E63);
      case ToolType.pinyin:
        return const Color(0xFF009688);
      case ToolType.markdown:
        return const Color(0xFF2196F3);
      case ToolType.chinese:
        return const Color(0xFF9C27B0);
      case ToolType.term:
        return const Color(0xFF00BCD4);
      case ToolType.classical:
        return const Color(0xFF795548);
    }
  }

  String _formatTime(DateTime d) =>
      '${d.month}/${d.day} ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
}

class _MiniButton extends StatelessWidget {
  const _MiniButton({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.theme,
    this.isDestructive = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final QThemeData theme;
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    final color = isDestructive ? theme.errorColor : theme.textSecondary;
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 2),
            Text(label, style: QTextStyles.labelSmall.copyWith(color: color)),
          ],
        ),
      ),
    );
  }
}
