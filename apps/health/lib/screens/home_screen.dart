import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import '../state/health_state.dart';
import 'medicine_screen.dart';
import 'sit_screen.dart';
import 'sleep_screen.dart';
import 'period_screen.dart';
import 'eye_screen.dart';

/// 首页 - 参考Android原始设计
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, this.onSwitchToWater});

  final VoidCallback? onSwitchToWater;

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final state = context.watch<HealthState>();

    return Scaffold(
      backgroundColor: theme.backgroundColor,
      body: CustomScrollView(
        slivers: [
          // 顶部标题栏
          SliverToBoxAdapter(
            child: QAppHeader.gradient(
              icon: Icons.favorite,
              title: '清诚健康',
              subtitle: _getGreeting(),
              iconGradient: [
                theme.successColor,
                theme.successColor.withValues(alpha: 0.8),
              ],
              backgroundGradient: [
                theme.successColor.withValues(alpha: 0.1),
                theme.backgroundColor,
              ],
            ),
          ),

          // 今日饮水速览
          SliverToBoxAdapter(child: _buildWaterCard(state, theme)),

          // 功能卡片标题
          SliverToBoxAdapter(child: _buildSectionTitle('6大健康提醒', theme)),

          // 功能卡片网格
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 0.95,
              ),
              delegate: SliverChildBuilderDelegate((context, index) {
                return QAnimations.scaleIn(
                  delay: Duration(milliseconds: index * 50),
                  child: _buildFeatureCard(context, index, state, theme),
                );
              }, childCount: 6),
            ),
          ),

          const SliverPadding(padding: EdgeInsets.only(bottom: 32)),
        ],
      ),
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 6) return '夜深了，早点休息';
    if (hour < 9) return '早安，新的一天开始了';
    if (hour < 12) return '上午好，记得喝水哦';
    if (hour < 14) return '中午好，吃完饭活动一下';
    if (hour < 18) return '下午好，工作累了休息下';
    if (hour < 22) return '晚上好，准备休息了吗';
    return '夜深了，早点休息';
  }

  Widget _buildWaterCard(HealthState state, QThemeData theme) {
    final progress = state.waterProgress.clamp(0.0, 1.0);
    final isGoalReached = progress >= 1.0;

    return Container(
      margin: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isGoalReached
              ? [theme.successColor.withValues(alpha: 0.8), theme.successColor]
              : [
                  theme.primaryColor.withValues(alpha: 0.8),
                  theme.primaryColor,
                ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color:
                (isGoalReached ? theme.successColor : theme.primaryColor)
                    .withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: QColors.pureWhite.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.water_drop,
                  color: QColors.pureWhite,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '今日饮水',
                      style: QTextStyles.titleMedium.copyWith(
                        color: QColors.pureWhite.withValues(alpha: 0.9),
                      ),
                    ),
                    Text(
                      isGoalReached ? '目标已达成！' : '继续保持',
                      style: QTextStyles.bodySmall.copyWith(
                        color: QColors.pureWhite.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: QColors.pureWhite.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${(progress * 100).toInt()}%',
                  style: QTextStyles.labelLarge.copyWith(
                    color: QColors.pureWhite,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${state.todayWater}',
                      style: QTextStyles.headlineLarge.copyWith(
                        color: QColors.pureWhite,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'ml / ${state.waterGoal}ml',
                      style: QTextStyles.bodyMedium.copyWith(
                        color: QColors.pureWhite.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: QColors.pureWhite.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: SizedBox(
                    width: 40,
                    height: 40,
                    child: CircularProgressIndicator(
                      value: progress,
                      backgroundColor: QColors.pureWhite.withValues(alpha: 0.2),
                      valueColor: const AlwaysStoppedAnimation(
                        QColors.pureWhite,
                      ),
                      strokeWidth: 4,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: QColors.pureWhite.withValues(alpha: 0.2),
              valueColor: const AlwaysStoppedAnimation(QColors.pureWhite),
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, QThemeData theme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 24,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  theme.successColor,
                  theme.successColor.withValues(alpha: 0.6),
                ],
              ),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            title,
            style: QTextStyles.titleLarge.copyWith(
              color: theme.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureCard(
    BuildContext context,
    int index,
    HealthState state,
    QThemeData theme,
  ) {
    // 参考Android原始设计的6大功能 + 对应颜色
    final features = [
      _FeatureData(
        '吃药提醒',
        '按时吃药，守护健康',
        Icons.medication,
        theme.primaryColor,
        state.medicineReminders.isNotEmpty &&
            state.medicineReminders.every((m) => m.enabled),
      ),
      _FeatureData(
        '久坐提醒',
        '定时起身，活动筋骨',
        Icons.event_seat,
        theme.warningColor,
        state.sitReminder.enabled,
      ),
      _FeatureData(
        '睡眠准备',
        '提前断网，安心入睡',
        Icons.bedtime,
        theme.infoColor,
        state.sleepReminder.enabled,
      ),
      _FeatureData(
        '经期提醒',
        '贴心预测，提前准备',
        Icons.favorite,
        QColors.flameOrange,
        state.periodReminder.enabled,
      ),
      _FeatureData(
        '护眼提醒',
        '20-20-20护眼法则',
        Icons.visibility,
        theme.successColor,
        state.eyeReminder.enabled,
      ),
      _FeatureData(
        '喝水追踪',
        '充足饮水，活力满满',
        Icons.water_drop,
        theme.primaryColor,
        state.waterReminder.enabled,
      ),
    ];

    final f = features[index];

    return QAppCard(
      onTap: () => _navigateToFeature(context, index),
      backgroundColor: f.isEnabled ? theme.cardColor : theme.backgroundColor,
      borderColor: f.isEnabled
          ? f.color.withValues(alpha: 0.3)
          : theme.textHint.withValues(alpha: 0.15),
      showShadow: f.isEnabled,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  gradient: f.isEnabled
                      ? LinearGradient(
                          colors: [f.color, f.color.withValues(alpha: 0.8)],
                        )
                      : null,
                  color: f.isEnabled
                      ? null
                      : theme.textHint.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  f.icon,
                  color: f.isEnabled ? QColors.pureWhite : theme.textHint,
                  size: 24,
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: theme.textHint.withValues(alpha: 0.5),
                size: 20,
              ),
            ],
          ),
          const Spacer(),
          Text(
            f.title,
            style: QTextStyles.titleSmall.copyWith(
              color: f.isEnabled ? theme.textPrimary : theme.textHint,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            f.subtitle,
            style: QTextStyles.bodySmall.copyWith(
              color: f.isEnabled
                  ? theme.textSecondary
                  : theme.textHint.withValues(alpha: 0.7),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  void _navigateToFeature(BuildContext context, int index) {
    switch (index) {
      case 0: // 吃药提醒
        Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const MedicineScreen()));
      case 1: // 久坐提醒
        Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const SitScreen()));
      case 2: // 睡眠准备
        Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const SleepScreen()));
      case 3: // 经期提醒
        Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const PeriodScreen()));
      case 4: // 护眼提醒
        Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const EyeScreen()));
      case 5: // 喝水追踪 - 切换到饮水tab
        onSwitchToWater?.call();
    }
  }
}

class _FeatureData {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final bool isEnabled;
  const _FeatureData(
    this.title,
    this.subtitle,
    this.icon,
    this.color,
    this.isEnabled,
  );
}
