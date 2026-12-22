import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import '../state/calendar_state.dart';

/// 日程列表页面 - 按日期分组展示所有日程
class EventsScreen extends StatelessWidget {
  const EventsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final state = context.watch<CalendarState>();

    return Scaffold(
      appBar: const QAppBar(title: '所有日程', showBack: false),
      body: state.events.isEmpty
          ? _buildEmptyState(theme)
          : _buildGroupedList(context, state, theme),
    );
  }

  Widget _buildEmptyState(QThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: theme.surfaceColor,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Icon(Icons.event_outlined, size: 40, color: theme.textHint),
          ),
          const SizedBox(height: 16),
          Text(
            '暂无日程',
            style: QTextStyles.titleMedium.copyWith(color: theme.textSecondary),
          ),
          const SizedBox(height: 8),
          Text(
            '点击日历页的加号按钮添加日程',
            style: QTextStyles.bodyMedium.copyWith(color: theme.textHint),
          ),
        ],
      ),
    );
  }

  Widget _buildGroupedList(
    BuildContext context,
    CalendarState state,
    QThemeData theme,
  ) {
    // 按日期分组
    final groupedEvents = <String, List<CalendarEvent>>{};
    final sortedEvents = state.events.toList()
      ..sort((a, b) => a.startTime.compareTo(b.startTime));

    for (final event in sortedEvents) {
      final dateKey =
          '${event.startTime.year}-${event.startTime.month.toString().padLeft(2, '0')}-${event.startTime.day.toString().padLeft(2, '0')}';
      groupedEvents.putIfAbsent(dateKey, () => []).add(event);
    }

    final dateKeys = groupedEvents.keys.toList();
    final totalItems =
        dateKeys.length +
        groupedEvents.values.fold<int>(0, (sum, list) => sum + list.length);

    return ListView.builder(
      padding: QSpacing.pagePadding,
      itemCount: totalItems,
      itemBuilder: (ctx, i) {
        int remaining = i;
        for (final dateKey in dateKeys) {
          final eventsInGroup = groupedEvents[dateKey]!;
          if (remaining == 0) {
            return _buildDateHeader(dateKey, eventsInGroup.length, theme);
          }
          remaining--;
          if (remaining < eventsInGroup.length) {
            return _buildEventItem(context, eventsInGroup[remaining], theme);
          }
          remaining -= eventsInGroup.length;
        }
        return const SizedBox();
      },
    );
  }

  Widget _buildDateHeader(String dateKey, int count, QThemeData theme) {
    final parts = dateKey.split('-');
    final month = int.parse(parts[1]);
    final day = int.parse(parts[2]);
    final date = DateTime(int.parse(parts[0]), month, day);
    final today = DateTime.now();
    final isToday =
        date.year == today.year &&
        date.month == today.month &&
        date.day == today.day;

    final weekdays = ['一', '二', '三', '四', '五', '六', '日'];
    final weekday = weekdays[(date.weekday - 1) % 7];

    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              gradient: isToday ? theme.gradient : null,
              color: isToday ? null : theme.surfaceColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              isToday ? '今天' : '$month月$day日',
              style: QTextStyles.labelLarge.copyWith(
                color: isToday ? QColors.pureWhite : theme.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '周$weekday',
            style: QTextStyles.bodyMedium.copyWith(color: theme.textSecondary),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: theme.primaryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '$count项',
              style: QTextStyles.labelSmall.copyWith(
                color: theme.primaryColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEventItem(
    BuildContext context,
    CalendarEvent event,
    QThemeData theme,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: theme.shadows,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _showEventOptions(context, event),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // 左侧色条
                Container(
                  width: 4,
                  height: 36,
                  decoration: BoxDecoration(
                    gradient: theme.gradient,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 12),
                // 事件信息
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        event.title,
                        style: QTextStyles.bodyLarge.copyWith(
                          color: theme.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.access_time,
                            size: 14,
                            color: theme.textHint,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            event.isAllDay
                                ? '全天'
                                : '${event.startTime.hour}:${event.startTime.minute.toString().padLeft(2, '0')}',
                            style: QTextStyles.bodySmall.copyWith(
                              color: theme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: theme.textHint, size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showEventOptions(BuildContext context, CalendarEvent event) {
    final theme = QThemeProvider.of(context);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: theme.cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          event.title,
          style: QTextStyles.titleMedium.copyWith(color: theme.textPrimary),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (event.description != null) ...[
              Text(
                event.description!,
                style: QTextStyles.bodyMedium.copyWith(
                  color: theme.textSecondary,
                ),
              ),
              const SizedBox(height: 12),
            ],
            Row(
              children: [
                Icon(Icons.access_time, size: 16, color: theme.textHint),
                const SizedBox(width: 6),
                Text(
                  event.isAllDay
                      ? '全天'
                      : '${event.startTime.hour}:${event.startTime.minute.toString().padLeft(2, '0')}',
                  style: QTextStyles.bodyMedium.copyWith(
                    color: theme.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              '取消',
              style: QTextStyles.bodyLarge.copyWith(color: theme.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              _confirmDelete(context, event);
            },
            child: Text(
              '删除',
              style: QTextStyles.bodyLarge.copyWith(color: theme.errorColor),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, CalendarEvent event) {
    final state = context.read<CalendarState>();
    final theme = QThemeProvider.of(context);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: theme.cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          '删除日程',
          style: QTextStyles.titleMedium.copyWith(color: theme.textPrimary),
        ),
        content: Text(
          '确定要删除 "${event.title}" 吗？',
          style: QTextStyles.bodyLarge.copyWith(color: theme.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              '取消',
              style: QTextStyles.bodyLarge.copyWith(color: theme.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () async {
              await state.removeEvent(event.id);
              if (ctx.mounted) Navigator.of(ctx).pop();
            },
            child: Text(
              '删除',
              style: QTextStyles.bodyLarge.copyWith(color: theme.errorColor),
            ),
          ),
        ],
      ),
    );
  }
}
