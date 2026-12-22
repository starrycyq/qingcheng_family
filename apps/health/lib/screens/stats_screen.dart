import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import '../state/health_state.dart';

/// 统计页面
class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final state = context.watch<HealthState>();

    return Scaffold(
      appBar: const QAppBar(title: '健康统计', showBack: false),
      body: ListView(
        padding: QSpacing.pagePadding,
        children: [
          // 今日概览
          Text(
            '今日概览',
            style: QTextStyles.titleMedium.copyWith(color: theme.textPrimary),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: QStatCard(
                  label: '饮水量',
                  value: '${state.todayWater}',
                  unit: 'ml',
                  icon: Icons.water_drop,
                  progress: state.waterProgress,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GestureDetector(
                  onTap: () => _showWeightDialog(context, state),
                  child: QStatCard(
                    label: '体重',
                    value: state.currentWeight?.toStringAsFixed(1) ?? '--',
                    unit: 'kg',
                    icon: Icons.monitor_weight,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // 体重记录入口
          QCard(
            onTap: () => _showWeightDialog(context, state),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: theme.primaryColor.withValues(alpha: 0.1),
                    borderRadius: QRadii.mdRadius,
                  ),
                  child: Icon(
                    Icons.monitor_weight,
                    color: theme.primaryColor,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '记录体重',
                        style: QTextStyles.titleSmall.copyWith(
                          color: theme.textPrimary,
                        ),
                      ),
                      Text(
                        state.currentWeight != null
                            ? '最新：${state.currentWeight}kg · 点击更新'
                            : '点击记录今日体重',
                        style: QTextStyles.bodySmall.copyWith(
                          color: theme.textHint,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: theme.textHint),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // 饮水记录次数
          QCard(
            title: '今日饮水记录',
            leading: Icons.list,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '共 ${state.waterRecords.length} 次饮水',
                  style: QTextStyles.headlineSmall.copyWith(
                    color: theme.primaryColor,
                  ),
                ),
                const SizedBox(height: 8),
                if (state.waterRecords.isNotEmpty)
                  Text(
                    '平均每次 ${(state.todayWater / state.waterRecords.length).round()} ml',
                    style: QTextStyles.bodyMedium.copyWith(
                      color: theme.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // 提醒状态
          QCard(
            title: '提醒状态',
            leading: Icons.notifications_active,
            child: Column(
              children: [
                _buildReminderStatus(
                  '吃药提醒',
                  state.medicineReminders.any((m) => m.enabled),
                  theme.primaryColor,
                  theme,
                ),
                _buildReminderStatus(
                  '久坐提醒',
                  state.sitReminder.enabled,
                  theme.warningColor,
                  theme,
                ),
                _buildReminderStatus(
                  '睡眠准备',
                  state.sleepReminder.enabled,
                  theme.infoColor,
                  theme,
                ),
                _buildReminderStatus(
                  '经期提醒',
                  state.periodReminder.enabled,
                  QColors.flameOrange,
                  theme,
                ),
                _buildReminderStatus(
                  '护眼提醒',
                  state.eyeReminder.enabled,
                  theme.successColor,
                  theme,
                ),
                _buildReminderStatus(
                  '喝水追踪',
                  state.waterReminder.enabled,
                  theme.primaryColor,
                  theme,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReminderStatus(
    String title,
    bool enabled,
    Color color,
    QThemeData theme,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(
            enabled ? Icons.check_circle : Icons.cancel,
            color: enabled ? color : theme.textHint,
            size: 20,
          ),
          const SizedBox(width: 8),
          Text(
            title,
            style: QTextStyles.bodyMedium.copyWith(
              color: enabled ? theme.textPrimary : theme.textHint,
            ),
          ),
        ],
      ),
    );
  }

  void _showWeightDialog(BuildContext context, HealthState state) {
    final controller = TextEditingController(
      text: state.currentWeight?.toStringAsFixed(1) ?? '',
    );
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('记录体重'),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            labelText: '体重 (kg)',
            hintText: '输入体重',
            suffixText: 'kg',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              final kg = double.tryParse(controller.text);
              if (kg != null && kg > 0 && kg < 500) {
                state.recordWeight(kg);
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('已记录体重${kg}kg'),
                    duration: const Duration(seconds: 1),
                  ),
                );
              }
            },
            child: const Text('确定'),
          ),
        ],
      ),
    );
  }
}
