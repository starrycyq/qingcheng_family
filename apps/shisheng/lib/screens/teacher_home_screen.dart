import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import '../state/teacher_state.dart';
import '../models/models.dart';

class TeacherHomeScreen extends StatelessWidget {
  const TeacherHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final state = context.watch<TeacherState>();

    return Scaffold(
      backgroundColor: theme.backgroundColor,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: QAppHeader.gradient(
                icon: Icons.school,
                title: '师生',
                subtitle: '老师模式 · 辅导管理',
              ),
            ),

            // 统计卡片
            SliverToBoxAdapter(child: _buildStats(state, theme)),

            // 今日课程
            SliverToBoxAdapter(
              child: _buildSectionTitle('今日课程', Icons.today, theme),
            ),
            if (state.todaySessions.isEmpty)
              SliverToBoxAdapter(child: _buildEmptyHint('今天暂无课程安排', theme))
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate((ctx, i) {
                    final s = state.todaySessions[i];
                    return _buildSessionCard(s, theme);
                  }, childCount: state.todaySessions.length),
                ),
              ),

            // 待批改作业
            SliverToBoxAdapter(
              child: _buildSectionTitle('待完成作业', Icons.assignment, theme),
            ),
            if (state.pendingHomeworks.isEmpty)
              SliverToBoxAdapter(child: _buildEmptyHint('所有作业已完成', theme))
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate((ctx, i) {
                    final h = state.pendingHomeworks[i];
                    return _buildHomeworkCard(h, theme);
                  }, childCount: state.pendingHomeworks.length),
                ),
              ),

            // 最近课程
            SliverToBoxAdapter(
              child: _buildSectionTitle('最近课程', Icons.history, theme),
            ),
            if (state.sessions.isEmpty)
              SliverToBoxAdapter(child: _buildEmptyHint('暂无课程记录', theme))
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate((ctx, i) {
                    final recent = state.sessions.reversed.take(5).toList();
                    if (i >= recent.length) return null;
                    final s = recent[i];
                    return _buildRecentSessionTile(s, theme);
                  }, childCount: 5),
                ),
              ),

            const SliverPadding(padding: EdgeInsets.only(bottom: 100)),
          ],
        ),
      ),
    );
  }

  Widget _buildStats(TeacherState state, QThemeData theme) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      child: Row(
        children: [
          Expanded(
            child: _statCard(
              '本月收入',
              '¥${state.monthIncome.toInt()}',
              Icons.account_balance_wallet,
              theme.primaryColor,
              theme,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _statCard(
              '本月课时',
              '${state.monthSessionCount}节',
              Icons.schedule,
              theme.secondaryColor,
              theme,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _statCard(
              '活跃学生',
              '${state.activeStudentCount}',
              Icons.people,
              theme.successColor,
              theme,
            ),
          ),
        ],
      ),
    );
  }

  Widget _statCard(
    String label,
    String value,
    IconData icon,
    Color color,
    QThemeData theme,
  ) {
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
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: QTextStyles.titleMedium.copyWith(
              color: theme.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: QTextStyles.bodySmall.copyWith(color: theme.textHint),
          ),
        ],
      ),
    );
  }

  Widget _buildSessionCard(Session s, QThemeData theme) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: theme.shadows,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: theme.primaryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.menu_book, size: 20, color: theme.primaryColor),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${s.studentName} · ${s.subject}',
                  style: QTextStyles.bodyLarge.copyWith(
                    color: theme.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '${s.durationMinutes}分钟 · ¥${s.amount.toInt()}',
                  style: QTextStyles.bodySmall.copyWith(color: theme.textHint),
                ),
              ],
            ),
          ),
          Text(
            '${s.date.hour}:${s.date.minute.toString().padLeft(2, '0')}',
            style: QTextStyles.labelLarge.copyWith(
              color: theme.primaryColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHomeworkCard(Homework h, QThemeData theme) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: theme.shadows,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: theme.warningColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.assignment, size: 20, color: theme.warningColor),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  h.content,
                  style: QTextStyles.bodyMedium.copyWith(
                    color: theme.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '截止: ${h.dueDate.month}/${h.dueDate.day}',
                  style: QTextStyles.bodySmall.copyWith(color: theme.textHint),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentSessionTile(Session s, QThemeData theme) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(14),
        boxShadow: theme.shadows,
      ),
      child: Row(
        children: [
          Icon(Icons.menu_book, size: 18, color: theme.textHint),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              '${s.studentName} · ${s.subject}',
              style: QTextStyles.bodyMedium.copyWith(color: theme.textPrimary),
            ),
          ),
          Text(
            '${s.date.month}/${s.date.day}',
            style: QTextStyles.bodySmall.copyWith(color: theme.textHint),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyHint(String text, QThemeData theme) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 4, 20, 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: theme.shadows,
      ),
      child: Center(
        child: Text(
          text,
          style: QTextStyles.bodyMedium.copyWith(color: theme.textHint),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon, QThemeData theme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: theme.primaryColor),
          const SizedBox(width: 8),
          Text(
            title,
            style: QTextStyles.titleMedium.copyWith(
              color: theme.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
