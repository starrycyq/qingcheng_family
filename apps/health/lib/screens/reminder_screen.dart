import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import '../state/health_state.dart';
import 'medicine_screen.dart';
import 'sit_screen.dart';
import 'sleep_screen.dart';
import 'period_screen.dart';
import 'eye_screen.dart';

/// 提醒管理页面 - 展示所有6大提醒的状态
class ReminderScreen extends StatelessWidget {
  const ReminderScreen({super.key, this.onSwitchToWater});

  final VoidCallback? onSwitchToWater;

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final state = context.watch<HealthState>();

    return Scaffold(
      appBar: const QAppBar(title: '提醒总览', showBack: false),
      body: ListView(
        padding: QSpacing.pagePadding,
        children: [
          _buildReminderItem(
            context: context,
            icon: Icons.medication,
            title: '吃药提醒',
            subtitle: state.medicineReminders.isEmpty
                ? '未添加药品'
                : '${state.medicineReminders.where((m) => m.enabled).length}个药品提醒',
            color: theme.primaryColor,
            isEnabled: state.medicineReminders.any((m) => m.enabled),
            onTap: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const MedicineScreen())),
            theme: theme,
          ),
          _buildReminderItem(
            context: context,
            icon: Icons.event_seat,
            title: '久坐提醒',
            subtitle: state.sitReminder.enabled
                ? '每${state.sitReminder.intervalMinutes}分钟'
                : '已关闭',
            color: theme.warningColor,
            isEnabled: state.sitReminder.enabled,
            onTap: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const SitScreen())),
            theme: theme,
          ),
          _buildReminderItem(
            context: context,
            icon: Icons.bedtime,
            title: '睡眠准备',
            subtitle: state.sleepReminder.enabled
                ? '${state.sleepReminder.prepareTime} 提醒'
                : '已关闭',
            color: theme.infoColor,
            isEnabled: state.sleepReminder.enabled,
            onTap: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const SleepScreen())),
            theme: theme,
          ),
          _buildReminderItem(
            context: context,
            icon: Icons.favorite,
            title: '经期提醒',
            subtitle: state.periodReminder.enabled
                ? '周期${state.periodReminder.cycleDays}天'
                : '已关闭',
            color: QColors.flameOrange,
            isEnabled: state.periodReminder.enabled,
            onTap: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const PeriodScreen())),
            theme: theme,
          ),
          _buildReminderItem(
            context: context,
            icon: Icons.visibility,
            title: '护眼提醒',
            subtitle: state.eyeReminder.enabled
                ? '每${state.eyeReminder.intervalMinutes}分钟'
                : '已关闭',
            color: theme.successColor,
            isEnabled: state.eyeReminder.enabled,
            onTap: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const EyeScreen())),
            theme: theme,
          ),
          _buildReminderItem(
            context: context,
            icon: Icons.water_drop,
            title: '喝水追踪',
            subtitle: state.waterReminder.enabled
                ? '目标${state.waterGoal}ml'
                : '已关闭',
            color: theme.primaryColor,
            isEnabled: state.waterReminder.enabled,
            onTap: () => onSwitchToWater?.call(),
            theme: theme,
          ),
        ],
      ),
    );
  }

  Widget _buildReminderItem({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required bool isEnabled,
    required VoidCallback onTap,
    required QThemeData theme,
  }) {
    return QCard(
      margin: const EdgeInsets.only(bottom: 12),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              gradient: isEnabled
                  ? LinearGradient(
                      colors: [color, color.withValues(alpha: 0.8)],
                    )
                  : null,
              color: isEnabled ? null : theme.textHint.withValues(alpha: 0.1),
              borderRadius: QRadii.mdRadius,
            ),
            child: Icon(
              icon,
              color: isEnabled ? QColors.pureWhite : theme.textHint,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: QTextStyles.titleSmall.copyWith(
                    color: theme.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: QTextStyles.bodySmall.copyWith(
                    color: isEnabled ? color : theme.textHint,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: isEnabled
                  ? color.withValues(alpha: 0.1)
                  : theme.textHint.withValues(alpha: 0.05),
              borderRadius: QRadii.smRadius,
            ),
            child: Text(
              isEnabled ? '已开启' : '已关闭',
              style: QTextStyles.labelSmall.copyWith(
                color: isEnabled ? color : theme.textHint,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Icon(Icons.chevron_right, color: theme.textHint, size: 20),
        ],
      ),
    );
  }
}
