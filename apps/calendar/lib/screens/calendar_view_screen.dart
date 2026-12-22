import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import '../state/calendar_state.dart';
import '../utils/calendar_theme.dart';
import '../utils/lunar_calendar.dart';
import 'add_event_screen.dart';
import 'month_view_screen.dart';
import 'calendar_brain_page.dart';

/// 日历主屏幕 —— 对齐设计稿 calendar.html（app-sprout 新芽绿）
///
/// 结构：应用头(56) + 内容区(IndexedStack 三 Tab) + 底部导航(日程/月历/设置) + 浮动 FAB。
/// 日程 Tab = 周日历条 + 今日日程时间轴(上午/下午/晚上)。
class CalendarViewScreen extends StatefulWidget {
  const CalendarViewScreen({super.key});

  @override
  State<CalendarViewScreen> createState() => _CalendarViewScreenState();
}

class _CalendarViewScreenState extends State<CalendarViewScreen>
    with WidgetsBindingObserver {
  int _currentTab = 0;
  bool _showBrainPage = false;

  static const _tabTitles = ['日程管理', '月历', '设置'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      context.read<CalendarState>().checkForUpdates();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    return Stack(
      children: [
        Scaffold(
          backgroundColor: theme.backgroundColor,
          body: Column(
            children: [
              _buildHeader(theme),
              Expanded(
                child: IndexedStack(
                  index: _currentTab,
                  children: [
                    _ScheduleTab(
                      onEventTap: (e) => _showEventOptions(context, e),
                      onShowAll: () => _showAllEvents(context),
                    ),
                    const MonthViewScreen(),
                    _SettingsTab(onShowAll: () => _showAllEvents(context)),
                  ],
                ),
              ),
            ],
          ),
          floatingActionButton:
              (_currentTab == 0 && !_showBrainPage) ? _buildFab(theme) : null,
          floatingActionButtonLocation:
              FloatingActionButtonLocation.endFloat,
          bottomNavigationBar: _buildBottomNav(theme),
        ),
        if (_showBrainPage)
          CalendarBrainPage(
            onClose: () => setState(() => _showBrainPage = false),
          ),
      ],
    );
  }

  // ============ 应用头 ============

  Widget _buildHeader(QThemeData theme) {
    return Container(
      decoration: const BoxDecoration(
        color: QColors.warmCard,
        border: Border(bottom: BorderSide(color: QColors.warmDivider, width: 1)),
      ),
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 56,
          child: Row(
            children: [
              _buildHeaderIcon(
                theme,
                icon: PhosphorIconsFill.arrowLeft,
                onTap: () => Navigator.of(context).maybePop(),
              ),
              Expanded(
                child: Center(
                  child: Text(
                    _tabTitles[_currentTab],
                    style: QTextStyles.titleMedium.copyWith(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: theme.textPrimary,
                    ),
                  ),
                ),
              ),
              if (_currentTab != 2)
                _buildHeaderIcon(
                  theme,
                  icon: PhosphorIconsFill.sparkle,
                  onTap: () => setState(() => _showBrainPage = true),
                )
              else
                const SizedBox(width: 44),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderIcon(
    QThemeData theme, {
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(QRadii.md),
      child: SizedBox(
        width: 44,
        height: 44,
        child: Center(
          child: PhosphorIcon(icon, size: 22, color: theme.textPrimary),
        ),
      ),
    );
  }

  // ============ 浮动添加按钮 ============

  Widget _buildFab(QThemeData theme) {
    return FloatingActionButton(
      heroTag: 'add_event',
      backgroundColor: theme.primaryColor,
      elevation: 4,
      highlightElevation: 6,
      shape: const CircleBorder(),
      onPressed: () => _addEvent(context),
      child: PhosphorIcon(PhosphorIconsFill.plus, size: 24, color: QColors.pureWhite),
    );
  }

  // ============ 底部导航 ============

  Widget _buildBottomNav(QThemeData theme) {
    const items = <({String label, IconData icon})>[
      (label: '日程', icon: PhosphorIconsFill.calendarCheck),
      (label: '月历', icon: PhosphorIconsFill.calendar),
      (label: '设置', icon: PhosphorIconsFill.gearSix),
    ];
    return Container(
      decoration: const BoxDecoration(
        color: QColors.warmCard,
        border: Border(top: BorderSide(color: QColors.warmDivider, width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 56,
          child: Row(
            children: List.generate(items.length, (i) {
              final active = i == _currentTab;
              final it = items[i];
              return Expanded(
                child: InkWell(
                  onTap: () => setState(() => _currentTab = i),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      PhosphorIcon(
                        it.icon,
                        size: 22,
                        color: active ? theme.primaryColor : theme.textHint,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        it.label,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                          color: active ? theme.primaryColor : theme.textHint,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }

  // ============ 操作 ============

  void _addEvent(BuildContext context) {
    final state = context.read<CalendarState>();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AddEventScreen(preselectedDate: state.selectedDate),
      ),
    );
  }

  void _showEventOptions(BuildContext context, CalendarEvent event) {
    final theme = QThemeProvider.of(context);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: theme.cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: theme.textHint.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            ListTile(
              leading: PhosphorIcon(
                PhosphorIconsFill.pencilSimple,
                color: theme.primaryColor,
              ),
              title: Text('编辑', style: QTextStyles.bodyMedium.copyWith(color: theme.textPrimary)),
              onTap: () {
                Navigator.pop(ctx);
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => AddEventScreen(editEvent: event)),
                );
              },
            ),
            ListTile(
              leading: PhosphorIcon(PhosphorIconsFill.trash, color: theme.errorColor),
              title: Text('删除', style: QTextStyles.bodyMedium.copyWith(color: theme.errorColor)),
              onTap: () {
                Navigator.pop(ctx);
                _confirmDelete(context, event);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, CalendarEvent event) {
    final theme = QThemeProvider.of(context);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: theme.cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('删除日程',
            style: QTextStyles.titleSmall.copyWith(color: theme.textPrimary)),
        content: Text('确定要删除 "${event.title}" 吗？',
            style: QTextStyles.bodyMedium.copyWith(color: theme.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('取消',
                style: QTextStyles.bodyMedium.copyWith(color: theme.textSecondary)),
          ),
          TextButton(
            onPressed: () async {
              await context.read<CalendarState>().removeEvent(event.id);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: Text('删除',
                style: QTextStyles.bodyMedium.copyWith(color: theme.errorColor)),
          ),
        ],
      ),
    );
  }

  void _showAllEvents(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _AllEventsSheet(),
    );
  }
}

// ============================================================
// 日程 Tab —— 周日历条 + 时间轴
// ============================================================

class _ScheduleTab extends StatefulWidget {
  final void Function(CalendarEvent) onEventTap;
  final VoidCallback onShowAll;
  const _ScheduleTab({required this.onEventTap, required this.onShowAll});

  @override
  State<_ScheduleTab> createState() => _ScheduleTabState();
}

class _ScheduleTabState extends State<_ScheduleTab> {
  final _weekCtrl = PageController(initialPage: 500);
  static const _center = 500;
  int _currentPage = 500;

  /// 周一为起始：根据页码返回该周周一
  DateTime _weekStart(int page) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final monday = today.subtract(Duration(days: today.weekday - 1));
    return monday.add(Duration(days: (page - _center) * 7));
  }

  @override
  void dispose() {
    _weekCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final state = context.watch<CalendarState>();
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 96),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildWeekStrip(theme, state),
          const SizedBox(height: 16),
          _buildTimelineCard(theme, state),
        ],
      ),
    );
  }

  // —— 周日历条 ——

  Widget _buildWeekStrip(QThemeData theme, CalendarState state) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: QRadii.lgRadius,
        border: Border.all(color: QColors.warmBorder, width: 1),
      ),
      child: Column(
        children: [
          _buildStripHead(theme),
          const SizedBox(height: 8),
          SizedBox(
            height: 82,
            child: PageView.builder(
              controller: _weekCtrl,
              itemCount: 1001,
              onPageChanged: (p) => setState(() => _currentPage = p),
              itemBuilder: (_, page) {
                final start = _weekStart(page);
                return Row(
                  children: List.generate(7, (i) {
                    final day = start.add(Duration(days: i));
                    return Expanded(
                      child: _buildDayCell(theme, state, day),
                    );
                  }),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStripHead(QThemeData theme) {
    final start = _weekStart(_currentPage);
    final end = start.add(const Duration(days: 6));
    String label;
    if (start.month == end.month) {
      label = '${start.year}年${start.month}月';
    } else {
      label = '${start.year}年${start.month}月 - ${end.month}月';
    }
    return Row(
      children: [
        Text(
          label,
          style: QTextStyles.titleSmall.copyWith(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: theme.textPrimary,
          ),
        ),
        const Spacer(),
        _buildNavArrow(theme, PhosphorIconsFill.caretLeft, () {
          _weekCtrl.previousPage(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
          );
        }),
        const SizedBox(width: 4),
        _buildNavArrow(theme, PhosphorIconsFill.caretRight, () {
          _weekCtrl.nextPage(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
          );
        }),
      ],
    );
  }

  Widget _buildNavArrow(QThemeData theme, IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(QRadii.full),
      child: Container(
        width: 28,
        height: 28,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: QColors.warmBorder, width: 1),
          color: theme.cardColor,
        ),
        child: PhosphorIcon(icon, size: 16, color: theme.textSecondary),
      ),
    );
  }

  Widget _buildDayCell(QThemeData theme, CalendarState state, DateTime day) {
    final now = DateTime.now();
    final isToday =
        day.year == now.year && day.month == now.month && day.day == now.day;
    final selected = state.selectedDate;
    final isSelected = day.year == selected.year &&
        day.month == selected.month &&
        day.day == selected.day;
    final hasEvents = state.hasEventsOnDay(day);

    const weekdays = ['一', '二', '三', '四', '五', '六', '日'];

    Color dateBg;
    Color dateFg;
    Color dayBg = Colors.transparent;
    Color weekdayColor = theme.textHint;

    if (isSelected) {
      dateBg = theme.primaryColor;
      dateFg = QColors.pureWhite;
      dayBg = theme.primaryColor.withValues(alpha: 0.12);
      weekdayColor = theme.primaryColor;
    } else if (isToday) {
      dateBg = QColors.warmMuted;
      dateFg = theme.textPrimary;
    } else {
      dateBg = Colors.transparent;
      dateFg = theme.textPrimary;
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => state.selectDate(day),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        margin: const EdgeInsets.symmetric(horizontal: 2),
        decoration: BoxDecoration(
          color: dayBg,
          borderRadius: QRadii.mdRadius,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              weekdays[day.weekday - 1],
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: weekdayColor,
              ),
            ),
            const SizedBox(height: 4),
            Container(
              width: 28,
              height: 28,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: dateBg,
                shape: BoxShape.circle,
              ),
              child: Text(
                '${day.day}',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: dateFg,
                  height: 1,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
            const SizedBox(height: 3),
            // 假期 / 农历显示（优先假期名，否则显示农历日）
            SizedBox(
              height: 14,
              child: _buildDaySubLabel(theme, day, isSelected),
            ),
            // 事件指示点
            if (hasEvents)
              Container(
                width: 4,
                height: 4,
                margin: const EdgeInsets.only(top: 2),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected ? QColors.pureWhite : theme.primaryColor,
                ),
              ),
          ],
        ),
      ),
    );
  }

  // —— 假期 / 农历副标签 ——

  Widget _buildDaySubLabel(QThemeData theme, DateTime day, bool isSelected) {
    final holiday = LunarCalendar.getHoliday(day);
    if (holiday != null) {
      final color = LunarCalendar.getHolidayColor(holiday);
      return Text(
        holiday,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 9.5,
          fontWeight: FontWeight.w700,
          color: isSelected ? QColors.pureWhite.withValues(alpha: 0.9) : color,
        ),
      );
    }
    final lunar = LunarCalendar.getLunarDay(day);
    if (lunar.isEmpty) return const SizedBox();
    return Text(
      lunar,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: 9.5,
        fontWeight: FontWeight.w400,
        color: isSelected
            ? QColors.pureWhite.withValues(alpha: 0.75)
            : theme.textHint,
      ),
    );
  }

  // —— 今日日程时间轴 ——

  Widget _buildTimelineCard(QThemeData theme, CalendarState state) {
    final events = state.selectedDateEvents;
    final segments = _segmentEvents(events);

    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: QRadii.lgRadius,
        border: Border.all(color: QColors.warmBorder, width: 1),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildTimelineHead(theme, state, events.length),
          const SizedBox(height: 4),
          if (events.isEmpty)
            _buildEmpty(theme)
          else
            for (final seg in segments) ...[
              _buildSegment(theme, seg),
              if (seg != segments.last) const SizedBox(height: 4),
            ],
        ],
      ),
    );
  }

  Widget _buildTimelineHead(QThemeData theme, CalendarState state, int count) {
    final d = state.selectedDate;
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: theme.primaryColor.withValues(alpha: 0.12),
            borderRadius: QRadii.mdRadius,
          ),
          child: PhosphorIcon(
            PhosphorIconsFill.calendarCheck,
            size: 18,
            color: theme.primaryColor,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            '${d.month}月${d.day}日 日程',
            style: QTextStyles.titleSmall.copyWith(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: theme.textPrimary,
            ),
          ),
        ),
        GestureDetector(
          onTap: widget.onShowAll,
          child: Container(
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
        ),
      ],
    );
  }

  Widget _buildSegment(QThemeData theme, _Segment seg) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(
            seg.title,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: theme.primaryColor,
              letterSpacing: 0.2,
            ),
          ),
        ),
        for (var i = 0; i < seg.events.length; i++)
          _buildTimelineEvent(theme, seg.events[i],
              isLast: i == seg.events.length - 1),
      ],
    );
  }

  Widget _buildTimelineEvent(
    QThemeData theme,
    CalendarEvent event, {
    required bool isLast,
  }) {
    final template = event.templateKey != null
        ? EventTemplate.values
              .where((t) => t.name == event.templateKey)
              .firstOrNull
        : EventTemplate.detectFromTitle(event.title);
    final categoryLabel = template?.label ?? '其他';
    final time = event.isAllDay
        ? '全天'
        : '${event.startTime.hour.toString().padLeft(2, '0')}:${event.startTime.minute.toString().padLeft(2, '0')}';

    return InkWell(
      onTap: () => widget.onEventTap(event),
      borderRadius: QRadii.smRadius,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 时间列
            SizedBox(
              width: 44,
              child: Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  time,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: theme.textPrimary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                    height: 1.4,
                  ),
                ),
              ),
            ),
            // 时间轴轨道：圆点 + 连接线
            SizedBox(
              width: 20,
              child: Stack(
                children: [
                  if (!isLast)
                    Positioned(
                      left: 9,
                      top: 20,
                      bottom: 0,
                      child: Container(
                        width: 2,
                        color: theme.primaryColor.withValues(alpha: 0.25),
                      ),
                    ),
                  Positioned(
                    left: 5,
                    top: 12,
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: theme.primaryColor,
                        border: Border.all(color: theme.cardColor, width: 3),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // 内容
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(left: 12, top: 8, bottom: 12, right: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            event.title,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: theme.textPrimary,
                              height: 1.3,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (event.location != null && event.location!.isNotEmpty) ...[
                            const SizedBox(height: 3),
                            Row(
                              children: [
                                PhosphorIcon(
                                  PhosphorIconsFill.mapPin,
                                  size: 12,
                                  color: theme.textHint,
                                ),
                                const SizedBox(width: 3),
                                Expanded(
                                  child: Text(
                                    event.location!,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: theme.textSecondary,
                                      height: 1.4,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      margin: const EdgeInsets.only(top: 2),
                      decoration: BoxDecoration(
                        color: theme.primaryColor.withValues(alpha: 0.12),
                        borderRadius: QRadii.fullRadius,
                      ),
                      child: Text(
                        categoryLabel,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: theme.primaryColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty(QThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PhosphorIcon(
              PhosphorIconsRegular.calendarBlank,
              size: 36,
              color: theme.textHint.withValues(alpha: 0.4),
            ),
            const SizedBox(height: 10),
            Text('暂无日程', style: QTextStyles.bodyMedium.copyWith(color: theme.textHint)),
            const SizedBox(height: 4),
            Text('点击右下角 + 添加日程',
                style: QTextStyles.bodySmall.copyWith(color: theme.textHint)),
          ],
        ),
      ),
    );
  }

  /// 按时段分组：全天 → 上午(<12) → 下午(12~18) → 晚上(>=18)
  List<_Segment> _segmentEvents(List<CalendarEvent> events) {
    final sorted = List<CalendarEvent>.from(events)
      ..sort((a, b) => a.startTime.compareTo(b.startTime));
    final allDay = sorted.where((e) => e.isAllDay).toList();
    final morning = sorted.where((e) => !e.isAllDay && e.startTime.hour < 12).toList();
    final afternoon = sorted
        .where((e) => !e.isAllDay && e.startTime.hour >= 12 && e.startTime.hour < 18)
        .toList();
    final evening = sorted.where((e) => !e.isAllDay && e.startTime.hour >= 18).toList();
    return [
      if (allDay.isNotEmpty) _Segment('全天', allDay),
      if (morning.isNotEmpty) _Segment('上午', morning),
      if (afternoon.isNotEmpty) _Segment('下午', afternoon),
      if (evening.isNotEmpty) _Segment('晚上', evening),
    ];
  }
}

class _Segment {
  final String title;
  final List<CalendarEvent> events;
  const _Segment(this.title, this.events);
}

// ============================================================
// 设置 Tab —— 简洁信息页
// ============================================================

class _SettingsTab extends StatelessWidget {
  final VoidCallback onShowAll;
  const _SettingsTab({required this.onShowAll});

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildAppCard(theme),
          const SizedBox(height: 12),
          _buildActionCard(theme),
          const SizedBox(height: 12),
          _buildAboutCard(theme),
        ],
      ),
    );
  }

  Widget _buildAppCard(QThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: theme.gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: QRadii.lgRadius,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              PhosphorIcon(PhosphorIconsFill.calendarDots, size: 28, color: QColors.pureWhite),
              const SizedBox(width: 10),
              Text('清诚日历',
                  style: QTextStyles.titleMedium.copyWith(
                    color: QColors.pureWhite,
                    fontWeight: FontWeight.w700,
                  )),
            ],
          ),
          const SizedBox(height: 12),
          Text('管理您的每一天 · 新芽绿主题',
              style: QTextStyles.bodySmall.copyWith(
                color: QColors.pureWhite.withValues(alpha: 0.85),
              )),
        ],
      ),
    );
  }

  Widget _buildActionCard(QThemeData theme) {
    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: QRadii.lgRadius,
        border: Border.all(color: QColors.warmBorder, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          ListTile(
            leading: PhosphorIcon(PhosphorIconsFill.listBullets, color: theme.primaryColor),
            title: Text('全部日程', style: QTextStyles.bodyMedium.copyWith(color: theme.textPrimary)),
            subtitle: Text('查看当前、过去与长期日程',
                style: QTextStyles.bodySmall.copyWith(color: theme.textHint)),
            trailing: PhosphorIcon(PhosphorIconsFill.caretRight, size: 16, color: theme.textHint),
            onTap: onShowAll,
          ),
          const Divider(height: 1, color: QColors.warmDivider, indent: 16, endIndent: 16),
          ListTile(
            leading: PhosphorIcon(PhosphorIconsFill.info, color: theme.primaryColor),
            title: Text('主题', style: QTextStyles.bodyMedium.copyWith(color: theme.textPrimary)),
            subtitle: Text('新芽绿 · app-sprout',
                style: QTextStyles.bodySmall.copyWith(color: theme.textHint)),
          ),
        ],
      ),
    );
  }

  Widget _buildAboutCard(QThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: QRadii.lgRadius,
        border: Border.all(color: QColors.warmBorder, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('关于',
              style: QTextStyles.labelLarge.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: theme.textHint,
              )),
          const SizedBox(height: 8),
          Text('清诚日历 v1.0.0',
              style: QTextStyles.bodyMedium.copyWith(color: theme.textSecondary)),
          const SizedBox(height: 4),
          Text('清诚家族生态 · 日历模块',
              style: QTextStyles.bodySmall.copyWith(color: theme.textHint)),
        ],
      ),
    );
  }
}

// ============================================================
// 全部日程弹出面板（当前 / 过去 / 长期）
// ============================================================

class _AllEventsSheet extends StatefulWidget {
  const _AllEventsSheet();
  @override
  State<_AllEventsSheet> createState() => _AllEventsSheetState();
}

class _AllEventsSheetState extends State<_AllEventsSheet>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final state = context.watch<CalendarState>();
    return Container(
      height: MediaQuery.of(context).size.height * 0.78,
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: theme.textHint.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Text('全部日程',
                    style: QTextStyles.titleMedium.copyWith(
                      color: theme.textPrimary,
                      fontWeight: FontWeight.w700,
                    )),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              color: QColors.warmMuted,
              borderRadius: BorderRadius.circular(10),
            ),
            child: TabBar(
              controller: _tabController,
              indicatorSize: TabBarIndicatorSize.tab,
              indicator: BoxDecoration(
                color: theme.primaryColor,
                borderRadius: BorderRadius.circular(8),
              ),
              labelColor: QColors.pureWhite,
              unselectedLabelColor: theme.textSecondary,
              labelStyle: QTextStyles.labelMedium.copyWith(fontWeight: FontWeight.w600),
              unselectedLabelStyle: QTextStyles.labelMedium,
              dividerColor: Colors.transparent,
              tabs: const [Tab(text: '当前'), Tab(text: '过去'), Tab(text: '长期')],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildList(theme, state.upcomingEvents, '暂无即将到来的日程'),
                _buildList(theme, state.pastEvents, '暂无过去的日程'),
                _buildList(theme, state.recurringEvents, '暂无长期日程', isRecurring: true),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildList(QThemeData theme, List<CalendarEvent> events, String emptyText,
      {bool isRecurring = false}) {
    if (events.isEmpty) {
      return Center(
        child: Text(emptyText, style: QTextStyles.bodyMedium.copyWith(color: theme.textHint)),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: events.length,
      itemBuilder: (ctx, i) => _buildItem(theme, events[i], isRecurring),
    );
  }

  Widget _buildItem(QThemeData theme, CalendarEvent event, bool isRecurring) {
    final template = event.templateKey != null
        ? EventTemplate.values
              .where((t) => t.name == event.templateKey)
              .firstOrNull
        : EventTemplate.detectFromTitle(event.title);
    final eventColor = template?.color ?? theme.primaryColor;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: QColors.warmMuted,
        borderRadius: BorderRadius.circular(10),
      ),
      child: ListTile(
        dense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        leading: PhosphorIcon(
          isRecurring ? PhosphorIconsFill.repeat : (template?.icon ?? PhosphorIconsFill.pushPin),
          size: 20,
          color: eventColor,
        ),
        title: Text(event.title,
            style: QTextStyles.bodyMedium.copyWith(
              color: theme.textPrimary,
              fontWeight: FontWeight.w600,
            )),
        subtitle: Text(
          event.isAllDay
              ? '全天 · ${event.startTime.month}月${event.startTime.day}日'
              : '${event.startTime.month}月${event.startTime.day}日 ${event.startTime.hour}:${event.startTime.minute.toString().padLeft(2, '0')}',
          style: QTextStyles.bodySmall.copyWith(color: theme.textHint),
        ),
        trailing: IconButton(
          icon: PhosphorIcon(PhosphorIconsFill.trash, size: 18, color: theme.textHint),
          onPressed: () async =>
              await context.read<CalendarState>().removeEvent(event.id),
        ),
      ),
    );
  }
}
