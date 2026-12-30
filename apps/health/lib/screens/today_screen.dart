import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import 'package:reminder/reminder.dart';
import '../state/health_state.dart';
import '../models/health_models.dart';
import 'health_brain_page.dart';
import 'medicine_screen.dart';
import 'plan_screen.dart';

/// 今日健康页 - 视觉对齐设计稿
class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key});

  // 设计稿：渐变深一档（sprout 主题 primaryColor -> #1B5E20）
  static const Color _primaryDark = Color(0xFF1B5E20);

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final state = context.watch<HealthState>();

    return Scaffold(
      backgroundColor: theme.backgroundColor,
      body: CustomScrollView(
        slivers: [
          // 1. 渐变头部（延伸到状态栏，圆角底部）
          SliverToBoxAdapter(child: _buildHeader(context, theme)),

          // 2~6. 主体内容
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // 今日饮水
                _CollapsibleCard(
                  title: '今日饮水',
                  icon: Icons.water_drop,
                  iconColor: theme.primaryColor,
                  defaultExpanded: true,
                  summary: _buildWaterSummary(state),
                  theme: theme,
                  child: _buildWaterDetail(context, state, theme),
                ),
                const SizedBox(height: 12),

                // 吃药提醒概况（没设也显示空态）
                _CollapsibleCard(
                  title: '吃药提醒',
                  icon: Icons.medication,
                  iconColor: theme.warningColor,
                  defaultExpanded: false,
                  summary: _buildMedicineSummary(state),
                  theme: theme,
                  onTap: () => _push(context, const MedicineScreen()),
                  child: _buildMedicineOverview(state, theme),
                ),
                const SizedBox(height: 12),

                // 运动计划（没设也显示空态）
                _CollapsibleCard(
                  title: '运动计划',
                  icon: Icons.directions_run,
                  iconColor: theme.infoColor,
                  defaultExpanded: false,
                  summary: _buildExerciseSummary(state),
                  theme: theme,
                  onTap: () => _push(context, const PlanScreen()),
                  child: _buildExerciseOverview(state, theme),
                ),
                const SizedBox(height: 12),

                // 每日贴士（仅 brain 可用时显示，由 AI 生成定制化内容）
                if (_brainAvailable(context)) ...[
                  _CollapsibleCard(
                    title: '每日贴士',
                    icon: Icons.lightbulb,
                    iconColor: theme.infoColor,
                    defaultExpanded: false,
                    summary: _getDailyTipPreview(),
                    theme: theme,
                    child: _buildDailyTipContent(theme),
                  ),
                ],
              ]),
            ),
          ),

          // 底部留白给导航栏
          const SliverPadding(padding: EdgeInsets.only(bottom: 100)),
        ],
      ),
      // AI 助手入口（检测到 brain 才显示）
      floatingActionButton: _brainAvailable(context)
          ? _buildAIFAB(context, theme)
          : null,
    );
  }

  // ==================== 渐变头部 ====================

  Widget _buildHeader(BuildContext context, QThemeData theme) {
    final topInset = MediaQuery.of(context).padding.top;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [theme.primaryColor, _primaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(16),
          bottomRight: Radius.circular(16),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, topInset + 16, 16, 20),
        child: Row(
          children: [
            // 左侧图标容器
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.event_available,
                color: Colors.white,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            // 标题 + 日期副标题
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '今日健康',
                    style: QTextStyles.headlineSmall.copyWith(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _formatDate(DateTime.now()),
                    style: QTextStyles.bodySmall.copyWith(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      color: Colors.white.withValues(alpha: 0.88),
                    ),
                  ),
                ],
              ),
            ),
            // 右侧头像占位
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.45),
                  width: 2,
                ),
              ),
              child: const Icon(
                Icons.account_circle,
                color: Colors.white,
                size: 36,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime now) {
    const weekdays = [
      '星期一',
      '星期二',
      '星期三',
      '星期四',
      '星期五',
      '星期六',
      '星期日',
    ];
    return '${now.month}月${now.day}日 ${weekdays[now.weekday - 1]}';
  }

  // ==================== 三格紧凑统计卡 ====================

  Widget _buildStatGrid(HealthState state, QThemeData theme) {
    final counts = _todoCounts(state);
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            icon: Icons.water_drop,
            iconColor: theme.primaryColor,
            caption: '饮水',
            value: '${state.todayWater}ml',
            theme: theme,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _StatCard(
            icon: Icons.checklist,
            iconColor: theme.warningColor,
            caption: '待办',
            value: '${counts.$1}/${counts.$2}',
            theme: theme,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _StatCard(
            icon: Icons.monitor_heart,
            iconColor: theme.infoColor,
            caption: '运动',
            value:
                '${state.exercisePlan.thisWeekCount}/${state.exercisePlan.weeklyGoal}',
            theme: theme,
          ),
        ),
      ],
    );
  }

  /// 返回 (已完成次数, 总次数)
  (int, int) _todoCounts(HealthState state) {
    int total = 0;
    int done = 0;
    for (final m in state.medicineReminders) {
      if (!m.enabled) continue;
      for (final t in m.times) {
        total++;
        if (m.todayTaken.contains(t)) done++;
      }
    }
    return (done, total);
  }

  // ==================== 饮水追踪 ====================

  String _buildWaterSummary(HealthState state) {
    final progress = (state.waterProgress * 100).toInt();
    return '${state.todayWater}/${state.waterGoal}ml · $progress%';
  }

  Widget _buildWaterDetail(
    BuildContext context,
    HealthState state,
    QThemeData theme,
  ) {
    final progress = state.waterProgress.clamp(0.0, 1.0);
    final isDone = progress >= 1.0;
    final ringColor = isDone ? theme.successColor : theme.primaryColor;
    final mls = [100, 200, 300, 500];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 环形进度 + 快捷按钮
        Row(
          children: [
            SizedBox(
              width: 72,
              height: 72,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 72,
                    height: 72,
                    child: CustomPaint(
                      painter: _RingPainter(
                        progress: progress,
                        color: ringColor,
                        strokeWidth: 7,
                      ),
                      size: const Size(72, 72),
                    ),
                  ),
                  Text(
                    '${(progress * 100).toInt()}%',
                    style: QTextStyles.headlineSmall.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: theme.textPrimary,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Row(
                children: [
                  for (int i = 0; i < mls.length; i++) ...[
                    if (i > 0) const SizedBox(width: 8),
                    Expanded(
                      child: _WaterQuickBtn(
                        ml: mls[i],
                        onTap: () => state.addWater(mls[i]),
                        theme: theme,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
        // 分隔线 + 两端链接
        Container(
          margin: const EdgeInsets.only(top: 12),
          padding: const EdgeInsets.only(top: 12),
          decoration: const BoxDecoration(
            border: Border(
              top: BorderSide(color: QColors.warmDivider),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  if (state.waterRecords.isNotEmpty) {
                    state.undoLastWater();
                  }
                },
                child: Row(
                  children: [
                    Icon(Icons.undo, size: 14, color: theme.textSecondary),
                    const SizedBox(width: 4),
                    Text(
                      '撤销上次',
                      style: QTextStyles.bodySmall.copyWith(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: theme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _showWaterReminderDialog(context, state, theme),
                child: Row(
                  children: [
                    Icon(Icons.notifications, size: 14, color: theme.primaryColor),
                    const SizedBox(width: 4),
                    Text(
                      '提醒设置',
                      style: QTextStyles.bodySmall.copyWith(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: theme.primaryColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ==================== 饮水提醒设置对话框 ====================

  void _showWaterReminderDialog(
    BuildContext context,
    HealthState state,
    QThemeData theme,
  ) {
    final intervals = [60, 90, 120]; // 1小时, 1.5小时, 2小时
    int selectedInterval = 120; // 默认2小时

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Row(
            children: [
              Icon(Icons.water_drop, color: theme.primaryColor),
              const SizedBox(width: 8),
              const Text('饮水提醒设置'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('选择提醒间隔：'),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: intervals.map((min) {
                  final isSelected = selectedInterval == min;
                  final hours = min / 60;
                  return GestureDetector(
                    onTap: () => setDialogState(() => selectedInterval = min),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? theme.primaryColor
                            : theme.backgroundColor,
                        borderRadius: QRadii.mdRadius,
                        border: Border.all(
                          color: isSelected
                              ? theme.primaryColor
                              : theme.textHint.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Text(
                        hours == 1 ? '每小时' : '每${hours.toStringAsFixed(1)}小时',
                        style: QTextStyles.bodySmall.copyWith(
                          color: isSelected
                              ? QColors.pureWhite
                              : theme.textSecondary,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              const Text(
                '提醒将使用系统默认声音和温和震动。',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('取消'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(ctx);

                // 设置饮水提醒 - 使用系统默认声音，不震动
                final config = ReminderConfig(
                  type: ReminderType.WATER,
                  enabled: true,
                  repeatType: ReminderRepeatType.CUSTOM_INTERVAL,
                  customIntervalMinutes: selectedInterval,
                  title: '该喝水了',
                  body: '记得补充水分，保持健康',
                  soundEnabled: true,
                  soundPath: 'default', // 使用系统默认声音
                  vibrationEnabled: false, // 不震动
                  vibrationPattern: null,
                  priority: ReminderPriority.LOW,
                  channelId: 'water_channel',
                  channelName: '饮水提醒',
                  channelDescription: '定时饮水提醒',
                );

                await ReminderService.instance.waterReminder(
                  config: config,
                  intervalMinutes: selectedInterval,
                );

                // 显示成功提示
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('已设置每${selectedInterval / 60}小时饮水提醒'),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                }
              },
              child: const Text('确定'),
            ),
          ],
        ),
      ),
    );
  }

  // ==================== 导航 ====================

  void _push(BuildContext context, Widget screen) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => screen),
    );
  }

  // ==================== 吃药提醒概况 ====================

  String _buildMedicineSummary(HealthState state) {
    final enabled = state.medicineReminders.where((m) => m.enabled).length;
    return '${state.medicineReminders.length}种药 · ${enabled}种启用中';
  }

  Widget _buildMedicineOverview(HealthState state, QThemeData theme) {
    if (state.medicineReminders.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Text('还没有吃药提醒', style: QTextStyles.bodyMedium.copyWith(color: theme.textSecondary)),
      );
    }
    return Column(
      children: state.medicineReminders.map((m) {
        return ListTile(
          leading: Icon(Icons.medication, color: m.enabled ? theme.warningColor : theme.textHint),
          title: Text(m.name, style: QTextStyles.bodyMedium),
          subtitle: Text(m.times.join(' · '), style: QTextStyles.bodySmall),
          trailing: m.enabled
              ? (m.todayTaken.length == m.times.length
                  ? Text('✓ 已打卡', style: QTextStyles.bodySmall.copyWith(color: theme.successColor))
                  : Text('待打卡', style: QTextStyles.bodySmall.copyWith(color: theme.warningColor)))
              : Text('已停用', style: QTextStyles.bodySmall.copyWith(color: theme.textHint)),
        );
      }).toList(),
    );
  }

  // ==================== 运动计划概况 ====================

  String _buildExerciseSummary(HealthState state) {
    final plan = state.exercisePlan;
    if (!plan.enabled) return '计划未启用';
    return '本周 ${plan.thisWeekCount}/${plan.weeklyGoal} 次';
  }

  Widget _buildExerciseOverview(HealthState state, QThemeData theme) {
    final plan = state.exercisePlan;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('每周目标：${plan.weeklyGoal} 次', style: QTextStyles.bodyMedium),
              const Spacer(),
              Text('今日步数目标：${plan.dailyStepsGoal}', style: QTextStyles.bodySmall.copyWith(color: theme.textSecondary)),
            ],
          ),
          const SizedBox(height: 12),
          if (plan.records.isEmpty)
            Text('还没有运动记录，去记录第一次吧', style: QTextStyles.bodySmall.copyWith(color: theme.textHint))
          else
            ...plan.records.take(5).map((r) => ListTile(
                  dense: true,
                  leading: Icon(Icons.directions_run, size: 18, color: theme.infoColor),
                  title: Text(r.type.displayName, style: QTextStyles.bodySmall),
                  subtitle: Text('${r.durationMinutes}分钟 · ${r.calories}卡', style: QTextStyles.bodySmall.copyWith(fontSize: 11)),
                )),
        ],
      ),
    );
  }

  // ==================== 今日待办 ====================

  String _buildTodoSummary(HealthState state) {
    final counts = _todoCounts(state);
    if (counts.$2 > 0) return '${counts.$1}/${counts.$2} 已完成';
    if (state.sitReminder.enabled) return '久坐提醒已开启';
    return '全部完成';
  }

  Widget _buildTodoDetail(HealthState state, QThemeData theme) {
    final rows = <Widget>[];

    // 用药待办
    for (final med in state.medicineReminders) {
      if (!med.enabled || med.times.isEmpty) continue;
      rows.add(_buildMedRow(med, state, theme));
    }

    // 久坐提醒
    if (state.sitReminder.enabled) {
      rows.add(_buildSitRow(state, theme));
    }

    if (rows.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.check_circle, size: 40, color: theme.successColor),
              const SizedBox(height: 8),
              Text(
                '今日待办已全部完成',
                style: QTextStyles.bodyMedium.copyWith(
                  color: theme.textSecondary,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (int i = 0; i < rows.length; i++) ...[
          if (i > 0) const SizedBox(height: 8),
          rows[i],
        ],
      ],
    );
  }

  Widget _buildMedRow(
    MedicineReminder med,
    HealthState state,
    QThemeData theme,
  ) {
    return Row(
      children: [
        Text(
          med.name,
          style: QTextStyles.labelLarge.copyWith(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: theme.textPrimary,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Wrap(
            spacing: 6,
            runSpacing: 6,
            children: med.times.map((t) {
              final done = med.todayTaken.contains(t);
              return _MedChip(
                label: t,
                done: done,
                theme: theme,
                onTap: done ? null : () => state.markMedicineTaken(med.id, t),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildSitRow(HealthState state, QThemeData theme) {
    return Row(
      children: [
        Text(
          '该起身活动了',
          style: QTextStyles.labelLarge.copyWith(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: theme.textPrimary,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              _MedChip(
                label: '每${state.sitReminder.intervalMinutes}分钟',
                done: false,
                theme: theme,
                onTap: () => state.recordStandUp(),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ==================== 快捷记录 ====================

  Widget _buildQuickActions(BuildContext context, QThemeData theme) {
    return Row(
      children: [
        Expanded(
          child: _QuickEntry(
            icon: Icons.monitor_weight,
            color: theme.primaryColor,
            label: '体重',
            onTap: () => _showWeightSheet(context, theme),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _QuickEntry(
            icon: Icons.monitor_heart,
            color: theme.infoColor,
            label: '运动',
            onTap: () => _showExerciseSheet(context, theme),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _QuickEntry(
            icon: Icons.favorite,
            color: QColors.deepForest,
            label: '经期',
            onTap: () {},
          ),
        ),
      ],
    );
  }

  // ==================== 每日贴士 ====================

  static const List<String> _tips = [
    '每天喝够 8 杯水（约 2000ml）有助维持新陈代谢与皮肤水润，建议分散在晨起、餐前与午后少量多次饮用。',
    '久坐每小时起身活动 3 分钟可缓解肩颈压力；睡前 1 小时减少屏幕使用，有助提升睡眠质量。',
    '保持规律运动，每周 3-5 次，每次 30 分钟以上效果更佳。',
    '眼睛也需要休息，试试 20-20-20 法则：每 20 分钟看 20 英尺外 20 秒。',
    '早餐是一天中最重要的一餐，别因为赶时间而忽略。',
    '午睡 20 分钟，下午精力更充沛；超过 30 分钟可能进入深睡反而更累。',
  ];

  String _getDailyTipPreview() {
    final tip = _tips[DateTime.now().day % _tips.length];
    return tip.length > 12 ? '${tip.substring(0, 12)}...' : tip;
  }

  Widget _buildDailyTipContent(QThemeData theme) {
    final idx = DateTime.now().day % _tips.length;
    final t1 = _tips[idx];
    final t2 = _tips[(idx + 1) % _tips.length];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          t1,
          style: QTextStyles.bodyMedium.copyWith(
            fontSize: 13,
            height: 1.6,
            color: theme.textSecondary,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          t2,
          style: QTextStyles.bodyMedium.copyWith(
            fontSize: 13,
            height: 1.6,
            color: theme.textSecondary,
          ),
        ),
      ],
    );
  }

  // ==================== AI 助手 FAB ====================

  bool _brainAvailable(BuildContext context) {
    return context.select((HealthState s) => s.brainAvailable);
  }

  Widget _buildAIFAB(BuildContext context, QThemeData theme) {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [theme.primaryColor, _primaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: theme.primaryColor.withValues(alpha: 0.4),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(28),
        child: InkWell(
          borderRadius: BorderRadius.circular(28),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const HealthBrainPage()),
          ),
          child: const Icon(Icons.psychology, color: Colors.white, size: 24),
        ),
      ),
    );
  }

  // ==================== 体重记录弹窗 ====================

  void _showWeightSheet(BuildContext context, QThemeData theme) {
    final ctrl = TextEditingController();
    final state = context.read<HealthState>();
    if (state.currentWeight != null) {
      ctrl.text = state.currentWeight!.toStringAsFixed(1);
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        padding: EdgeInsets.fromLTRB(
          24,
          16,
          24,
          MediaQuery.of(ctx).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.textHint.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              '记录体重',
              style: QTextStyles.headlineSmall.copyWith(
                color: theme.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: ctrl,
              keyboardType: TextInputType.number,
              style: QTextStyles.headlineMedium.copyWith(
                color: theme.textPrimary,
              ),
              decoration: InputDecoration(
                suffixText: 'kg',
                suffixStyle: QTextStyles.bodyLarge.copyWith(
                  color: theme.textHint,
                ),
                border: InputBorder.none,
                filled: true,
                fillColor: theme.surfaceColor,
                contentPadding: const EdgeInsets.all(16),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: QGradientButton(
                label: '记录',
                onPressed: () {
                  final kg = double.tryParse(ctrl.text);
                  if (kg != null && kg > 0) {
                    state.recordWeight(kg);
                    Navigator.pop(ctx);
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==================== 运动记录弹窗 ====================

  void _showExerciseSheet(BuildContext context, QThemeData theme) {
    final state = context.read<HealthState>();
    final ctrl = TextEditingController(text: '30');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        ExerciseType? selected = ExerciseType.running;

        return StatefulBuilder(
          builder: (ctx, setSheetState) => Container(
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(32),
              ),
            ),
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: theme.textHint.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  '记录运动',
                  style: QTextStyles.headlineSmall.copyWith(
                    color: theme.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 16),

                // 运动类型选择
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: ExerciseType.values.map((type) {
                    final isSelected = selected == type;
                    return GestureDetector(
                      onTap: () => setSheetState(() => selected = type),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? theme.primaryColor.withValues(alpha: 0.15)
                              : theme.surfaceColor,
                          borderRadius: BorderRadius.circular(12),
                          border: isSelected
                              ? Border.all(
                                  color: theme.primaryColor.withValues(
                                    alpha: 0.4,
                                  ),
                                )
                              : null,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              type.icon,
                              size: 18,
                              color: isSelected
                                  ? theme.primaryColor
                                  : theme.textHint,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              type.displayName,
                              style: QTextStyles.bodyMedium.copyWith(
                                color: isSelected
                                    ? theme.primaryColor
                                    : theme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),

                // 时长
                Row(
                  children: [
                    Text(
                      '时长',
                      style: QTextStyles.bodyLarge.copyWith(
                        color: theme.textSecondary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: ctrl,
                        keyboardType: TextInputType.number,
                        style: QTextStyles.bodyLarge.copyWith(
                          color: theme.textPrimary,
                        ),
                        decoration: InputDecoration(
                          suffixText: '分钟',
                          suffixStyle: QTextStyles.bodySmall.copyWith(
                            color: theme.textHint,
                          ),
                          border: InputBorder.none,
                          filled: true,
                          fillColor: theme.surfaceColor,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                SizedBox(
                  width: double.infinity,
                  child: QGradientButton(
                    label: '完成',
                    onPressed: () {
                      final mins = int.tryParse(ctrl.text) ?? 30;
                      final calories =
                          (mins * (selected?.caloriesPerMinute ?? 6));
                      state.addExerciseRecord(
                        ExerciseRecord(
                          id: DateTime.now().millisecondsSinceEpoch.toString(),
                          type: selected!,
                          durationMinutes: mins,
                          calories: calories,
                          date: DateTime.now(),
                        ),
                      );
                      Navigator.pop(ctx);
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ==================== 三格统计卡 ====================

class _StatCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String caption;
  final String value;
  final QThemeData theme;

  const _StatCard({
    required this.icon,
    required this.iconColor,
    required this.caption,
    required this.value,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: QColors.warmBorder),
        boxShadow: QShadows.warmSm,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 20, color: iconColor),
              const SizedBox(width: 5),
              Text(
                caption,
                style: QTextStyles.bodySmall.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: theme.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: QTextStyles.headlineSmall.copyWith(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: theme.textPrimary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

// ==================== 饮水快捷按钮 ====================

class _WaterQuickBtn extends StatelessWidget {
  final int ml;
  final VoidCallback onTap;
  final QThemeData theme;

  const _WaterQuickBtn({
    required this.ml,
    required this.onTap,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 36,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: theme.primaryColor.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          '${ml}ml',
          style: QTextStyles.labelLarge.copyWith(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: theme.primaryColor,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ),
    );
  }
}

// ==================== 待办时间 chip ====================

class _MedChip extends StatelessWidget {
  final String label;
  final bool done;
  final VoidCallback? onTap;
  final QThemeData theme;

  const _MedChip({
    required this.label,
    required this.done,
    required this.theme,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bg = done
        ? theme.successColor.withValues(alpha: 0.14)
        : QColors.warmMuted;
    final fg = done ? theme.successColor : theme.textSecondary;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 28,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(9999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (done) ...[
              Icon(Icons.check, size: 13, color: fg),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: QTextStyles.labelLarge.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: fg,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==================== 快捷记录入口 ====================

class _QuickEntry extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback onTap;

  const _QuickEntry({
    required this.icon,
    required this.color,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: QColors.warmBorder),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: QColors.warmMuted,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 20, color: color),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: QTextStyles.labelLarge.copyWith(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: theme.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 环形进度绘制器
class _RingPainter extends CustomPainter {
  final double progress;
  final Color color;
  final double strokeWidth;

  _RingPainter({
    required this.progress,
    required this.color,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    // 背景环
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = color.withValues(alpha: 0.1)
        ..strokeWidth = strokeWidth
        ..style = PaintingStyle.stroke,
    );

    // 进度弧
    if (progress > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -1.5708, // 从顶部开始 (-π/2)
        progress * 6.2832, // 2π * progress
        false,
        Paint()
          ..color = color
          ..strokeWidth = strokeWidth
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) =>
      progress != old.progress || color != old.color;
}

/// 可折叠卡片组件
class _CollapsibleCard extends StatefulWidget {
  final String title;
  final IconData icon;
  final Color iconColor;
  final bool defaultExpanded;
  final String summary;
  final Widget child;
  final QThemeData theme;
  final VoidCallback? onTap;

  const _CollapsibleCard({
    required this.title,
    required this.icon,
    required this.iconColor,
    required this.defaultExpanded,
    required this.summary,
    required this.child,
    required this.theme,
    this.onTap,
  });

  @override
  State<_CollapsibleCard> createState() => _CollapsibleCardState();
}

class _CollapsibleCardState extends State<_CollapsibleCard> {
  late bool _isExpanded;

  @override
  void initState() {
    super.initState();
    _isExpanded = widget.defaultExpanded;
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.theme;
    final card = Container(
      decoration: BoxDecoration(
        color: t.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: QColors.warmBorder),
        boxShadow: QShadows.warmSm,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          // 标题栏(始终显示)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() => _isExpanded = !_isExpanded),
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
              child: Row(
                children: [
                  // 图标容器
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: widget.iconColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(widget.icon, size: 18, color: widget.iconColor),
                  ),
                  const SizedBox(width: 10),
                  // 标题
                  Expanded(
                    child: Text(
                      widget.title,
                      style: QTextStyles.titleMedium.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: t.textPrimary,
                      ),
                    ),
                  ),
                  // 摘要
                  Flexible(
                    child: Text(
                      widget.summary,
                      overflow: TextOverflow.ellipsis,
                      style: QTextStyles.bodySmall.copyWith(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: t.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // 展开/折叠箭头
                  AnimatedRotation(
                    duration: const Duration(milliseconds: 200),
                    turns: _isExpanded ? 0.5 : 0,
                    child: Icon(
                      Icons.keyboard_arrow_down,
                      size: 20,
                      color: t.textHint,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 详细内容(展开时显示)
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 200),
            crossFadeState: _isExpanded
                ? CrossFadeState.showFirst
                : CrossFadeState.showSecond,
            firstChild: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: widget.child,
            ),
            secondChild: const SizedBox.shrink(),
          ),
        ],
      ),
    );
    return widget.onTap != null
        ? GestureDetector(onTap: widget.onTap, child: card)
        : card;
  }
}
