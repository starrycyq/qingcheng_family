import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import '../state/health_state.dart';
import 'medicine_screen.dart';
import 'sit_screen.dart';
import 'sleep_screen.dart';
import 'period_screen.dart';
import 'eye_screen.dart';
import 'water_screen.dart';

/// 健康计划页 - 视觉对齐设计稿
class PlanScreen extends StatelessWidget {
  const PlanScreen({super.key});

  // 设计稿：渐变深一档（新芽绿 primaryColor -> #1B5E20）
  static const Color _primaryDark = Color(0xFF1B5E20);

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final state = context.watch<HealthState>();

    return Scaffold(
      backgroundColor: theme.backgroundColor,
      body: CustomScrollView(
        slivers: [
          // 1. 渐变头部
          SliverToBoxAdapter(child: _buildHeader(context, theme)),

          // 2. 章节标题 - 每日提醒
          SliverToBoxAdapter(
            child: _buildSectionTitle(
              '每日提醒',
              Icons.notifications_active,
              theme,
            ),
          ),

          // 3. 六大提醒列表
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _ReminderTile(
                  icon: Icons.water_drop,
                  title: '饮水提醒',
                  subtitle:
                      '目标${state.waterGoal}ml · 今日${state.todayWater}ml',
                  color: theme.primaryColor,
                  onTap: () => _push(context, const WaterScreen()),
                ),
                const SizedBox(height: 10),
                _ReminderTile(
                  icon: Icons.accessibility_new,
                  title: '久坐提醒',
                  subtitle: state.sitReminder.enabled
                      ? '每${state.sitReminder.intervalMinutes}分钟提醒'
                      : '未开启',
                  color: QColors.deepForest,
                  enabled: state.sitReminder.enabled,
                  onTap: () => _push(context, const SitScreen()),
                  onToggle: (v) => state.updateSitReminder(
                    state.sitReminder.copyWith(enabled: v),
                  ),
                ),
                const SizedBox(height: 10),
                _ReminderTile(
                  icon: Icons.bedtime,
                  title: '睡眠提醒',
                  subtitle: state.sleepReminder.enabled
                      ? '${state.sleepReminder.prepareTime} 就寝'
                      : '未开启',
                  color: theme.infoColor,
                  enabled: state.sleepReminder.enabled,
                  onTap: () => _push(context, const SleepScreen()),
                  onToggle: (v) => state.updateSleepReminder(
                    state.sleepReminder.copyWith(enabled: v),
                  ),
                ),
                const SizedBox(height: 10),
                _ReminderTile(
                  icon: Icons.visibility,
                  title: '护眼提醒',
                  subtitle: state.eyeReminder.enabled ? '20-20-20法则' : '未开启',
                  color: QColors.sproutGreen,
                  enabled: state.eyeReminder.enabled,
                  onTap: () => _push(context, const EyeScreen()),
                  onToggle: (v) => state.updateEyeReminder(
                    state.eyeReminder.copyWith(enabled: v),
                  ),
                ),
                const SizedBox(height: 10),
                _ReminderTile(
                  icon: Icons.medication,
                  title: '吃药提醒',
                  subtitle: '${state.medicineReminders.length}种药品',
                  color: theme.warningColor,
                  onTap: () => _push(context, const MedicineScreen()),
                ),
                const SizedBox(height: 10),
                _ReminderTile(
                  icon: Icons.calendar_month,
                  title: '经期提醒',
                  subtitle: state.periodReminder.enabled
                      ? '周期${state.periodReminder.cycleDays}天'
                      : '未开启',
                  color: QColors.flameOrange,
                  enabled: state.periodReminder.enabled,
                  onTap: () => _push(context, const PeriodScreen()),
                  onToggle: (v) => state.updatePeriodReminder(
                    state.periodReminder.copyWith(enabled: v),
                  ),
                ),
              ]),
            ),
          ),

          // 4. 运动计划卡片
          const SliverToBoxAdapter(child: SizedBox(height: 16)),
          SliverToBoxAdapter(
            child: _buildExercisePlan(state, theme),
          ),

          // 底部留白给导航栏
          const SliverPadding(padding: EdgeInsets.only(bottom: 100)),
        ],
      ),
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
            // 左侧 44x44 图标容器
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.tune, color: Colors.white, size: 22),
            ),
            const SizedBox(width: 12),
            // 标题 + 副标题
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '健康计划',
                    style: QTextStyles.headlineSmall.copyWith(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '管理你的健康提醒',
                    style: QTextStyles.bodySmall.copyWith(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==================== 章节标题 ====================

  Widget _buildSectionTitle(String title, IconData icon, QThemeData theme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: theme.primaryColor),
          const SizedBox(width: 8),
          Text(
            title,
            style: QTextStyles.titleMedium.copyWith(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: theme.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  // ==================== 运动计划卡片 ====================

  Widget _buildExercisePlan(HealthState state, QThemeData theme) {
    final plan = state.exercisePlan;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: QColors.warmBorder),
        boxShadow: QShadows.warmSm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 头部行
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: theme.warningColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.fitness_center,
                  size: 20,
                  color: theme.warningColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '运动计划',
                  style: QTextStyles.titleMedium.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: theme.textPrimary,
                  ),
                ),
              ),
              _QcToggle(
                value: plan.enabled,
                onChanged: (v) => state.toggleExerciseEnabled(v),
                activeColor: theme.primaryColor,
              ),
            ],
          ),

          if (plan.enabled) ...[
            const SizedBox(height: 16),
            // 设置区（灰色背景容器）
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: QColors.warmMuted,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  _SettingsRow(
                    label: '每周运动次数',
                    value: '${plan.weeklyGoal} 次',
                    onDecrement: plan.weeklyGoal > 1
                        ? () => state.updateExercisePlan(
                              plan.copyWith(weeklyGoal: plan.weeklyGoal - 1),
                            )
                        : null,
                    onIncrement: plan.weeklyGoal < 7
                        ? () => state.updateExercisePlan(
                              plan.copyWith(weeklyGoal: plan.weeklyGoal + 1),
                            )
                        : null,
                    theme: theme,
                  ),
                  // 行间分隔线
                  Container(
                    height: 1,
                    margin: const EdgeInsets.symmetric(vertical: 10),
                    color: QColors.warmDivider,
                  ),
                  _SettingsRow(
                    label: '每日步数目标',
                    value: '${plan.dailyStepsGoal} 步',
                    onDecrement: plan.dailyStepsGoal > 2000
                        ? () => state.updateExercisePlan(
                              plan.copyWith(
                                dailyStepsGoal: plan.dailyStepsGoal - 1000,
                              ),
                            )
                        : null,
                    onIncrement: plan.dailyStepsGoal < 20000
                        ? () => state.updateExercisePlan(
                              plan.copyWith(
                                dailyStepsGoal: plan.dailyStepsGoal + 1000,
                              ),
                            )
                        : null,
                    theme: theme,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            // 进度行
            Row(
              children: [
                Icon(Icons.check_circle, size: 16, color: theme.successColor),
                const SizedBox(width: 6),
                Text(
                  '本周已完成 ${plan.thisWeekCount}/${plan.weeklyGoal} 次',
                  style: QTextStyles.bodySmall.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: theme.textSecondary,
                  ),
                ),
                const Spacer(),
                Text(
                  '共${plan.records.length}条记录',
                  style: QTextStyles.bodySmall.copyWith(
                    fontSize: 12,
                    color: theme.textHint,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  void _push(BuildContext context, Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }
}

// ==================== 提醒列表项 ====================

class _ReminderTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;
  final ValueChanged<bool>? onToggle;
  final bool enabled;

  const _ReminderTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
    this.onToggle,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);

    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: QColors.warmBorder),
        boxShadow: QShadows.warmSm,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                // 左侧 40x40 图标容器
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, size: 20, color: color),
                ),
                const SizedBox(width: 12),
                // 中间：名称 + 副标题
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        style: QTextStyles.bodyLarge.copyWith(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: theme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: QTextStyles.bodySmall.copyWith(
                          fontSize: 12.5,
                          color: theme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                // 右侧：开关或箭头
                if (onToggle != null)
                  _QcToggle(
                    value: enabled,
                    onChanged: onToggle!,
                    activeColor: theme.primaryColor,
                  )
                else
                  Icon(Icons.chevron_right, color: theme.textHint, size: 22),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ==================== iOS 风格开关 ====================

class _QcToggle extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  final Color activeColor;

  const _QcToggle({
    required this.value,
    required this.onChanged,
    required this.activeColor,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        width: 44,
        height: 24,
        decoration: BoxDecoration(
          color: value ? activeColor : QColors.warmMuted,
          borderRadius: BorderRadius.circular(9999),
        ),
        child: Stack(
          children: [
            AnimatedPositioned(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              left: value ? 22 : 2,
              top: 2,
              child: Container(
                width: 20,
                height: 20,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: QShadows.warmSm,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==================== 运动计划设置行 ====================

class _SettingsRow extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback? onDecrement;
  final VoidCallback? onIncrement;
  final QThemeData theme;

  const _SettingsRow({
    required this.label,
    required this.value,
    required this.onDecrement,
    required this.onIncrement,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          label,
          style: QTextStyles.bodyMedium.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: theme.textPrimary,
          ),
        ),
        const Spacer(),
        _StepBtn(icon: Icons.remove, onTap: onDecrement, theme: theme),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            value,
            style: QTextStyles.bodyLarge.copyWith(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: theme.textPrimary,
            ),
          ),
        ),
        _StepBtn(icon: Icons.add, onTap: onIncrement, theme: theme),
      ],
    );
  }
}

// ==================== 步进按钮 ====================

class _StepBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final QThemeData theme;

  const _StepBtn({
    required this.icon,
    required this.onTap,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    final active = onTap != null;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: theme.cardColor,
          border: Border.all(color: QColors.warmBorder),
        ),
        child: Icon(
          icon,
          size: 18,
          color: active ? theme.primaryColor : theme.textHint,
        ),
      ),
    );
  }
}
