import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import 'package:uuid/uuid.dart';
import '../state/teacher_state.dart';
import '../models/models.dart';

class TeacherSessionsScreen extends StatefulWidget {
  const TeacherSessionsScreen({super.key});

  @override
  State<TeacherSessionsScreen> createState() => _TeacherSessionsScreenState();
}

class _TeacherSessionsScreenState extends State<TeacherSessionsScreen> {
  int _tabIndex = 0; // 0=排课, 1=记录
  DateTime _weekStart = _mondayOf(DateTime.now());
  DateTime? _selectedDay;

  static DateTime _mondayOf(DateTime d) {
    final day = DateTime(d.year, d.month, d.day);
    return day.subtract(Duration(days: day.weekday - 1));
  }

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
                icon: Icons.event_note,
                title: '课时管理',
                subtitle: _tabIndex == 0
                    ? '${state.upcomingSchedules.length} 节待上课'
                    : '${state.sessions.length} 条记录',
              ),
            ),
            SliverToBoxAdapter(child: _buildSegmentedControl(theme)),
            if (_tabIndex == 0) ..._buildScheduleSlivers(state, theme),
            if (_tabIndex == 1) ..._buildRecordSlivers(state, theme),
            const SliverPadding(padding: EdgeInsets.only(bottom: 100)),
          ],
        ),
      ),
      floatingActionButton: _buildFAB(context, theme, state),
    );
  }

  // ========== 分段切换 ==========
  Widget _buildSegmentedControl(QThemeData theme) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 4, 20, 12),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: theme.surfaceColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: _segBtn('排课', Icons.calendar_today, 0, theme),
          ),
          Expanded(
            child: _segBtn('记录', Icons.history_edu, 1, theme),
          ),
        ],
      ),
    );
  }

  Widget _segBtn(String label, IconData icon, int idx, QThemeData theme) {
    final active = _tabIndex == idx;
    return GestureDetector(
      onTap: () => setState(() => _tabIndex = idx),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: active ? theme.cardColor : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          boxShadow: active ? theme.shadows : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16,
                color: active ? theme.primaryColor : theme.textHint),
            const SizedBox(width: 6),
            Text(label,
                style: QTextStyles.bodyMedium.copyWith(
                  color: active ? theme.primaryColor : theme.textHint,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                )),
          ],
        ),
      ),
    );
  }

  // ========== 排课 Tab ==========
  List<Widget> _buildScheduleSlivers(TeacherState state, QThemeData theme) {
    return [
      SliverToBoxAdapter(child: _buildWeekStrip(state, theme)),
      SliverToBoxAdapter(child: _buildSectionTitle('周复排课模板', Icons.repeat, theme,
          trailing: '${state.recurringSchedules.length} 个')),
      if (state.recurringSchedules.isEmpty)
        SliverToBoxAdapter(child: _buildEmptyCard('暂无周复模板\n点击右下角设置每周固定排课', theme))
      else
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (ctx, i) => _buildRecurringCard(state.recurringSchedules[i], theme, state),
              childCount: state.recurringSchedules.length,
            ),
          ),
        ),
      SliverToBoxAdapter(child: _buildSectionTitle('近期排课', Icons.event, theme)),
      ..._buildScheduleList(state, theme),
    ];
  }

  Widget _buildWeekStrip(TeacherState state, QThemeData theme) {
    final labels = ['一', '二', '三', '四', '五', '六', '日'];
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);

    return Container(
      margin: const EdgeInsets.fromLTRB(20, 4, 20, 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(18),
        boxShadow: theme.shadows,
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left, size: 20),
                onPressed: () => setState(() {
                  _weekStart = _weekStart.subtract(const Duration(days: 7));
                  _selectedDay = null;
                }),
              ),
              Text(
                '${_weekStart.month}/${_weekStart.day} - ${_weekStart.add(const Duration(days: 6)).month}/${_weekStart.add(const Duration(days: 6)).day}',
                style: QTextStyles.titleMedium.copyWith(
                    color: theme.textPrimary, fontWeight: FontWeight.w700),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right, size: 20),
                onPressed: () => setState(() {
                  _weekStart = _weekStart.add(const Duration(days: 7));
                  _selectedDay = null;
                }),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: List.generate(7, (i) {
              final date = _weekStart.add(Duration(days: i));
              final dateOnly = DateTime(date.year, date.month, date.day);
              final isToday = dateOnly == todayDate;
              final isSelected = _selectedDay == dateOnly;
              final hasSchedule = state.schedules.any((s) =>
                  s.startTime.year == date.year &&
                  s.startTime.month == date.month &&
                  s.startTime.day == date.day &&
                  s.status == ScheduleStatus.planned);

              return Expanded(
                child: GestureDetector(
                  onTap: () => setState(() {
                    _selectedDay = _selectedDay == dateOnly ? null : dateOnly;
                  }),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? theme.primaryColor
                          : isToday
                              ? theme.primaryColor.withValues(alpha: 0.1)
                              : null,
                      borderRadius: BorderRadius.circular(10),
                      border: isToday && !isSelected
                          ? Border.all(color: theme.primaryColor, width: 1)
                          : null,
                    ),
                    child: Column(
                      children: [
                        Text(labels[i],
                            style: QTextStyles.labelSmall.copyWith(
                              color: isSelected
                                  ? Colors.white
                                  : theme.textHint,
                            )),
                        const SizedBox(height: 4),
                        Text('${date.day}',
                            style: QTextStyles.bodyMedium.copyWith(
                              color: isSelected
                                  ? Colors.white
                                  : isToday
                                      ? theme.primaryColor
                                      : theme.textPrimary,
                              fontWeight: FontWeight.w600,
                            )),
                        const SizedBox(height: 4),
                        Container(
                          width: 6, height: 6,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: hasSchedule
                                ? (isSelected ? Colors.white : theme.primaryColor)
                                : Colors.transparent,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildRecurringCard(
      RecurringSchedule r, QThemeData theme, TeacherState state) {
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
          onTap: () => _showRecurringDetail(context, r, theme, state),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 44, height: 44,
                  decoration: BoxDecoration(
                    color: (r.isActive
                            ? theme.primaryColor
                            : theme.textHint)
                        .withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.repeat,
                      size: 20,
                      color: r.isActive ? theme.primaryColor : theme.textHint),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${r.studentName} - ${r.subject}',
                          style: QTextStyles.bodyLarge.copyWith(
                              color: theme.textPrimary,
                              fontWeight: FontWeight.w600)),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: theme.primaryColor.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(r.weekdayLabel,
                                style: QTextStyles.labelSmall
                                    .copyWith(color: theme.primaryColor)),
                          ),
                          const SizedBox(width: 8),
                          Text('${r.timeLabel} - ${r.durationMinutes}min',
                              style: QTextStyles.bodySmall
                                  .copyWith(color: theme.textSecondary)),
                        ],
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: r.isActive,
                  onChanged: (_) => state.toggleRecurringActive(r.id),
                  activeThumbColor: theme.primaryColor,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildScheduleList(TeacherState state, QThemeData theme) {
    List<Schedule> list;
    if (_selectedDay != null) {
      list = state.schedules
          .where((s) =>
              s.startTime.year == _selectedDay!.year &&
              s.startTime.month == _selectedDay!.month &&
              s.startTime.day == _selectedDay!.day)
          .toList();
    } else {
      list = state.upcomingSchedules;
    }

    if (list.isEmpty) {
      return [
        SliverToBoxAdapter(
          child: _buildEmptyCard(
              _selectedDay != null ? '当天暂无排课' : '暂无近期排课\n点击右下角添加', theme),
        )
      ];
    }

    return [
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        sliver: SliverList(
          delegate: SliverChildBuilderDelegate(
            (ctx, i) => _buildScheduleCard(list[i], theme, state),
            childCount: list.length,
          ),
        ),
      ),
    ];
  }

  Widget _buildScheduleCard(
      Schedule s, QThemeData theme, TeacherState state) {
    final colorMap = {
      ScheduleStatus.planned: theme.primaryColor,
      ScheduleStatus.completed: theme.successColor,
      ScheduleStatus.cancelled: theme.textHint,
    };
    final color = colorMap[s.status]!;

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
          onTap: () => _showScheduleDetail(context, s, theme, state),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 4, height: 44,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text('${s.studentName} - ${s.subject}',
                              style: QTextStyles.bodyLarge.copyWith(
                                  color: theme.textPrimary,
                                  fontWeight: FontWeight.w600)),
                          if (s.isRecurring) ...[
                            const SizedBox(width: 6),
                            Icon(Icons.repeat, size: 12, color: theme.textHint),
                          ],
                          if (s.isAdjusted) ...[
                            const SizedBox(width: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 4, vertical: 1),
                              decoration: BoxDecoration(
                                color: theme.warningColor.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text('已调整',
                                  style: QTextStyles.labelSmall.copyWith(
                                      color: theme.warningColor, fontSize: 10)),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${_fmtDateTime(s.startTime)} - ${s.durationMinutes}min',
                        style: QTextStyles.bodySmall
                            .copyWith(color: theme.textSecondary),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(s.status.label,
                      style: QTextStyles.labelSmall
                          .copyWith(color: color, fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showScheduleDetail(
      BuildContext context, Schedule s, QThemeData theme, TeacherState state) {
    final noteCtrl = TextEditingController(text: s.note ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        padding: EdgeInsets.fromLTRB(24, 16, 24, MediaQuery.of(ctx).viewInsets.bottom + 24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(width: 40, height: 4,
                decoration: BoxDecoration(color: theme.textHint.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2)))),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: Text('${s.studentName} - ${s.subject}',
                        style: QTextStyles.headlineSmall.copyWith(
                            color: theme.textPrimary, fontWeight: FontWeight.w700)),
                  ),
                  if (s.isRecurring)
                    Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: theme.primaryColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8)),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Icon(Icons.repeat, size: 12, color: theme.primaryColor),
                        const SizedBox(width: 4),
                        Text('周复', style: QTextStyles.labelSmall.copyWith(color: theme.primaryColor)),
                      ])),
                ],
              ),
              const SizedBox(height: 8),
              Text('${_fmtDateTime(s.startTime)} - ${s.durationMinutes}min',
                  style: QTextStyles.bodyMedium.copyWith(color: theme.textSecondary)),
              if (s.isAdjusted)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text('已从原时间调整', style: QTextStyles.bodySmall.copyWith(color: theme.warningColor)),
                ),
              const SizedBox(height: 16),
              Text('备注', style: QTextStyles.labelMedium.copyWith(color: theme.textHint)),
              const SizedBox(height: 4),
              TextField(
                controller: noteCtrl,
                maxLines: 2,
                style: QTextStyles.bodyMedium.copyWith(color: theme.textPrimary),
                decoration: InputDecoration(
                  filled: true, fillColor: theme.surfaceColor,
                  border: InputBorder.none, contentPadding: const EdgeInsets.all(12),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  if (s.status == ScheduleStatus.planned) ...[
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          state.cancelSchedule(s.id);
                          Navigator.pop(ctx);
                        },
                        icon: const Icon(Icons.close, size: 18, color: QColors.error),
                        label: const Text('取消本次', style: TextStyle(color: QColors.error)),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: QColors.error),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.pop(ctx);
                          _showAdjustSheet(context, s, theme, state);
                        },
                        icon: Icon(Icons.edit_calendar, size: 18, color: theme.primaryColor),
                        label: Text('调整', style: TextStyle(color: theme.primaryColor)),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: theme.primaryColor),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: QGradientButton(
                        label: '完成授课',
                        onPressed: () {
                          state.completeSchedule(s.id);
                          Navigator.pop(ctx);
                        },
                      ),
                    ),
                  ] else ...[
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          state.deleteSchedule(s.id);
                          Navigator.pop(ctx);
                        },
                        icon: const Icon(Icons.delete_outline, size: 18, color: QColors.error),
                        label: const Text('删除', style: TextStyle(color: QColors.error)),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: QColors.error),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: QGradientButton(
                        label: '保存备注',
                        onPressed: () {
                          state.adjustSchedule(scheduleId: s.id, note: noteCtrl.text);
                          Navigator.pop(ctx);
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAdjustSheet(
      BuildContext context, Schedule s, QThemeData theme, TeacherState state) {
    DateTime selectedDate = s.startTime;
    TimeOfDay selectedTime = TimeOfDay.fromDateTime(s.startTime);
    final durationCtrl = TextEditingController(text: s.durationMinutes.toString());

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Container(
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          ),
          padding: EdgeInsets.fromLTRB(24, 16, 24, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(width: 40, height: 4,
                decoration: BoxDecoration(color: theme.textHint.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2)))),
              const SizedBox(height: 20),
              Text('调整排课时间',
                  style: QTextStyles.headlineSmall
                      .copyWith(color: theme.textPrimary, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text('仅影响本次课程，不影响周复模板',
                  style: QTextStyles.bodySmall.copyWith(color: theme.textHint)),
              const SizedBox(height: 16),
              _buildDateRow('日期', _fmtDateOnly(selectedDate), () async {
                final picked = await showDatePicker(
                  context: ctx,
                  initialDate: selectedDate,
                  firstDate: DateTime.now().subtract(const Duration(days: 30)),
                  lastDate: DateTime.now().add(const Duration(days: 365)),
                );
                if (picked != null) setSheet(() => selectedDate = picked);
              }, theme),
              const SizedBox(height: 10),
              _buildDateRow('时间', selectedTime.format(context), () async {
                final picked = await showTimePicker(
                  context: ctx,
                  initialTime: selectedTime,
                );
                if (picked != null) setSheet(() => selectedTime = picked);
              }, theme),
              const SizedBox(height: 10),
              TextField(
                controller: durationCtrl,
                keyboardType: TextInputType.number,
                style: QTextStyles.bodyMedium.copyWith(color: theme.textPrimary),
                decoration: InputDecoration(
                  labelText: '时长（分钟）',
                  labelStyle: QTextStyles.bodyMedium.copyWith(color: theme.textHint),
                  filled: true, fillColor: theme.surfaceColor,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: QGradientButton(
                  label: '确认调整',
                  onPressed: () {
                    final newStart = DateTime(
                      selectedDate.year, selectedDate.month, selectedDate.day,
                      selectedTime.hour, selectedTime.minute,
                    );
                    state.adjustSchedule(
                      scheduleId: s.id,
                      newStartTime: newStart,
                      newDuration: int.tryParse(durationCtrl.text) ?? s.durationMinutes,
                    );
                    Navigator.pop(ctx);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDateRow(String label, String value, VoidCallback onTap, QThemeData theme) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: theme.surfaceColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: QTextStyles.bodyMedium.copyWith(color: theme.textHint)),
            Row(children: [
              Text(value, style: QTextStyles.bodyMedium.copyWith(
                  color: theme.textPrimary, fontWeight: FontWeight.w600)),
              const SizedBox(width: 8),
              Icon(Icons.chevron_right, size: 18, color: theme.textHint),
            ]),
          ],
        ),
      ),
    );
  }

  void _showRecurringDetail(
      BuildContext context, RecurringSchedule r, QThemeData theme, TeacherState state) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Container(width: 40, height: 4,
              decoration: BoxDecoration(color: theme.textHint.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 20),
            Text('周复排课模板',
                style: QTextStyles.headlineSmall
                    .copyWith(color: theme.textPrimary, fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            _infoRow('学生', '${r.studentName} - ${r.subject}', theme),
            _infoRow('时间', '${r.weekdayLabel} ${r.timeLabel}', theme),
            _infoRow('时长', '${r.durationMinutes} 分钟', theme),
            _infoRow('生效', '${_fmtDateOnly(r.effectiveFrom)} 起', theme),
            if (r.effectiveUntil != null)
              _infoRow('截止', _fmtDateOnly(r.effectiveUntil!), theme),
            _infoRow('状态', r.isActive ? '生效中' : '已暂停', theme),
            if (r.note != null && r.note!.isNotEmpty)
              _infoRow('备注', r.note!, theme),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      state.deleteRecurringSchedule(r.id);
                      Navigator.pop(ctx);
                    },
                    icon: const Icon(Icons.delete_outline, size: 18, color: QColors.error),
                    label: const Text('删除模板', style: TextStyle(color: QColors.error)),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: QColors.error),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: QGradientButton(
                    label: r.isActive ? '暂停' : '恢复',
                    onPressed: () {
                      state.toggleRecurringActive(r.id);
                      Navigator.pop(ctx);
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value, QThemeData theme) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(
            width: 56,
            child: Text(label, style: QTextStyles.bodySmall.copyWith(color: theme.textHint)),
          ),
          Expanded(
            child: Text(value,
                style: QTextStyles.bodyMedium.copyWith(color: theme.textPrimary)),
          ),
        ],
      ),
    );
  }

  // ========== 添加排课 ==========
  void _showAddSchedule(BuildContext context, QThemeData theme, TeacherState state) {
    if (state.students.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('请先在「学生」页面添加学生')));
      return;
    }
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _AddScheduleSheet(theme: theme, state: state),
    );
  }

  // ========== 记录 Tab (保留原有逻辑) ==========
  List<Widget> _buildRecordSlivers(TeacherState state, QThemeData theme) {
    return [
      SliverToBoxAdapter(child: _buildMiniCalendar(state, theme)),
      SliverToBoxAdapter(child: _buildSectionTitle('全部课程', Icons.list, theme)),
      if (state.sessions.isEmpty)
        SliverToBoxAdapter(child: _buildEmptyCard('暂无课程记录\n点击右下角 + 开始记录', theme))
      else
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (ctx, i) {
                final s = state.sessions.reversed.toList()[i];
                return _buildSessionTile(s, theme, context, state);
              },
              childCount: state.sessions.length,
            ),
          ),
        ),
    ];
  }

  Widget _buildMiniCalendar(TeacherState state, QThemeData theme) {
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
          Text('${now.year}年${now.month}月',
              style: QTextStyles.titleMedium
                  .copyWith(color: theme.textPrimary, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          Row(
            children: weekHeaders
                .map((w) => Expanded(
                      child: Center(
                        child: Text(w,
                            style: QTextStyles.labelSmall
                                .copyWith(color: theme.textHint, fontWeight: FontWeight.w600)),
                      ),
                    ))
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
                        child: Text('$day',
                            style: QTextStyles.labelSmall.copyWith(
                              color: hasSession
                                  ? theme.primaryColor
                                  : isToday
                                      ? theme.primaryColor
                                      : theme.textSecondary,
                              fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
                            )),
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

  Widget _buildSessionTile(
      Session s, QThemeData theme, BuildContext context, TeacherState state) {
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
          onTap: () => _showSessionDetail(context, s, theme, state),
          child: Padding(
            padding: const EdgeInsets.all(14),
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
                      Text('${s.studentName} - ${s.subject}',
                          style: QTextStyles.bodyLarge
                              .copyWith(color: theme.textPrimary, fontWeight: FontWeight.w600)),
                      if (s.content != null)
                        Text(s.content!,
                            style: QTextStyles.bodySmall.copyWith(color: theme.textHint),
                            maxLines: 1, overflow: TextOverflow.ellipsis),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('+${s.amount.toInt()}',
                        style: QTextStyles.bodyMedium
                            .copyWith(color: theme.primaryColor, fontWeight: FontWeight.w600)),
                    Text(_fmtDate(s.date),
                        style: QTextStyles.bodySmall.copyWith(color: theme.textHint)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showSessionDetail(
      BuildContext context, Session s, QThemeData theme, TeacherState state) {
    final contentCtrl = TextEditingController(text: s.content);
    final homeworkCtrl = TextEditingController(text: s.homework);
    final nextPlanCtrl = TextEditingController(text: s.nextPlan);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Container(width: 40, height: 4,
              decoration: BoxDecoration(color: theme.textHint.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 20),
            Text('课程详情',
                style: QTextStyles.headlineSmall
                    .copyWith(color: theme.textPrimary, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text('${s.studentName} - ${s.subject} - ${_fmtDate(s.date)} - ${s.durationMinutes}min',
                style: QTextStyles.bodySmall.copyWith(color: theme.textHint)),
            const SizedBox(height: 16),
            _buildDetailField('课堂内容', contentCtrl, theme),
            const SizedBox(height: 10),
            _buildDetailField('布置作业', homeworkCtrl, theme),
            const SizedBox(height: 10),
            _buildDetailField('下节课计划', nextPlanCtrl, theme),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      state.deleteSession(s.id);
                      Navigator.pop(ctx);
                    },
                    icon: const Icon(Icons.delete_outline, size: 18, color: QColors.error),
                    label: const Text('删除', style: TextStyle(color: QColors.error)),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: QColors.error),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: QGradientButton(
                    label: '保存',
                    onPressed: () {
                      state.updateSession(s.copyWith(
                        content: contentCtrl.text,
                        homework: homeworkCtrl.text,
                        nextPlan: nextPlanCtrl.text,
                      ));
                      Navigator.pop(ctx);
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailField(
      String label, TextEditingController ctrl, QThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: QTextStyles.labelMedium.copyWith(color: theme.textHint)),
        const SizedBox(height: 4),
        TextField(
          controller: ctrl,
          maxLines: 2,
          style: QTextStyles.bodyMedium.copyWith(color: theme.textPrimary),
          decoration: InputDecoration(
            filled: true, fillColor: theme.surfaceColor,
            border: InputBorder.none, contentPadding: const EdgeInsets.all(12),
          ),
        ),
      ],
    );
  }

  void _showAddSession(BuildContext context, TeacherState state, QThemeData theme) {
    if (state.students.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('请先添加学生')));
      return;
    }
    String selectedStudentId = state.students.first.id;
    final durationCtrl = TextEditingController(text: '60');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) {
          final student = state.students.firstWhere((s) => s.id == selectedStudentId);
          return Container(
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
            ),
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(child: Container(width: 40, height: 4,
                  decoration: BoxDecoration(color: theme.textHint.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2)))),
                const SizedBox(height: 20),
                Text('记录课程',
                    style: QTextStyles.headlineSmall
                        .copyWith(color: theme.textPrimary, fontWeight: FontWeight.w700)),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: selectedStudentId,
                  decoration: const InputDecoration(labelText: '学生'),
                  items: state.students
                      .map((s) => DropdownMenuItem(
                          value: s.id, child: Text('${s.name} - ${s.subject}')))
                      .toList(),
                  onChanged: (v) => setSheet(() => selectedStudentId = v!),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: durationCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: '时长（分钟）', suffixText: '分钟'),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: QGradientButton(
                    label:
                        '完成 - ${((student.hourlyRate * (int.tryParse(durationCtrl.text) ?? 60) / 60)).toInt()}',
                    onPressed: () {
                      final mins = int.tryParse(durationCtrl.text) ?? 60;
                      state.addSession(Session(
                        id: const Uuid().v4(),
                        studentId: student.id,
                        studentName: student.name,
                        subject: student.subject,
                        date: DateTime.now(),
                        durationMinutes: mins,
                        amount: student.hourlyRate * mins / 60,
                      ));
                      Navigator.pop(ctx);
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // ========== FAB ==========
  Widget _buildFAB(BuildContext context, QThemeData theme, TeacherState state) {
    return Container(
      width: 56, height: 56,
      decoration: BoxDecoration(
        gradient: theme.gradient,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [BoxShadow(
          color: theme.primaryColor.withValues(alpha: 0.4),
          blurRadius: 14, offset: const Offset(0, 6))],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(28),
        child: InkWell(
          borderRadius: BorderRadius.circular(28),
          onTap: () {
            if (_tabIndex == 0) {
              _showAddSchedule(context, theme, state);
            } else {
              _showAddSession(context, state, theme);
            }
          },
          child: Icon(
            _tabIndex == 0 ? Icons.add : Icons.add,
            color: Colors.white, size: 28),
        ),
      ),
    );
  }

  // ========== 通用组件 ==========
  Widget _buildSectionTitle(String title, IconData icon, QThemeData theme,
      {String? trailing}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: theme.primaryColor),
          const SizedBox(width: 8),
          Text(title,
              style: QTextStyles.titleMedium
                  .copyWith(color: theme.textPrimary, fontWeight: FontWeight.w700)),
          const Spacer(),
          if (trailing != null)
            Text(trailing,
                style: QTextStyles.bodySmall.copyWith(color: theme.textHint)),
        ],
      ),
    );
  }

  Widget _buildEmptyCard(String text, QThemeData theme) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 4, 20, 16),
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: theme.shadows,
      ),
      child: Center(
        child: Text(text,
            textAlign: TextAlign.center,
            style: QTextStyles.bodyMedium.copyWith(color: theme.textHint)),
      ),
    );
  }

  String _fmtDate(DateTime d) =>
      '${d.month}/${d.day} ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

  String _fmtDateOnly(DateTime d) => '${d.year}/${d.month}/${d.day}';

  String _fmtDateTime(DateTime d) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final date = DateTime(d.year, d.month, d.day);
    final diff = date.difference(today).inDays;
    final time = '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
    if (diff == 0) return '今天 $time';
    if (diff == 1) return '明天 $time';
    if (diff > 0 && diff < 7) return '${RecurringSchedule.weekdayLabels[d.weekday]} $time';
    return '${d.month}/${d.day} $time';
  }
}

// ========== 添加排课弹窗 ==========
class _AddScheduleSheet extends StatefulWidget {
  final QThemeData theme;
  final TeacherState state;
  const _AddScheduleSheet({required this.theme, required this.state});

  @override
  State<_AddScheduleSheet> createState() => _AddScheduleSheetState();
}

class _AddScheduleSheetState extends State<_AddScheduleSheet> {
  int _mode = 0; // 0=周复, 1=单次
  String? _studentId;
  int _weekday = 1;
  TimeOfDay _time = const TimeOfDay(hour: 16, minute: 0);
  DateTime _date = DateTime.now().add(const Duration(days: 1));
  final _durationCtrl = TextEditingController(text: '60');
  final _noteCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _studentId = widget.state.students.isNotEmpty ? widget.state.students.first.id : null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.theme;
    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      ),
      padding: EdgeInsets.fromLTRB(24, 16, 24, MediaQuery.of(context).viewInsets.bottom + 24),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Container(width: 40, height: 4,
              decoration: BoxDecoration(color: theme.textHint.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 20),
            // 模式切换
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: theme.surfaceColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(child: _modeBtn('周复排课', 0, theme)),
                  Expanded(child: _modeBtn('单次排课', 1, theme)),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // 学生选择
            DropdownButtonFormField<String>(
              initialValue: _studentId,
              decoration: const InputDecoration(labelText: '学生'),
              items: widget.state.students
                  .map((s) => DropdownMenuItem(
                      value: s.id, child: Text('${s.name} - ${s.subject}')))
                  .toList(),
              onChanged: (v) => setState(() => _studentId = v),
            ),
            const SizedBox(height: 12),
            if (_mode == 0) ..._buildRecurringFields(theme) else ..._buildSingleFields(theme),
            const SizedBox(height: 10),
            TextField(
              controller: _noteCtrl,
              maxLines: 1,
              style: QTextStyles.bodyMedium.copyWith(color: theme.textPrimary),
              decoration: InputDecoration(
                labelText: '备注（可选）',
                labelStyle: QTextStyles.bodyMedium.copyWith(color: theme.textHint),
                filled: true, fillColor: theme.surfaceColor,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: QGradientButton(
                label: _mode == 0 ? '创建周复排课' : '添加单次排课',
                onPressed: _submit,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _modeBtn(String label, int idx, QThemeData theme) {
    final active = _mode == idx;
    return GestureDetector(
      onTap: () => setState(() => _mode = idx),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: active ? theme.cardColor : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          boxShadow: active ? theme.shadows : null,
        ),
        child: Center(
          child: Text(label,
              style: QTextStyles.bodyMedium.copyWith(
                color: active ? theme.primaryColor : theme.textHint,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              )),
        ),
      ),
    );
  }

  List<Widget> _buildRecurringFields(QThemeData theme) {
    final labels = RecurringSchedule.weekdayLabels.sublist(1); // 周一~周日
    return [
      Text('每周', style: QTextStyles.labelMedium.copyWith(color: theme.textHint)),
      const SizedBox(height: 6),
      Row(
        children: List.generate(7, (i) {
          final wd = i + 1;
          final active = _weekday == wd;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _weekday = wd),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 2),
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: active ? theme.primaryColor : theme.surfaceColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text(labels[i],
                      style: QTextStyles.bodySmall.copyWith(
                        color: active ? Colors.white : theme.textSecondary,
                        fontWeight: FontWeight.w600,
                      )),
                ),
              ),
            ),
          );
        }),
      ),
      const SizedBox(height: 12),
      _pickerRow('时间', _time.format(context), () async {
        final picked = await showTimePicker(context: context, initialTime: _time);
        if (picked != null) setState(() => _time = picked);
      }, theme),
    ];
  }

  List<Widget> _buildSingleFields(QThemeData theme) {
    return [
      _pickerRow('日期', _fmtDate(_date), () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: _date,
          firstDate: DateTime.now(),
          lastDate: DateTime.now().add(const Duration(days: 365)),
        );
        if (picked != null) setState(() => _date = picked);
      }, theme),
      const SizedBox(height: 10),
      _pickerRow('时间', _time.format(context), () async {
        final picked = await showTimePicker(context: context, initialTime: _time);
        if (picked != null) setState(() => _time = picked);
      }, theme),
    ];
  }

  Widget _pickerRow(String label, String value, VoidCallback onTap, QThemeData theme) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: theme.surfaceColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: QTextStyles.bodyMedium.copyWith(color: theme.textHint)),
            Row(children: [
              Text(value, style: QTextStyles.bodyMedium.copyWith(
                  color: theme.textPrimary, fontWeight: FontWeight.w600)),
              const SizedBox(width: 8),
              Icon(Icons.chevron_right, size: 18, color: theme.textHint),
            ]),
          ],
        ),
      ),
    );
  }

  String _fmtDate(DateTime d) => '${d.year}/${d.month}/${d.day}';

  void _submit() {
    if (_studentId == null) return;
    final student = widget.state.students.firstWhere((s) => s.id == _studentId);
    final duration = int.tryParse(_durationCtrl.text) ?? 60;

    if (_mode == 0) {
      // 周复排课
      final recurring = RecurringSchedule(
        id: const Uuid().v4(),
        studentId: student.id,
        studentName: student.name,
        subject: student.subject,
        weekday: _weekday,
        startHour: _time.hour,
        startMinute: _time.minute,
        durationMinutes: duration,
        effectiveFrom: DateTime.now(),
        note: _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim(),
      );
      widget.state.addRecurringSchedule(recurring);
    } else {
      // 单次排课
      final startTime = DateTime(
        _date.year, _date.month, _date.day, _time.hour, _time.minute);
      widget.state.addSchedule(Schedule(
        id: const Uuid().v4(),
        studentId: student.id,
        studentName: student.name,
        subject: student.subject,
        startTime: startTime,
        durationMinutes: duration,
        note: _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim(),
      ));
    }
    Navigator.pop(context);
  }
}
