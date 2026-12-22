import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import '../state/notes_state.dart';
import 'note_preview_screen.dart';

/// 归档笔记页面 - 全屏推送页面，无底部导航栏
class ArchiveScreen extends StatelessWidget {
  const ArchiveScreen({super.key});

  void _openNote(BuildContext context, Note note) {
    Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => NotePreviewScreen(noteId: note.id),
      ),
    );
  }

  void _showUnarchiveToast(BuildContext context, Note note) {
    final theme = QThemeProvider.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '已恢复笔记「${note.displayTitle}」',
          style: QTextStyles.bodyMedium.copyWith(color: Colors.white),
        ),
        backgroundColor: theme.successColor,
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _showDeleteToast(BuildContext context, Note note) {
    final theme = QThemeProvider.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '已删除笔记「${note.displayTitle}」',
          style: QTextStyles.bodyMedium.copyWith(color: Colors.white),
        ),
        backgroundColor: theme.errorColor,
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  // ============ 长按菜单 ============

  void _showNoteOptions(
    BuildContext context,
    Note note,
    NotesState state,
  ) {
    final theme = QThemeProvider.of(context);

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.surfaceColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 12),
              ListTile(
                leading: Icon(Icons.unarchive, color: theme.primaryColor),
                title: Text(
                  '恢复',
                  style: QTextStyles.bodyLarge
                      .copyWith(color: theme.textPrimary),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  state.unarchiveNote(note.id);
                  _showUnarchiveToast(context, note);
                },
              ),
              ListTile(
                leading: Icon(Icons.delete_outline, color: theme.errorColor),
                title: Text(
                  '删除',
                  style: QTextStyles.bodyLarge
                      .copyWith(color: theme.errorColor),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  _showDeleteDialog(context, note, state);
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  void _showDeleteDialog(
    BuildContext context,
    Note note,
    NotesState state,
  ) {
    final theme = QThemeProvider.of(context);

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: theme.cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          '删除笔记',
          style: QTextStyles.titleLarge.copyWith(color: theme.textPrimary),
        ),
        content: Text(
          '确定要删除笔记「${note.displayTitle}」吗？此操作无法撤销。',
          style: QTextStyles.bodyMedium.copyWith(color: theme.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              '取消',
              style: QTextStyles.bodyMedium.copyWith(color: theme.textHint),
            ),
          ),
          TextButton(
            onPressed: () {
              state.deleteNote(note.id);
              Navigator.pop(ctx);
              _showDeleteToast(context, note);
            },
            child: Text(
              '删除',
              style: QTextStyles.bodyMedium.copyWith(color: theme.errorColor),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final state = context.watch<NotesState>();
    final archivedNotes = state.notes.where((n) => n.isArchived).toList();

    return Scaffold(
      backgroundColor: theme.backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(Icons.arrow_back_ios, color: theme.textPrimary),
        ),
        title: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '归档笔记',
              style: QTextStyles.titleMedium.copyWith(
                color: theme.textPrimary,
              ),
            ),
            Text(
              '${state.archivedCount} 条',
              style: QTextStyles.labelSmall.copyWith(color: theme.textHint),
            ),
          ],
        ),
      ),
      body: archivedNotes.isEmpty
          ? const QEmptyState.data(
              title: '暂无归档笔记',
              description: '归档的笔记会显示在这里',
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              itemCount: archivedNotes.length,
              itemBuilder: (context, index) {
                final note = archivedNotes[index];
                return _buildArchivedNoteCard(context, note, theme, state);
              },
            ),
    );
  }

  Widget _buildArchivedNoteCard(
    BuildContext context,
    Note note,
    QThemeData theme,
    NotesState state,
  ) {
    return Dismissible(
      key: Key(note.id),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: theme.successColor,
          borderRadius: BorderRadius.circular(16),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(
          Icons.unarchive,
          color: QColors.pureWhite,
        ),
      ),
      onDismissed: (_) {
        state.unarchiveNote(note.id);
        _showUnarchiveToast(context, note);
      },
      child: QAppCard(
        onTap: () => _openNote(context, note),
        onLongPress: () => _showNoteOptions(context, note, state),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 标题
            Text(
              note.displayTitle,
              style: QTextStyles.bodyLarge.copyWith(
                color: theme.textPrimary,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            // 内容预览
            if (note.content.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                note.preview,
                style: QTextStyles.bodyMedium.copyWith(
                  color: theme.textSecondary,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            const SizedBox(height: 8),
            // 格式化日期
            Row(
              children: [
                Icon(Icons.access_time, size: 14, color: theme.textHint),
                const SizedBox(width: 4),
                Text(
                  note.formattedDate,
                  style: QTextStyles.labelSmall.copyWith(
                    color: theme.textHint,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
