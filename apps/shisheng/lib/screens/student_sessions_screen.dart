import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import '../state/student_state.dart';
import '../models/models.dart';

class StudentSessionsScreen extends StatelessWidget {
  const StudentSessionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final state = context.watch<StudentState>();

    return Scaffold(
      backgroundColor: theme.backgroundColor,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: QAppHeader.gradient(
                icon: Icons.event_note,
                title: '课程记录',
                subtitle: '${state.sessions.length} 条记录',
              ),
            ),

            // 简易日历
            SliverToBoxAdapter(child: _buildMiniCalendar(state, theme)),

            // 课程列表
            SliverToBoxAdapter(
              child: _buildSectionTitle('全部课程', Icons.list, theme),
            ),
            if (state.sessions.isEmpty)
              SliverToBoxAdapter(child: _buildEmpty(theme))
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate((ctx, i) {
                    final s = state.sessions.reversed.toList()[i];
                    return _buildSessionTile(s, theme);
                  }, childCount: state.sessions.length),
                ),
              ),

            const SliverPadding(padding: EdgeInsets.only(bottom: 100)),
          ],
        ),
      ),
    );
  }

  Widget _buildMiniCalendar(StudentState state, QThemeData theme) {
    final now = DateTime.now();
    final firstDay = DateTime(now.year, now.month, 1);
    final lastDay = DateTime(now.year, now.month + 1, 0);
    final startWeekday = firstDay.weekday % 7;
    final daysInMonth = lastDay.day;

    final sessionDates = state.sessions
        .where((s) => s.date.year == now.year && s.date.month == now.month)
        .map((s) => s.date.day)
        .toSet();

    final weekHeaders = ['日', '一', '二', '三', '四', '五', '六'];

    return Container(
      margin: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: theme.shadows,
      ),
      child: Column(
        children: [
          Text(
            '${now.year}年${now.month}月',
            style: QTextStyles.titleMedium.copyWith(
              color: theme.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: weekHeaders
                .map(
                  (w) => Expanded(
                    child: Center(
                      child: Text(
                        w,
                        style: QTextStyles.labelSmall.copyWith(
                          color: theme.textHint,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 4),
          ...List.generate((startWeekday + daysInMonth + 6) ~/ 7, (week) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 1),
              child: Row(
                children: List.generate(7, (wday) {
                  final day = week * 7 + wday - startWeekday + 1;
                  if (day < 1 || day > daysInMonth) {
                    return const Expanded(child: SizedBox());
                  }
                  final hasSession = sessionDates.contains(day);
                  final isToday = day == now.day;

                  return Expanded(
                    child: Container(
                      margin: const EdgeInsets.all(2),
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      decoration: BoxDecoration(
                        color: hasSession
                            ? theme.primaryColor.withValues(alpha: 0.12)
                            : null,
                        borderRadius: BorderRadius.circular(6),
                        border: isToday
                            ? Border.all(color: theme.primaryColor, width: 1.5)
                            : null,
                      ),
                      child: Center(
                        child: Text(
                          '$day',
                          style: QTextStyles.labelSmall.copyWith(
                            color: hasSession
                                ? theme.primaryColor
                                : isToday
                                ? theme.primaryColor
                                : theme.textSecondary,
                            fontWeight: isToday
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildSessionTile(Session s, QThemeData theme) {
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
                  s.subject,
                  style: QTextStyles.bodyLarge.copyWith(
                    color: theme.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '${s.durationMinutes}分钟 · ${s.studentName}老师',
                  style: QTextStyles.bodySmall.copyWith(color: theme.textHint),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '¥${s.amount.toInt()}',
                style: QTextStyles.bodyMedium.copyWith(
                  color: theme.primaryColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                _fmtDate(s.date),
                style: QTextStyles.bodySmall.copyWith(color: theme.textHint),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty(QThemeData theme) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 4, 20, 16),
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: theme.shadows,
      ),
      child: Center(
        child: Text(
          '暂无课程记录',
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

  String _fmtDate(DateTime d) =>
      '${d.month}/${d.day} ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
}
