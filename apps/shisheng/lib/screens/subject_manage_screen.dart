import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import '../state/teacher_state.dart';

class SubjectManageScreen extends StatelessWidget {
  const SubjectManageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final state = context.watch<TeacherState>();

    return Scaffold(
      backgroundColor: theme.backgroundColor,
      appBar: AppBar(
        title: Text('科目管理', style: TextStyle(color: theme.textPrimary)),
        backgroundColor: theme.surfaceColor,
        elevation: 0,
        iconTheme: IconThemeData(color: theme.textPrimary),
      ),
      body: state.subjects.isEmpty
          ? _buildEmpty(theme)
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: state.subjects.length,
              itemBuilder: (ctx, i) {
                final subject = state.subjects[i];
                final studentCount = state.getStudentCountForSubject(subject);
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: theme.cardColor,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: theme.shadows,
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    leading: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: theme.primaryColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.book,
                        size: 20,
                        color: theme.primaryColor,
                      ),
                    ),
                    title: Text(
                      subject,
                      style: QTextStyles.bodyLarge.copyWith(
                        color: theme.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      '$studentCount 位学生',
                      style: QTextStyles.bodySmall.copyWith(
                        color: theme.textHint,
                      ),
                    ),
                    trailing: IconButton(
                      icon: Icon(
                        Icons.delete_outline,
                        color: theme.errorColor,
                        size: 20,
                      ),
                      onPressed: () => _confirmDelete(context, subject, state),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          gradient: theme.gradient,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: theme.primaryColor.withValues(alpha: 0.4),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(28),
          child: InkWell(
            borderRadius: BorderRadius.circular(28),
            onTap: () => _showAddDialog(context, theme, state),
            child: const Icon(Icons.add, color: Colors.white, size: 28),
          ),
        ),
      ),
    );
  }

  Widget _buildEmpty(QThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: theme.primaryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Icon(
              Icons.subject,
              size: 48,
              color: theme.primaryColor,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            '暂无科目',
            style: QTextStyles.titleLarge.copyWith(
              color: theme.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '点击右下角按钮添加授课科目',
            style: QTextStyles.bodyMedium.copyWith(color: theme.textHint),
          ),
        ],
      ),
    );
  }

  void _showAddDialog(
    BuildContext context,
    QThemeData theme,
    TeacherState state,
  ) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          '添加科目',
          style: QTextStyles.titleLarge.copyWith(
            color: theme.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: InputDecoration(
            hintText: '如：数学、英语、物理',
            hintStyle: QTextStyles.bodyMedium.copyWith(color: theme.textHint),
            filled: true,
            fillColor: theme.surfaceColor,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('取消', style: TextStyle(color: theme.textHint)),
          ),
          TextButton(
            onPressed: () {
              if (ctrl.text.trim().isNotEmpty) {
                state.addSubject(ctrl.text.trim());
              }
              Navigator.pop(ctx);
            },
            child: Text('添加', style: TextStyle(color: theme.primaryColor)),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(
    BuildContext context,
    String subject,
    TeacherState state,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('确认删除'),
        content: Text('确定要删除科目「$subject」吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              state.removeSubject(subject);
              Navigator.pop(ctx);
            },
            child: const Text('删除', style: TextStyle(color: QColors.error)),
          ),
        ],
      ),
    );
  }
}
