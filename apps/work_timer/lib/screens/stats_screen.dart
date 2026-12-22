import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import '../state/work_state.dart';

/// 工时统计页面 - 第4个页面
///
/// 汇总本周/本月/本年的工时、薪资、出勤数据，
/// 包含每日趋势柱状图、薪资模式分布、每日明细表格。
class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

/// 统计时间区间
enum _TimeRange { week, month, year }

/// 汇总统计结果
class _Stats {
  final double totalHours;
  final double totalEarnings;
  final double avgDailyHours;
  final double attendanceRate;
  final int attendedDays;
  final int expectedDays;
  final double dailyAvgEarning;
  final Map<SalaryMode, double> modeHours;

  const _Stats({
    required this.totalHours,
    required this.totalEarnings,
    required this.avgDailyHours,
    required this.attendanceRate,
    required this.attendedDays,
    required this.expectedDays,
    required this.dailyAvgEarning,
    required this.modeHours,
  });

  static _Stats empty() => const _Stats(
        totalHours: 0,
        totalEarnings: 0,
        avgDailyHours: 0,
        attendanceRate: 0,
        attendedDays: 0,
        expectedDays: 0,
        dailyAvgEarning: 0,
        modeHours: {},
      );
}

/// 单日柱状图数据
class _DayBar {
  final String label;
  final double hours;
  final bool isToday;

  const _DayBar({
    required this.label,
    required this.hours,
    required this.isToday,
  });
}

class _StatsScreenState extends State<StatsScreen> {
  _TimeRange _range = _TimeRange.month;

  // 模式展示顺序（排除总计，总计为聚合值不参与分布）
  static const _modeOrder = [
    SalaryMode.hourly,
    SalaryMode.daily,
    SalaryMode.monthly,
    SalaryMode.hourlyWorker,
    SalaryMode.equalPay,
  ];

  // 统一卡片阴影
  static const _cardShadow = [
    BoxShadow(color: Color(0x0A1F1A15), blurRadius: 2, offset: Offset(0, 1)),
  ];

  @override
  Widget build(BuildContext context) {
    final state = context.watch<WorkState>();

    final records = _filterRecords(state.records);
    final stats = records.isEmpty ? _Stats.empty() : _computeStats(records);
    final trend = _buildTrendData(state.records);
    final hasData = records.isNotEmpty;

    return Scaffold(
      backgroundColor: QColors.warmBackground,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildHeader(records, stats),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  setState(() {});
                },
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
                  children: [
                    _buildRangeToggle(),
                    const SizedBox(height: 16),
                    if (!hasData)
                      _buildEmpty()
                    else ...[
                      _buildSummaryGrid(stats),
                      const SizedBox(height: 16),
                      _buildTrendCard(trend),
                      const SizedBox(height: 16),
                      _buildModeDistributionCard(stats),
                      const SizedBox(height: 16),
                      _buildDetailsCard(records),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==================== 数据计算 ====================

  /// 按当前区间过滤已完成记录（跨所有薪资模式聚合）
  List<PunchRecord> _filterRecords(List<PunchRecord> all) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final start = _rangeStart(today);
    return all.where((r) {
      if (r.punchOut == null) return false;
      final d = DateTime(r.punchIn.year, r.punchIn.month, r.punchIn.day);
      return !d.isBefore(start) && !d.isAfter(today);
    }).toList();
  }

  DateTime _rangeStart(DateTime today) {
    switch (_range) {
      case _TimeRange.week:
        // 周一为一周起点
        final monday = today.subtract(Duration(days: today.weekday - 1));
        return DateTime(monday.year, monday.month, monday.day);
      case _TimeRange.month:
        return DateTime(today.year, today.month, 1);
      case _TimeRange.year:
        return DateTime(today.year, 1, 1);
    }
  }

  _Stats _computeStats(List<PunchRecord> records) {
    double totalHours = 0;
    double totalEarnings = 0;
    final modeHours = <SalaryMode, double>{};
    final attendedDates = <DateTime>{};

    for (final r in records) {
      totalHours += r.workHours;
      totalEarnings += r.earned;
      modeHours[r.mode] = (modeHours[r.mode] ?? 0) + r.workHours;
      attendedDates
          .add(DateTime(r.punchIn.year, r.punchIn.month, r.punchIn.day));
    }

    final attendedDays = attendedDates.length;
    final expectedDays = _expectedWorkdays();
    final avgDailyHours = attendedDays > 0 ? totalHours / attendedDays : 0.0;
    final attendanceRate =
        expectedDays > 0 ? (attendedDays / expectedDays).clamp(0.0, 1.0) : 0.0;
    final dailyAvgEarning =
        attendedDays > 0 ? totalEarnings / attendedDays : 0.0;

    return _Stats(
      totalHours: totalHours,
      totalEarnings: totalEarnings,
      avgDailyHours: avgDailyHours,
      attendanceRate: attendanceRate,
      attendedDays: attendedDays,
      expectedDays: expectedDays,
      dailyAvgEarning: dailyAvgEarning,
      modeHours: modeHours,
    );
  }

  /// 区间内应出勤工作日（周一~周五，含今天）
  int _expectedWorkdays() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final start = _rangeStart(today);
    int count = 0;
    var d = start;
    while (!d.isAfter(today)) {
      if (d.weekday >= 1 && d.weekday <= 5) count++;
      d = d.add(const Duration(days: 1));
    }
    return count;
  }

  /// 近7天每日工时（独立于区间，固定展示最近7天）
  List<_DayBar> _buildTrendData(List<PunchRecord> all) {
    const weekLabels = ['周一', '周二', '周三', '周四', '周五', '周六', '周日'];
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final result = <_DayBar>[];
    for (int i = 6; i >= 0; i--) {
      final date = today.subtract(Duration(days: i));
      final hours = all
          .where((r) =>
              r.punchOut != null &&
              r.punchIn.year == date.year &&
              r.punchIn.month == date.month &&
              r.punchIn.day == date.day)
          .fold(0.0, (sum, r) => sum + r.workHours);
      result.add(_DayBar(
        label: weekLabels[date.weekday - 1],
        hours: hours,
        isToday: i == 0,
      ));
    }
    return result;
  }

  // ==================== Header ====================

  Widget _buildHeader(List<PunchRecord> records, _Stats stats) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
      decoration: const BoxDecoration(
        color: QColors.warmBackground,
        border:
            Border(bottom: BorderSide(color: QColors.warmDivider, width: 1)),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.of(context).maybePop(),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: QColors.warmCard,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: QColors.warmBorder),
              ),
              child: const Icon(
                Icons.arrow_back_rounded,
                size: 20,
                color: QColors.warmForeground,
              ),
            ),
          ),
          const Expanded(
            child: Text(
              '工时统计',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: QColors.warmForeground,
                letterSpacing: -0.16,
              ),
            ),
          ),
          GestureDetector(
            onTap: () => _showExport(records, stats),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: QColors.warmCard,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: QColors.warmBorder),
              ),
              child: const Icon(
                Icons.ios_share_rounded,
                size: 18,
                color: QColors.warmMutedForeground,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==================== 时间范围切换 ====================

  Widget _buildRangeToggle() {
    const labels = ['本周', '本月', '本年'];
    const ranges = [_TimeRange.week, _TimeRange.month, _TimeRange.year];
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: QColors.warmMuted,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: List.generate(3, (i) {
          final selected = _range == ranges[i];
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _range = ranges[i]),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: selected ? QColors.pureWhite : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: selected ? _cardShadow : null,
                ),
                alignment: Alignment.center,
                child: Text(
                  labels[i],
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected
                        ? QColors.warmForeground
                        : QColors.warmMutedForeground,
                    letterSpacing: -0.13,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  // ==================== 汇总概览 2x2 ====================

  Widget _buildSummaryGrid(_Stats stats) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildSummaryCard(
                label: '总工时',
                value: _formatHours(stats.totalHours),
                subLabel: '${_rangeLabel()}累计',
                valueColor: QColors.warmBronze,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildSummaryCard(
                label: '总薪资',
                value: '¥${_formatMoney(stats.totalEarnings)}',
                subLabel: '日均 ¥${_formatMoney(stats.dailyAvgEarning)}',
                valueColor: QColors.success,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildSummaryCard(
                label: '平均日工时',
                value: _formatHours(stats.avgDailyHours),
                subLabel: '标准 8h/天',
                valueColor: QColors.info,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildSummaryCard(
                label: '出勤率',
                value: '${(stats.attendanceRate * 100).round()}%',
                subLabel: '出勤 ${stats.attendedDays}/${stats.expectedDays}天',
                valueColor: QColors.sproutGreen,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSummaryCard({
    required String label,
    required String value,
    required String subLabel,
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: QColors.warmMutedForeground,
              letterSpacing: -0.12,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: valueColor,
              fontFeatures: const [FontFeature.tabularFigures()],
              letterSpacing: -0.22,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subLabel,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: QColors.warmSubtleForeground,
              letterSpacing: -0.11,
            ),
          ),
        ],
      ),
    );
  }

  // ==================== 每日工时趋势 ====================

  Widget _buildTrendCard(List<_DayBar> trend) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: QColors.warmCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: QColors.warmBorder),
        boxShadow: _cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCardTitle('每日工时趋势', '近7天 · 标准 8h'),
          const SizedBox(height: 20),
          _buildBarChart(trend),
        ],
      ),
    );
  }

  Widget _buildBarChart(List<_DayBar> trend) {
    const chartHeight = 120.0;
    const maxScale = 10.0; // 10h 满高，8h 占 80%
    return Column(
      children: [
        SizedBox(
          height: chartHeight + 22,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: trend.map((d) {
              final fraction = (d.hours / maxScale).clamp(0.0, 1.0);
              final barHeight = (fraction * chartHeight)
                  .clamp(d.hours > 0 ? 4.0 : 0.0, chartHeight);
              return Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      d.hours > 0 ? _formatChartLabel(d.hours) : '',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: d.hours > 0
                            ? QColors.warmForeground
                            : QColors.warmSubtleForeground,
                        fontFeatures: const [FontFeature.tabularFigures()],
                        letterSpacing: -0.1,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      width: 16,
                      height: barHeight,
                      decoration: BoxDecoration(
                        color: _barColor(d.hours),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: trend
              .map((d) => Expanded(
                    child: Center(
                      child: Text(
                        d.label,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight:
                              d.isToday ? FontWeight.w700 : FontWeight.w500,
                          color: d.isToday
                              ? QColors.warmBronze
                              : QColors.warmMutedForeground,
                          letterSpacing: -0.11,
                        ),
                      ),
                    ),
                  ))
              .toList(),
        ),
      ],
    );
  }

  /// 柱状颜色：超时橙、标准品牌色、不足浅色、无数据浅灰
  Color _barColor(double hours) {
    if (hours <= 0) return QColors.warmMuted;
    if (hours > 8) return QColors.warning;
    if ((hours - 8).abs() < 0.01) return QColors.warmBronze;
    return QColors.warmBronzeLight.withValues(alpha: 0.45);
  }

  // ==================== 薪资模式分布 ====================

  Widget _buildModeDistributionCard(_Stats stats) {
    final total = stats.modeHours.values.fold(0.0, (a, b) => a + b);
    final modes =
        _modeOrder.where((m) => (stats.modeHours[m] ?? 0) > 0).toList();
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: QColors.warmCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: QColors.warmBorder),
        boxShadow: _cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCardTitle('薪资模式分布', '${_rangeLabel()}各模式工时占比'),
          const SizedBox(height: 16),
          if (modes.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Center(
                child: Text(
                  '暂无模式数据',
                  style: const TextStyle(
                    fontSize: 12,
                    color: QColors.warmSubtleForeground,
                  ),
                ),
              ),
            )
          else
            ...modes.map((m) {
              final hours = stats.modeHours[m] ?? 0;
              final percent = total > 0 ? hours / total : 0.0;
              return _buildModeRow(m, percent, hours);
            }),
        ],
      ),
    );
  }

  Widget _buildModeRow(SalaryMode mode, double percent, double hours) {
    final color = mode.color;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 8),
              Text(
                mode.label,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: QColors.warmForeground,
                  letterSpacing: -0.13,
                ),
              ),
              const Spacer(),
              Text(
                _formatHours(hours),
                style: TextStyle(
                  fontSize: 11,
                  color: QColors.warmSubtleForeground,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  letterSpacing: -0.11,
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 40,
                child: Text(
                  '${(percent * 100).round()}%',
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: color,
                    fontFeatures: const [FontFeature.tabularFigures()],
                    letterSpacing: -0.13,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          // 进度条（Container 实现，避免引入图表库）
          Container(
            height: 6,
            decoration: BoxDecoration(
              color: QColors.warmMuted,
              borderRadius: BorderRadius.circular(3),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: percent.clamp(0.0, 1.0),
              child: Container(
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==================== 每日明细表格 ====================

  Widget _buildDetailsCard(List<PunchRecord> records) {
    final sorted = List<PunchRecord>.from(records)
      ..sort((a, b) => b.punchIn.compareTo(a.punchIn));
    const maxRows = 50;
    final shown = sorted.take(maxRows).toList();
    final more = sorted.length - shown.length;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: QColors.warmCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: QColors.warmBorder),
        boxShadow: _cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCardTitle('每日明细', '共 ${sorted.length} 条'),
          const SizedBox(height: 8),
          _buildDetailsHeader(),
          const Divider(height: 1, color: QColors.warmDivider),
          ...shown.map(_buildDetailsRow),
          if (more > 0) ...[
            const SizedBox(height: 4),
            Center(
              child: Text(
                '仅显示最近 $maxRows 条，还有 $more 条',
                style: const TextStyle(
                  fontSize: 11,
                  color: QColors.warmSubtleForeground,
                  letterSpacing: -0.11,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDetailsHeader() {
    const style = TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w600,
      color: QColors.warmMutedForeground,
      letterSpacing: -0.11,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: const [
          Expanded(flex: 3, child: Text('日期', style: style)),
          Expanded(
            flex: 2,
            child: Text('工时', style: style, textAlign: TextAlign.right),
          ),
          Expanded(
            flex: 3,
            child: Text('收入', style: style, textAlign: TextAlign.right),
          ),
          Expanded(
            flex: 3,
            child: Text('模式', style: style, textAlign: TextAlign.right),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailsRow(PunchRecord r) {
    final color = r.mode.color;
    final dateStr = '${r.punchIn.month}/${r.punchIn.day}';
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: const BoxDecoration(
        border: Border(
            bottom: BorderSide(color: QColors.warmDivider, width: 1)),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              dateStr,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: QColors.warmForeground,
                fontFeatures: const [FontFeature.tabularFigures()],
                letterSpacing: -0.13,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              _formatHours(r.workHours),
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: QColors.warmMutedForeground,
                fontFeatures: const [FontFeature.tabularFigures()],
                letterSpacing: -0.13,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              '¥${_formatMoney(r.earned)}',
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: QColors.warmForeground,
                fontFeatures: const [FontFeature.tabularFigures()],
                letterSpacing: -0.13,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration:
                      BoxDecoration(color: color, shape: BoxShape.circle),
                ),
                const SizedBox(width: 4),
                Text(
                  r.mode.label,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: QColors.warmMutedForeground,
                    letterSpacing: -0.12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==================== 通用组件 ====================

  Widget _buildCardTitle(String title, String? subtitle) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: QColors.warmForeground,
            letterSpacing: -0.15,
          ),
        ),
        if (subtitle != null && subtitle.isNotEmpty) ...[
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              subtitle,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: QColors.warmSubtleForeground,
                letterSpacing: -0.11,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildEmpty() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 80),
      child: Column(
        children: [
          const Icon(
            Icons.bar_chart_rounded,
            size: 48,
            color: QColors.warmSubtleForeground,
          ),
          const SizedBox(height: 12),
          const Text(
            '暂无统计数据',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: QColors.warmMutedForeground,
              letterSpacing: -0.14,
            ),
          ),
        ],
      ),
    );
  }

  // ==================== 导出 ====================

  void _showExport(List<PunchRecord> records, _Stats stats) {
    if (records.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('暂无数据可导出'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final buffer = StringBuffer();
    buffer.writeln('工时统计 · ${_rangeLabel()}');
    buffer.writeln('总工时,${_formatHours(stats.totalHours)}');
    buffer.writeln('总薪资,¥${_formatMoney(stats.totalEarnings)}');
    buffer.writeln('平均日工时,${_formatHours(stats.avgDailyHours)}');
    buffer.writeln(
        '出勤率,${(stats.attendanceRate * 100).round()}% (${stats.attendedDays}/${stats.expectedDays}天)');
    buffer.writeln('');
    buffer.writeln('日期,工时(小时),收入(元),模式');
    final sorted = List<PunchRecord>.from(records)
      ..sort((a, b) => b.punchIn.compareTo(a.punchIn));
    for (final r in sorted) {
      final date =
          '${r.punchIn.year}-${r.punchIn.month.toString().padLeft(2, '0')}-${r.punchIn.day.toString().padLeft(2, '0')}';
      buffer.writeln(
          '$date,${r.workHours.toStringAsFixed(2)},${r.earned.toStringAsFixed(2)},${r.mode.label}');
    }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(
          '导出统计',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: QColors.warmForeground,
          ),
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: SelectableText(
              buffer.toString(),
              style: const TextStyle(
                fontSize: 12,
                height: 1.6,
                color: QColors.warmForeground,
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('关闭'),
          ),
        ],
      ),
    );
  }

  // ==================== 格式化工具 ====================

  String _rangeLabel() {
    switch (_range) {
      case _TimeRange.week:
        return '本周';
      case _TimeRange.month:
        return '本月';
      case _TimeRange.year:
        return '本年';
    }
  }

  /// "Xh Ym" 格式，如 168h 30m / 7h 39m
  String _formatHours(double h) {
    final hours = h.floor();
    final mins = ((h - hours) * 60).round();
    if (hours > 0) return '${hours}h ${mins}m';
    return '${mins}m';
  }

  /// 柱状图紧凑标签：整数 "8h"，小数 "7.5h"
  String _formatChartLabel(double h) {
    if (h == h.truncateToDouble()) return '${h.toInt()}h';
    return '${h.toStringAsFixed(1)}h';
  }

  /// 金额千分位，如 4,200
  String _formatMoney(double v) {
    final n = v.round();
    if (n == 0) return '0';
    final str = n.abs().toString();
    final buffer = StringBuffer();
    if (n < 0) buffer.write('-');
    for (int i = 0; i < str.length; i++) {
      if (i > 0 && (str.length - i) % 3 == 0) buffer.write(',');
      buffer.write(str[i]);
    }
    return buffer.toString();
  }
}
