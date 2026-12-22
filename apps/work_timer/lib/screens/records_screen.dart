import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:path_provider/path_provider.dart';
import 'package:design/design.dart';
import '../state/work_state.dart';

/// 打卡记录页面 - 暖金棕主题，对齐设计稿
class RecordsScreen extends StatefulWidget {
  const RecordsScreen({super.key});
  @override
  State<RecordsScreen> createState() => _RecordsScreenState();
}

/// 时间线条目
class _TimelineEntry {
  final DateTime time;
  final Color color;
  final String label;
  const _TimelineEntry(this.time, this.color, this.label);
}

class _RecordsScreenState extends State<RecordsScreen> {
  late DateTime _currentMonth;
  late DateTime _selectedDate;

  // 标准暖调阴影
  static const _cardShadow = [
    BoxShadow(color: Color(0x0A1F1A15), blurRadius: 2, offset: Offset(0, 1)),
  ];

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _currentMonth = DateTime(now.year, now.month);
    _selectedDate = DateTime(now.year, now.month, now.day);
  }

  // ==================== 工具方法 ====================

  void _setMonth(DateTime month) {
    setState(() {
      _currentMonth = DateTime(month.year, month.month);
      final now = DateTime.now();
      if (month.year == now.year && month.month == now.month) {
        _selectedDate = DateTime(now.year, now.month, now.day);
      } else {
        _selectedDate = DateTime(month.year, month.month, 1);
      }
    });
  }

  String _weekdayShort(DateTime date) {
    const labels = ['一', '二', '三', '四', '五', '六', '日'];
    return labels[date.weekday - 1];
  }

  String _weekdayLong(DateTime date) {
    const labels = ['周一', '周二', '周三', '周四', '周五', '周六', '周日'];
    return labels[date.weekday - 1];
  }

  String _formatHours(double h) {
    final totalMinutes = (h * 60).round();
    final hours = totalMinutes ~/ 60;
    final mins = totalMinutes % 60;
    if (hours > 0 && mins > 0) return '${hours}h ${mins}m';
    if (hours > 0) return '${hours}h';
    return '${mins}m';
  }

  String _formatMoney(double v) {
    final fixed = v.toStringAsFixed(0);
    return _withCommas(fixed);
  }

  String _withCommas(String s) {
    final isNeg = s.startsWith('-');
    final digits = isNeg ? s.substring(1) : s;
    final parts = <String>[];
    for (var i = digits.length; i > 0; i -= 3) {
      parts.insert(0, digits.substring(i - 3 < 0 ? 0 : i - 3, i));
    }
    final out = parts.join(',');
    return isNeg ? '-$out' : out;
  }

  String _timeStr(DateTime t) {
    return '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
  }

  // ==================== CSV 导出 ====================

  Future<void> _exportCsv() async {
    final state = context.read<WorkState>();
    final records = state.getMonthRecords(_currentMonth.year, _currentMonth.month);
    if (records.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('本月无记录，无需导出'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      return;
    }
    try {
      final dir = await getApplicationDocumentsDirectory();
      final fileName =
          'work_timer_${_currentMonth.year}_${_currentMonth.month.toString().padLeft(2, '0')}.csv';
      final file = File('${dir.path}/$fileName');

      final buffer = StringBuffer();
      // BOM，保证 Excel 正确识别 UTF-8
      buffer.write('\uFEFF');
      buffer.writeln('日期,上班时间,下班时间,工作时长(小时),收入(元),模式,工作类型');

      final sorted = List<PunchRecord>.from(records)
        ..sort((a, b) => a.punchIn.compareTo(b.punchIn));

      for (final r in sorted) {
        final date =
            '${r.punchIn.year}-${r.punchIn.month.toString().padLeft(2, '0')}-${r.punchIn.day.toString().padLeft(2, '0')}';
        final start = _timeStr(r.punchIn);
        final end = r.punchOut != null ? _timeStr(r.punchOut!) : '';
        buffer.writeln(
            '$date,$start,$end,${r.workHours.toStringAsFixed(2)},${r.earned.toStringAsFixed(2)},${r.mode.label},${r.workType}');
      }

      await file.writeAsString(buffer.toString());

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('已导出到: ${file.path}'),
            backgroundColor: QColors.warmBronze,
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('导出失败: $e'),
            backgroundColor: QColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  // ==================== 月份选择器 ====================

  void _showMonthPicker() {
    DateTime temp = _currentMonth;
    final now = DateTime.now();
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSt) => AlertDialog(
          backgroundColor: QColors.warmCard,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          titlePadding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: () =>
                    setSt(() => temp = DateTime(temp.year - 1, temp.month)),
                icon: const Icon(Icons.chevron_left_rounded,
                    color: QColors.warmMutedForeground),
              ),
              Text(
                '${temp.year}年',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: QColors.warmForeground,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              IconButton(
                onPressed: () =>
                    setSt(() => temp = DateTime(temp.year + 1, temp.month)),
                icon: const Icon(Icons.chevron_right_rounded,
                    color: QColors.warmMutedForeground),
              ),
            ],
          ),
          contentPadding: const EdgeInsets.all(16),
          content: SizedBox(
            width: 280,
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                childAspectRatio: 2.2,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: 12,
              itemBuilder: (ctx, i) {
                final month = i + 1;
                final isSelected = month == temp.month;
                final isCurrent =
                    temp.year == now.year && month == now.month;
                return GestureDetector(
                  onTap: () => setSt(() => temp = DateTime(temp.year, month)),
                  child: Container(
                    decoration: BoxDecoration(
                      color: isSelected
                          ? QColors.warmBronze
                          : (isCurrent
                              ? QColors.warmBronze.withValues(alpha: 0.08)
                              : QColors.warmMuted),
                      borderRadius: BorderRadius.circular(8),
                      border: isCurrent && !isSelected
                          ? Border.all(
                              color: QColors.warmBronze.withValues(alpha: 0.3))
                          : null,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '$month月',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: isSelected
                            ? QColors.pureWhite
                            : QColors.warmForeground,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text('取消',
                  style: TextStyle(color: QColors.warmMutedForeground)),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                _setMonth(temp);
              },
              child: Text('确定',
                  style: TextStyle(
                      color: QColors.warmBronze, fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ),
    );
  }

  // ==================== 筛选（按薪资模式） ====================

  void _showFilterSheet() {
    final state = context.read<WorkState>();
    showModalBottomSheet(
      context: context,
      backgroundColor: QColors.warmCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(ctx).size.height * 0.65,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 12),
                Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: QColors.warmDivider,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      '筛选薪资模式',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: QColors.warmForeground,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    padding: EdgeInsets.zero,
                    children: [
                      for (final mode in SalaryMode.values)
                        ListTile(
                          leading:
                              Icon(Icons.circle, size: 10, color: mode.color),
                          title: Text(
                            mode.label,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: QColors.warmForeground,
                            ),
                          ),
                          subtitle: Text(
                            mode.description,
                            style: TextStyle(
                              fontSize: 11.5,
                              color: QColors.warmSubtleForeground,
                            ),
                          ),
                          trailing: state.salaryMode == mode
                              ? const Icon(Icons.check_rounded,
                                  color: QColors.warmBronze, size: 18)
                              : null,
                          onTap: () {
                            state.setSalaryMode(mode);
                            Navigator.pop(ctx);
                          },
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );
  }

  // ==================== 构建 ====================

  @override
  Widget build(BuildContext context) {
    // 获取主题（设计稿要求使用 QColors.warm* 暖金棕 token）
    QThemeProvider.of(context);
    final state = context.watch<WorkState>();
    final monthRecords =
        state.getMonthRecords(_currentMonth.year, _currentMonth.month);

    // 月度统计
    final monthWorkDays = monthRecords
        .map((r) => DateTime(r.punchIn.year, r.punchIn.month, r.punchIn.day))
        .toSet()
        .length;
    final monthTotalHours =
        monthRecords.fold(0.0, (s, r) => s + r.workHours);
    final monthTotalEarnings =
        monthRecords.fold(0.0, (s, r) => s + r.earned);

    // 加班时长：单日超过 8h 的部分累加
    final dayHoursMap = <DateTime, double>{};
    for (final r in monthRecords) {
      final d = DateTime(r.punchIn.year, r.punchIn.month, r.punchIn.day);
      dayHoursMap[d] = (dayHoursMap[d] ?? 0) + r.workHours;
    }
    double overtimeHours = 0;
    dayHoursMap.forEach((_, h) {
      if (h > 8) overtimeHours += h - 8;
    });

    return Scaffold(
      backgroundColor: QColors.warmBackground,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                children: [
                  _buildStatsGrid(
                    monthWorkDays,
                    monthTotalHours,
                    monthTotalEarnings,
                    overtimeHours,
                  ),
                  const SizedBox(height: 16),
                  _buildCalendarStrip(monthRecords),
                  const SizedBox(height: 20),
                  _buildSelectedDateDetail(monthRecords),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==================== App Header ====================

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: const BoxDecoration(
        color: QColors.warmBackground,
        border: Border(
          bottom: BorderSide(color: QColors.warmDivider, width: 1),
        ),
      ),
      child: SizedBox(
        height: 36,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // 左：月份选择器
            Align(
              alignment: Alignment.centerLeft,
              child: GestureDetector(
                onTap: _showMonthPicker,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: QColors.warmCard,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: QColors.warmBorder),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${_currentMonth.year}年${_currentMonth.month}月',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: QColors.warmForeground,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(width: 2),
                      const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 16,
                        color: QColors.warmMutedForeground,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // 中：标题
            Text(
              '打卡记录',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: QColors.warmForeground,
                letterSpacing: -0.01 * 16,
              ),
            ),
            // 右：筛选 + 导出
            Align(
              alignment: Alignment.centerRight,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildHeaderIcon(
                    icon: Icons.tune_rounded,
                    onTap: _showFilterSheet,
                  ),
                  const SizedBox(width: 8),
                  _buildHeaderIcon(
                    icon: Icons.file_download_outlined,
                    onTap: _exportCsv,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderIcon({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: QColors.warmCard,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: QColors.warmBorder),
        ),
        child: Icon(
          icon,
          size: 17,
          color: QColors.warmMutedForeground,
        ),
      ),
    );
  }

  // ==================== 本月概览统计 2x2 ====================

  Widget _buildStatsGrid(
    int workDays,
    double totalHours,
    double totalEarnings,
    double overtimeHours,
  ) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                icon: Icons.schedule_rounded,
                label: '本月工时',
                value: _formatHours(totalHours),
                valueColor: QColors.warmBronze,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildStatCard(
                icon: Icons.account_balance_wallet_rounded,
                label: '本月薪资',
                value: '¥${_formatMoney(totalEarnings)}',
                valueColor: QColors.warmForeground,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                icon: Icons.calendar_today_rounded,
                label: '出勤天数',
                value: '$workDays天',
                valueColor: QColors.warmForeground,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildStatCard(
                icon: Icons.local_fire_department_rounded,
                label: '加班时长',
                value: _formatHours(overtimeHours),
                valueColor: QColors.warmBronze,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
    required Color valueColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: QColors.warmCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: QColors.warmBorder),
        boxShadow: _cardShadow,
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: QColors.warmBronze.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 16, color: QColors.warmBronze),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: QColors.warmSubtleForeground,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: valueColor,
                    letterSpacing: -0.01 * 17,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==================== 日历条带 ====================

  Widget _buildCalendarStrip(List<PunchRecord> monthRecords) {
    final daysInMonth =
        DateTime(_currentMonth.year, _currentMonth.month + 1, 0).day;
    final screenWidth = MediaQuery.of(context).size.width;
    final cellWidth = (screenWidth - 32) / 7;

    final recordDays = monthRecords.map((r) => r.punchIn.day).toSet();
    final now = DateTime.now();

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: QColors.warmCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: QColors.warmBorder),
        boxShadow: _cardShadow,
      ),
      child: SizedBox(
        height: 76,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: daysInMonth,
          itemBuilder: (ctx, index) {
            final day = index + 1;
            final date =
                DateTime(_currentMonth.year, _currentMonth.month, day);
            final isSelected = date.year == _selectedDate.year &&
                date.month == _selectedDate.month &&
                date.day == _selectedDate.day;
            final isToday = date.year == now.year &&
                date.month == now.month &&
                date.day == now.day;
            final hasRecord = recordDays.contains(day);

            return GestureDetector(
              onTap: () => setState(() => _selectedDate = date),
              child: SizedBox(
                width: cellWidth,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _weekdayShort(date),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: isToday
                            ? QColors.warmBronze
                            : QColors.warmSubtleForeground,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isSelected ? QColors.warmBronze : null,
                        border: !isSelected && isToday
                            ? Border.all(
                                color: QColors.warmBronze
                                    .withValues(alpha: 0.4),
                                width: 1.5,
                              )
                            : null,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '$day',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: isSelected
                              ? QColors.pureWhite
                              : (isToday
                                  ? QColors.warmBronze
                                  : QColors.warmForeground),
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: hasRecord
                            ? QColors.warmBronze
                            : Colors.transparent,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // ==================== 选中日期打卡详情 ====================

  Widget _buildSelectedDateDetail(List<PunchRecord> monthRecords) {
    final dayRecords = monthRecords
        .where((r) =>
            r.punchIn.year == _selectedDate.year &&
            r.punchIn.month == _selectedDate.month &&
            r.punchIn.day == _selectedDate.day)
        .toList();

    final dayHours = dayRecords.fold(0.0, (s, r) => s + r.workHours);
    final dayEarnings = dayRecords.fold(0.0, (s, r) => s + r.earned);
    final dayPaused = dayRecords
        .fold(Duration.zero, (s, r) => s + r.pausedDuration);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 日期标题
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Text(
                  '${_selectedDate.month}月${_selectedDate.day}日',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: QColors.warmForeground,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  _weekdayLong(_selectedDate),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: QColors.warmMutedForeground,
                  ),
                ),
              ],
            ),
            Text(
              '打卡时间线',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: QColors.warmSubtleForeground,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // 详情卡片
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: QColors.warmCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: QColors.warmBorder),
            boxShadow: _cardShadow,
          ),
          child: monthRecords.isEmpty
              ? _buildEmptyState('本月暂无记录')
              : dayRecords.isEmpty
                  ? _buildEmptyState('当日无打卡记录')
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ..._buildTimeline(dayRecords),
                        const SizedBox(height: 4),
                        Container(
                          height: 1,
                          color: QColors.warmDivider,
                        ),
                        const SizedBox(height: 16),
                        _buildDailySummary(dayHours, dayEarnings, dayPaused),
                      ],
                    ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Center(
        child: Column(
          children: [
            Icon(
              Icons.event_busy_rounded,
              size: 32,
              color: QColors.warmSubtleForeground.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 8),
            Text(
              text,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: QColors.warmSubtleForeground,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==================== 时间线 ====================

  List<Widget> _buildTimeline(List<PunchRecord> records) {
    final entries = <_TimelineEntry>[];
    for (final r in records) {
      entries.add(_TimelineEntry(r.punchIn, QColors.success, '上班打卡'));
      if (r.punchOut != null) {
        entries.add(_TimelineEntry(r.punchOut!, QColors.error, '下班打卡'));
      }
    }
    entries.sort((a, b) => a.time.compareTo(b.time));

    if (entries.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Center(
            child: Text(
              '当日无打卡记录',
              style: TextStyle(
                fontSize: 13,
                color: QColors.warmSubtleForeground,
              ),
            ),
          ),
        ),
      ];
    }

    return [
      for (int i = 0; i < entries.length; i++)
        _buildTimelineEntry(entries[i], i == entries.length - 1),
    ];
  }

  Widget _buildTimelineEntry(_TimelineEntry entry, bool isLast) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 左侧：圆点 + 连接竖线
          SizedBox(
            width: 24,
            child: Column(
              children: [
                Container(
                  width: 24,
                  height: 18,
                  alignment: Alignment.center,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: entry.color,
                      border: Border.all(
                          color: QColors.warmCard, width: 2),
                    ),
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Center(
                      child: Container(
                        width: 2,
                        color: QColors.warmDivider,
                      ),
                    ),
                  )
                else
                  const SizedBox(height: 4),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // 右侧：时间 + 描述
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 16, top: 2),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    _timeStr(entry.time),
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: QColors.warmForeground,
                      fontFeatures: const [FontFeature.tabularFigures()],
                      letterSpacing: -0.01 * 15,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: entry.color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      entry.label,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: entry.color,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==================== 当日工时汇总 ====================

  Widget _buildDailySummary(double hours, double earnings, Duration paused) {
    return Row(
      children: [
        Expanded(
          child: _buildSummaryItem(
            label: '当日工时',
            value: _formatHours(hours),
            valueColor: QColors.warmBronze,
          ),
        ),
        Container(
          width: 1,
          height: 36,
          color: QColors.warmDivider,
        ),
        Expanded(
          child: _buildSummaryItem(
            label: '当日收入',
            value: '¥${_formatMoney(earnings)}',
            valueColor: QColors.warmForeground,
          ),
        ),
        if (paused.inMinutes > 0) ...[
          Container(
            width: 1,
            height: 36,
            color: QColors.warmDivider,
          ),
          Expanded(
            child: _buildSummaryItem(
              label: '午休时长',
              value: _formatHours(paused.inMinutes / 60.0),
              valueColor: QColors.warmMutedForeground,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildSummaryItem({
    required String label,
    required String value,
    required Color valueColor,
  }) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w500,
            color: QColors.warmSubtleForeground,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: valueColor,
            letterSpacing: -0.01 * 16,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
