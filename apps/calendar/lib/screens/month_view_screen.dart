import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import '../state/calendar_state.dart';
import '../utils/calendar_theme.dart';
import '../utils/lunar_calendar.dart';

/// 月历视图 —— 月历 Tab 内容
///
/// 仅包含月历网格卡片与选中日日程列表卡片两部分。
/// 顶部应用栏与底部导航栏由父级提供，此处不渲染。
class MonthViewScreen extends StatelessWidget {
  const MonthViewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final state = context.watch<CalendarState>();

    return Container(
      color: theme.backgroundColor,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildMonthCard(theme, state),
            const SizedBox(height: 16),
            _buildScheduleCard(theme, state),
          ],
        ),
      ),
    );
  }

  // ============ 月历网格卡片 ============

  Widget _buildMonthCard(QThemeData theme, CalendarState state) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: QRadii.lgRadius,
        border: Border.all(color: QColors.warmBorder),
      ),
      child: Column(
        children: [
          _buildMonthHeader(theme, state),
          const SizedBox(height: 8),
          _buildWeekdayHeader(theme),
          const SizedBox(height: 4),
          _buildDateGrid(theme, state),
        ],
      ),
    );
  }

  /// 月份切换头：左箭头 + "2026年7月" + 右箭头 + 右侧"今天"按钮
  Widget _buildMonthHeader(QThemeData theme, CalendarState state) {
    return Row(
      children: [
        _buildNavArrow(
          PhosphorIconsRegular.caretLeft,
          theme,
          () => state.changeMonth(-1),
        ),
        Text(
          '${state.focusedMonth.year}年${state.focusedMonth.month}月',
          style: QTextStyles.titleMedium.copyWith(
            color: theme.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        _buildNavArrow(
          PhosphorIconsRegular.caretRight,
          theme,
          () => state.changeMonth(1),
        ),
        const Spacer(),
        TextButton(
          onPressed: () => _goToToday(state),
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(
            '今天',
            style: QTextStyles.labelLarge.copyWith(
              color: theme.primaryColor,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNavArrow(IconData icon, QThemeData theme, VoidCallback onTap) {
    return Material(
      color: Colors.transparent,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: PhosphorIcon(icon, size: 20, color: theme.textSecondary),
        ),
      ),
    );
  }

  /// 跳回今天：将聚焦月份切换到今天所在月，并选中今天
  void _goToToday(CalendarState state) {
    final now = DateTime.now();
    final delta =
        (now.year - state.focusedMonth.year) * 12 +
        (now.month - state.focusedMonth.month);
    if (delta != 0) {
      state.changeMonth(delta);
    }
    state.selectDate(now);
  }

  /// 星期标题行：一 二 三 四 五 六 日，周末用浅色
  Widget _buildWeekdayHeader(QThemeData theme) {
    const labels = ['一', '二', '三', '四', '五', '六', '日'];
    return Row(
      children: [
        for (var i = 0; i < 7; i++)
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 8),
              alignment: Alignment.center,
              child: Text(
                labels[i],
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: i >= 5 ? theme.textHint : theme.textSecondary,
                ),
              ),
            ),
          ),
      ],
    );
  }

  /// 日期网格：7 列，每格 aspect 1:1，从周一算起，首行补上月末尾日期
  Widget _buildDateGrid(QThemeData theme, CalendarState state) {
    final focused = state.focusedMonth;
    final firstOfMonth = DateTime(focused.year, focused.month, 1);
    // 周一为起始：firstOfMonth.weekday 中 Mon=1..Sun=7，offset 即首行来自上月的天数
    final offset = firstOfMonth.weekday - 1;
    final gridStart = firstOfMonth.subtract(Duration(days: offset));
    final daysInMonth = DateTime(focused.year, focused.month + 1, 0).day;
    // 向上取整为整周
    final totalCells = ((offset + daysInMonth + 6) ~/ 7) * 7;
    final rows = totalCells ~/ 7;
    final now = DateTime.now();
    final selected = state.selectedDate;

    return Column(
      children: [
        for (var r = 0; r < rows; r++)
          Row(
            children: [
              for (var c = 0; c < 7; c++)
                Expanded(
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: _buildDayCell(
                      theme: theme,
                      state: state,
                      day: gridStart.add(Duration(days: r * 7 + c)),
                      focused: focused,
                      now: now,
                      selected: selected,
                    ),
                  ),
                ),
            ],
          ),
      ],
    );
  }

  Widget _buildDayCell({
    required QThemeData theme,
    required CalendarState state,
    required DateTime day,
    required DateTime focused,
    required DateTime now,
    required DateTime selected,
  }) {
    final isOtherMonth =
        day.year != focused.year || day.month != focused.month;

    // 非当月日期：保留网格占位但不渲染任何内容，避免视觉干扰
    if (isOtherMonth) {
      return const SizedBox();
    }

    final isToday =
        day.year == now.year && day.month == now.month && day.day == now.day;
    final isSelected = day.year == selected.year &&
        day.month == selected.month &&
        day.day == selected.day;
    final isWeekend =
        day.weekday == DateTime.saturday || day.weekday == DateTime.sunday;

    final eventCount = state.events.where((e) => e.matchesDate(day)).length;
    final hasEvents = eventCount > 0;

    final Color bgColor;
    final Color textColor;
    final FontWeight weight;
    if (isToday) {
      bgColor = theme.primaryColor;
      textColor = QColors.pureWhite;
      weight = FontWeight.w700;
    } else if (isSelected) {
      bgColor = theme.primaryColor.withValues(alpha: 0.12);
      textColor = theme.primaryColor;
      weight = FontWeight.w700;
    } else {
      bgColor = Colors.transparent;
      weight = FontWeight.w600;
      if (isWeekend) {
        textColor = theme.textSecondary;
      } else {
        textColor = theme.textPrimary;
      }
    }

    final Color dotColor;
    if (isToday) {
      dotColor = QColors.pureWhite;
    } else {
      dotColor = theme.primaryColor;
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => state.selectDate(day),
      child: Padding(
        padding: const EdgeInsets.all(1),
        child: Container(
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: QRadii.mdRadius,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${day.day}',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: weight,
                  color: textColor,
                  height: 1,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
              // 假期 / 农历副标签
              _buildDaySubLabel(theme, day, isToday),
              if (hasEvents)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var i = 0; i < (eventCount < 3 ? eventCount : 3); i++)
                        Container(
                          width: 4,
                          height: 4,
                          margin: const EdgeInsets.symmetric(horizontal: 1.5),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: dotColor,
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // —— 假期 / 农历副标签（月历网格用，更紧凑） ——

  Widget _buildDaySubLabel(QThemeData theme, DateTime day, bool isToday) {
    final holiday = LunarCalendar.getHoliday(day);
    if (holiday != null) {
      final color = LunarCalendar.getHolidayColor(holiday);
      return Padding(
        padding: const EdgeInsets.only(top: 1),
        child: Text(
          holiday,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 8,
            fontWeight: FontWeight.w700,
            color: isToday ? QColors.pureWhite.withValues(alpha: 0.9) : color,
            height: 1.1,
          ),
        ),
      );
    }
    final lunar = LunarCalendar.getLunarDay(day);
    if (lunar.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 1),
      child: Text(
        lunar,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 8,
          fontWeight: FontWeight.w400,
          color: isToday
              ? QColors.pureWhite.withValues(alpha: 0.7)
              : theme.textHint,
          height: 1.1,
        ),
      ),
    );
  }

  // ============ 选中日日程列表卡片 ============

  Widget _buildScheduleCard(QThemeData theme, CalendarState state) {
    final events = state.selectedDateEvents;

    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: QRadii.lgRadius,
        border: Border.all(color: QColors.warmBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildScheduleHeader(theme, state, events.length),
          if (events.isEmpty)
            _buildEmptyState(theme)
          else
            for (var i = 0; i < events.length; i++)
              _buildScheduleItem(theme, events[i], isFirst: i == 0),
        ],
      ),
    );
  }

  /// 标题行："7月27日 日程" + 右侧数量 chip
  Widget _buildScheduleHeader(QThemeData theme, CalendarState state, int count) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Row(
        children: [
          Text(
            '${state.selectedDate.month}月${state.selectedDate.day}日 日程',
            style: QTextStyles.titleSmall.copyWith(
              color: theme.textPrimary,
              fontWeight: FontWeight.w700,
              fontSize: 17,
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: QColors.warmMuted,
              borderRadius: QRadii.fullRadius,
            ),
            child: Text(
              '$count 项',
              style: QTextStyles.labelSmall.copyWith(
                color: theme.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 事件项：左侧图标徽标 + 标题(加粗) + 时间副标题
  Widget _buildScheduleItem(
    QThemeData theme,
    CalendarEvent event, {
    required bool isFirst,
  }) {
    final template = event.templateKey != null
        ? EventTemplate.values
              .where((t) => t.name == event.templateKey)
              .firstOrNull
        : EventTemplate.detectFromTitle(event.title);
    final iconData = template?.icon ?? PhosphorIconsFill.pushPin;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: theme.cardColor,
        border: isFirst
            ? null
            : Border(top: BorderSide(color: QColors.warmDivider)),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: theme.primaryColor.withValues(alpha: 0.12),
              borderRadius: QRadii.mdRadius,
            ),
            child: PhosphorIcon(iconData, size: 20, color: theme.primaryColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event.title,
                  style: QTextStyles.bodyMedium.copyWith(
                    color: theme.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  _eventSubtitle(event),
                  style: QTextStyles.bodySmall
                      .copyWith(color: theme.textSecondary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _eventSubtitle(CalendarEvent event) {
    if (event.isAllDay) {
      final loc = event.location;
      return (loc != null && loc.isNotEmpty) ? '全天 · $loc' : '全天';
    }
    final hh = event.startTime.hour.toString().padLeft(2, '0');
    final mm = event.startTime.minute.toString().padLeft(2, '0');
    final time = '$hh:$mm';
    final loc = event.location;
    return (loc != null && loc.isNotEmpty) ? '$time · $loc' : time;
  }

  /// 空状态：居中"暂无日程"提示
  Widget _buildEmptyState(QThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PhosphorIcon(
              PhosphorIconsRegular.calendarBlank,
              size: 32,
              color: theme.textHint.withValues(alpha: 0.4),
            ),
            const SizedBox(height: 8),
            Text(
              '暂无日程',
              style: QTextStyles.bodyMedium.copyWith(color: theme.textHint),
            ),
          ],
        ),
      ),
    );
  }
}
