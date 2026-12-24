import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import '../state/health_state.dart';
import '../models/health_models.dart';
import 'health_brain_page.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  // 设计稿配色常量
  static const Color _primaryDark = Color(0xFF1B5E20);
  static const Color _forestColor = Color(0xFF1A4B3D);
  static const Color _sproutColor = Color(0xFF4CAF50);
  static const Color _flameColor = Color(0xFFE64A19);
  static const Color _borderColor = QColors.warmBorder;
  static const Color _dividerColor = QColors.warmDivider;

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final state = context.watch<HealthState>();
    final topInset = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: theme.backgroundColor,
      body: SafeArea(
        top: false,
        child: CustomScrollView(
          slivers: [
            // 1. 渐变头部
            SliverToBoxAdapter(child: _buildHeader(theme, topInset)),

            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // 2. 饮水统计
                  _buildSectionTitle('饮水统计', Icons.water_drop, theme),
                  _buildWaterStats(state, theme),

                  // 3. 运动记录
                  _buildSectionTitle('运动记录', Icons.fitness_center, theme),
                  _buildExerciseRecords(state, theme),

                  // 4. 经期日历
                  if (state.periodReminder.enabled) ...[
                    _buildSectionTitle('经期日历', Icons.calendar_month, theme),
                    _buildPeriodCalendar(state, theme),
                  ],

                  // 5. 智能分析（检测到 brain 才显示）
                  _buildSectionTitle('智能分析', Icons.psychology, theme),
                  if (state.brainAvailable) _buildAIEntry(context, theme),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 渐变头部
  Widget _buildHeader(QThemeData theme, double topInset) {
    return Container(
      padding: EdgeInsets.fromLTRB(16, topInset + 16, 16, 20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2E7D32), _primaryDark],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(16),
          bottomRight: Radius.circular(16),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.person, color: Colors.white, size: 26),
          ),
          const SizedBox(width: 12),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '我的',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: 2),
              Text(
                '健康数据与设置',
                style: TextStyle(
                  color: Color(0xD1FFFFFF),
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// 章节标题
  Widget _buildSectionTitle(String title, IconData icon, QThemeData theme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 16, 8, 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: theme.primaryColor),
          const SizedBox(width: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: theme.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  /// 饮水统计卡
  Widget _buildWaterStats(HealthState state, QThemeData theme) {
    final records = state.waterRecords;

    if (records.isEmpty) {
      return _emptyCard(theme, '今日暂无饮水记录');
    }

    // 按时间段分组统计
    final hourlyData = <int, int>{};
    for (final record in records) {
      final hour = record.time.hour;
      hourlyData[hour] = (hourlyData[hour] ?? 0) + record.ml;
    }
    final values = List.generate(24, (h) => hourlyData[h] ?? 0);
    final maxValue = values.reduce((a, b) => a > b ? a : b);
    final pct = (state.waterProgress * 100).toInt();

    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration(theme),
      child: Column(
        children: [
          // 顶部行
          Row(
            children: [
              Text(
                '今日',
                style: TextStyle(fontSize: 13, color: theme.textHint),
              ),
              const SizedBox(width: 8),
              Text(
                '${state.todayWater}ml',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: theme.primaryColor,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: theme.primaryColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '$pct%',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: theme.primaryColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // 柱状图
          SizedBox(
            height: 140,
            child: CustomPaint(
              size: const Size(double.infinity, 140),
              painter: _BarChartPainter(
                values: values,
                maxValue: maxValue.toDouble(),
                barColor: theme.primaryColor,
              ),
            ),
          ),
          const SizedBox(height: 8),

          // 时间标签
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: ['6时', '12时', '18时', '24时']
                .map((t) => Text(
                      t,
                      style: TextStyle(fontSize: 11, color: theme.textHint),
                    ))
                .toList(),
          ),
          const SizedBox(height: 12),

          // 统计三列
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _statColumn('次数', '${records.length}次', theme),
              _statColumn('平均', '${(state.todayWater / records.length).round()}ml', theme),
              _statColumn('目标', '${state.waterGoal}ml', theme),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statColumn(String label, String value, QThemeData theme) {
    return Column(
      children: [
        Text(label, style: TextStyle(fontSize: 11.5, color: theme.textHint)),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: theme.textPrimary),
        ),
      ],
    );
  }

  /// 运动记录卡
  Widget _buildExerciseRecords(HealthState state, QThemeData theme) {
    final records = state.exercisePlan.records;
    final recent = records.reversed.take(5).toList();

    if (recent.isEmpty) {
      return _emptyCard(theme, '暂无运动记录');
    }

    // 运动类型配色
    Color exColor(ExerciseType type) {
      switch (type) {
        case ExerciseType.running:
          return theme.warningColor;
        case ExerciseType.yoga:
          return _sproutColor;
        case ExerciseType.swimming:
          return theme.infoColor;
        case ExerciseType.walking:
          return _forestColor;
        case ExerciseType.cycling:
          return _flameColor;
        case ExerciseType.strength:
          return theme.primaryColor;
        case ExerciseType.stretching:
          return QColors.sproutGreen;
        case ExerciseType.other:
          return theme.textHint;
      }
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(theme),
      child: Column(
        children: [
          for (int i = 0; i < recent.length; i++) ...[
            _exerciseItem(recent[i], exColor(recent[i].type), theme),
            if (i < recent.length - 1)
              Divider(height: 1, thickness: 1, color: _dividerColor),
          ],
        ],
      ),
    );
  }

  Widget _exerciseItem(ExerciseRecord r, Color color, QThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(r.type.icon, size: 18, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  r.type.displayName,
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: theme.textPrimary),
                ),
                Text(
                  _fmtDate(r.date),
                  style: TextStyle(fontSize: 12, color: theme.textHint),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${r.durationMinutes}分钟',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: theme.textPrimary),
              ),
              if (r.calories > 0)
                Text(
                  '${r.calories}千卡',
                  style: TextStyle(fontSize: 12, color: theme.textHint),
                ),
            ],
          ),
        ],
      ),
    );
  }

  /// 经期日历卡
  Widget _buildPeriodCalendar(HealthState state, QThemeData theme) {
    final now = DateTime.now();
    final lastDate = state.periodReminder.lastDate.isNotEmpty
        ? DateTime.tryParse(state.periodReminder.lastDate)
        : null;
    final cycleDays = state.periodReminder.cycleDays;
    final periodDays = state.periodReminder.durationDays;

    DateTime? nextDate;
    if (lastDate != null) {
      nextDate = lastDate.add(Duration(days: cycleDays));
    }

    final firstDay = DateTime(now.year, now.month, 1);
    final lastDay = DateTime(now.year, now.month + 1, 0);
    final startWeekday = firstDay.weekday % 7;
    final daysInMonth = lastDay.day;

    bool isInPeriod(int day) {
      if (lastDate == null) return false;
      final d = DateTime(now.year, now.month, day);
      final periodEnd = lastDate.add(Duration(days: periodDays - 1));
      if (!d.isBefore(lastDate) && !d.isAfter(periodEnd)) return true;
      if (nextDate != null) {
        final nextEnd = nextDate.add(Duration(days: periodDays - 1));
        if (!d.isBefore(nextDate) && !d.isAfter(nextEnd)) return true;
      }
      return false;
    }

    const weekHeaders = ['日', '一', '二', '三', '四', '五', '六'];
    final cells = <Widget>[];

    // 空白格
    for (int i = 0; i < startWeekday; i++) {
      cells.add(const SizedBox());
    }
    // 日期格
    for (int day = 1; day <= daysInMonth; day++) {
      final isToday = day == now.day;
      final inPeriod = isInPeriod(day);
      cells.add(
        Container(
          decoration: BoxDecoration(
            color: inPeriod ? _flameColor.withValues(alpha: 0.15) : null,
            borderRadius: BorderRadius.circular(8),
            border: isToday ? Border.all(color: theme.primaryColor, width: 1.5) : null,
          ),
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Center(
            child: Text(
              '$day',
              style: TextStyle(
                fontSize: 13,
                fontWeight: isToday || inPeriod ? FontWeight.w700 : FontWeight.w500,
                color: inPeriod ? _flameColor : isToday ? theme.primaryColor : theme.textPrimary,
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration(theme),
      child: Column(
        children: [
          Text(
            '${now.year}年${now.month}月',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: theme.textPrimary),
          ),
          const SizedBox(height: 12),
          // 星期头
          GridView.count(
            crossAxisCount: 7,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 1.4,
            children: weekHeaders
                .map((w) => Center(
                      child: Text(w, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: theme.textHint)),
                    ))
                .toList(),
          ),
          const SizedBox(height: 4),
          // 日期网格
          GridView.count(
            crossAxisCount: 7,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 2,
            crossAxisSpacing: 2,
            childAspectRatio: 1.1,
            children: cells,
          ),
          const SizedBox(height: 12),
          // 图例
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(color: _flameColor, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 6),
                  Text('经期', style: TextStyle(fontSize: 12, color: theme.textSecondary)),
                ],
              ),
              if (nextDate != null)
                Row(
                  children: [
                    Icon(Icons.circle_outlined, size: 12, color: theme.primaryColor),
                    const SizedBox(width: 4),
                    Text(
                      '预计下次: ${nextDate.month}/${nextDate.day}',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: theme.primaryColor),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }

  /// 智能分析 AI 入口
  Widget _buildAIEntry(BuildContext context, QThemeData theme) {
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            theme.primaryColor.withValues(alpha: 0.08),
            _sproutColor.withValues(alpha: 0.04),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: theme.primaryColor.withValues(alpha: 0.15)),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const HealthBrainPage()),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Row(
              children: [
                Icon(Icons.psychology, size: 28, color: theme.primaryColor),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'AI 健康助手',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: theme.textPrimary),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '智能分析 · 饮食建议 · 健康咨询',
                        style: TextStyle(fontSize: 13, color: theme.textSecondary),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, size: 20, color: theme.textHint),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// 卡片装饰
  BoxDecoration _cardDecoration(QThemeData theme) {
    return BoxDecoration(
      color: theme.cardColor,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: _borderColor),
      boxShadow: const [
        BoxShadow(color: Color(0x0D1F1A15), blurRadius: 2, offset: Offset(0, 1)),
      ],
    );
  }

  Widget _emptyCard(QThemeData theme, String text) {
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      padding: const EdgeInsets.all(24),
      decoration: _cardDecoration(theme),
      child: Center(
        child: Text(text, style: TextStyle(color: theme.textHint, fontSize: 14)),
      ),
    );
  }

  String _fmtDate(DateTime d) =>
      '${d.month.toString().padLeft(2, '0')}/${d.day.toString().padLeft(2, '0')}';
}

/// 饮水柱状图绘制器
class _BarChartPainter extends CustomPainter {
  final List<int> values;
  final double maxValue;
  final Color barColor;

  _BarChartPainter({
    required this.values,
    required this.maxValue,
    required this.barColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (maxValue == 0) return;

    final barWidth = size.width / 24;
    final barSpacing = barWidth * 0.3;

    for (var i = 0; i < 24; i++) {
      final value = values[i];
      if (value == 0) continue;

      final x = i * barWidth + barSpacing / 2;
      final barHeight = (value / maxValue) * size.height;
      final y = size.height - barHeight;

      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(x, y, barWidth - barSpacing, barHeight),
        const Radius.circular(3),
      );
      canvas.drawRRect(rect, Paint()..color = barColor.withValues(alpha: 0.7));
    }

    // 底部线
    canvas.drawLine(
      Offset(0, size.height),
      Offset(size.width, size.height),
      Paint()
        ..color = const Color(0xFFEFE6D8)
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(covariant _BarChartPainter old) =>
      values != old.values || maxValue != old.maxValue;
}
