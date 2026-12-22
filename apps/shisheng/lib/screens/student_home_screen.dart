import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import '../state/student_state.dart';
import '../models/models.dart';

class StudentHomeScreen extends StatelessWidget {
  const StudentHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final state = context.watch<StudentState>();

    final totalSessions = state.sessions.length;
    final totalHomework = state.pendingHomeworks.length;

    return Scaffold(
      backgroundColor: theme.backgroundColor,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: QAppHeader.gradient(
                icon: Icons.school,
                title: '师生',
                subtitle: '学生模式 · ${state.teacherName.isNotEmpty ? state.teacherName : "我的学习"}',
              ),
            ),

            // 统计卡片
            SliverToBoxAdapter(child: _buildStats(totalSessions, totalHomework, theme)),

            // 今日课程
            SliverToBoxAdapter(child: _buildSectionTitle('今日课程', Icons.today, theme)),
            if (state.todaySessions.isEmpty)
              SliverToBoxAdapter(child: _buildEmptyHint('今天暂无课程', theme))
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (ctx, i) {
                      final s = state.todaySessions[i];
                      return _buildSessionCard(s, theme);
                    },
                    childCount: state.todaySessions.length,
                  ),
                ),
              ),

            // 待完成作业
            SliverToBoxAdapter(child: _buildSectionTitle('待完成作业', Icons.assignment, theme)),
            if (state.pendingHomeworks.isEmpty)
              SliverToBoxAdapter(child: _buildEmptyHint('没有待完成的作业', theme))
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (ctx, i) {
                      final h = state.pendingHomeworks[i];
                      return _buildHomeworkCard(h, theme, context, state);
                    },
                    childCount: state.pendingHomeworks.length,
                  ),
                ),
              ),

            // 已完成作业
            if (state.completedHomeworks.isNotEmpty) ...[
              SliverToBoxAdapter(child: _buildSectionTitle('已完成', Icons.check_circle, theme)),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (ctx, i) {
                      final h = state.completedHomeworks[i];
                      return _buildDoneHomeworkCard(h, theme);
                    },
                    childCount: state.completedHomeworks.length,
                  ),
                ),
              ),
            ],

            const SliverPadding(padding: EdgeInsets.only(bottom: 100)),
          ],
        ),
      ),
    );
  }

  Widget _buildStats(int totalSessions, int totalHomework, QThemeData theme) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      child: Row(
        children: [
          Expanded(child: _statCard('已完成课程', '$totalSessions节', Icons.menu_book, theme.primaryColor, theme)),
          const SizedBox(width: 10),
          Expanded(child: _statCard('待完成作业', '$totalHomework项', Icons.pending_actions, theme.secondaryColor, theme)),
          const SizedBox(width: 10),
          Expanded(child: _statCard('今日状态', '学习中', Icons.auto_graph, theme.successColor, theme)),
        ],
      ),
    );
  }

  Widget _statCard(String label, String value, IconData icon, Color color, QThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(18),
        boxShadow: theme.shadows,
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(height: 10),
          Text(value, style: QTextStyles.titleMedium.copyWith(color: theme.textPrimary, fontWeight: FontWeight.w700)),
          const SizedBox(height: 2),
          Text(label, style: QTextStyles.bodySmall.copyWith(color: theme.textHint)),
        ],
      ),
    );
  }

  Widget _buildSessionCard(Session s, QThemeData theme) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: theme.cardColor, borderRadius: BorderRadius.circular(16), boxShadow: theme.shadows),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: theme.primaryColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
            child: Icon(Icons.menu_book, size: 20, color: theme.primaryColor),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.subject, style: QTextStyles.bodyLarge.copyWith(color: theme.textPrimary, fontWeight: FontWeight.w600)),
                Text('${s.durationMinutes}分钟', style: QTextStyles.bodySmall.copyWith(color: theme.textHint)),
              ],
            ),
          ),
          Text('${s.date.hour}:${s.date.minute.toString().padLeft(2, '0')}',
            style: QTextStyles.labelLarge.copyWith(color: theme.primaryColor, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildHomeworkCard(Homework h, QThemeData theme, BuildContext context, StudentState state) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: theme.cardColor, borderRadius: BorderRadius.circular(16), boxShadow: theme.shadows),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: theme.warningColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
            child: Icon(Icons.assignment, size: 20, color: theme.warningColor),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(h.content, style: QTextStyles.bodyMedium.copyWith(color: theme.textPrimary, fontWeight: FontWeight.w500)),
                Text('截止: ${h.dueDate.month}/${h.dueDate.day}', style: QTextStyles.bodySmall.copyWith(color: theme.textHint)),
              ],
            ),
          ),
          TextButton(
            onPressed: () => state.markHomeworkDone(h.id),
            child: const Text('完成', style: TextStyle(color: QColors.success)),
          ),
        ],
      ),
    );
  }

  Widget _buildDoneHomeworkCard(Homework h, QThemeData theme) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(color: theme.cardColor, borderRadius: BorderRadius.circular(14), boxShadow: theme.shadows),
      child: Row(
        children: [
          const Icon(Icons.check_circle, size: 18, color: QColors.success),
          const SizedBox(width: 10),
          Expanded(
            child: Text(h.content,
              style: QTextStyles.bodySmall.copyWith(color: theme.textHint, decoration: TextDecoration.lineThrough)),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyHint(String text, QThemeData theme) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 4, 20, 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: theme.cardColor, borderRadius: BorderRadius.circular(16), boxShadow: theme.shadows),
      child: Center(child: Text(text, style: QTextStyles.bodyMedium.copyWith(color: theme.textHint))),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon, QThemeData theme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: theme.primaryColor),
          const SizedBox(width: 8),
          Text(title, style: QTextStyles.titleMedium.copyWith(color: theme.textPrimary, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}