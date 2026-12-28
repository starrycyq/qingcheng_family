import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:brain_core/brain_core.dart';
import '../state/health_state.dart';
import '../main.dart';

/// 健康AI大脑面板
class HealthBrainPage extends StatefulWidget {
  const HealthBrainPage({super.key});

  @override
  State<HealthBrainPage> createState() => _HealthBrainPageState();
}

class _HealthBrainPageState extends State<HealthBrainPage> {
  late final BrainPageController<HealthState> _controller;

  @override
  void initState() {
    super.initState();
    _controller = BrainPageController<HealthState>(this);
    _controller.configure(const BrainConfig(
      appId: 'health',
      packageName: 'com.qingcheng.health',
      displayName: '清诚健康',
      systemPrompt: '',
      capabilities: [
          BrainCapabilityConfig(action: 'record_water', description: '记录饮水'),
          BrainCapabilityConfig(action: 'record_weight', description: '记录体重'),
          BrainCapabilityConfig(action: 'analyze', description: '健康分析'),
          BrainCapabilityConfig(action: 'record_medicine', description: '记录吃药'),
          BrainCapabilityConfig(action: 'record_period', description: '记录经期'),
        ],
      suggestedActions: [
        '帮我记录250ml饮水',
        '今天喝水情况如何',
        '帮我记录体重65kg',
        '吃药提醒有哪些',
        '经期什么时候来',
      ],
      chatPlaceholder: '问健康助手...',
    ));
    _controller.setAppState(context.read<HealthState>());
    _controller.buildContext = (state) {
      final now = DateTime.now();
      return {
        'current_date': '${now.year}年${now.month}月${now.day}日',
        'current_time':
            '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}',
        'weekday': '星期${['一', '二', '三', '四', '五', '六', '日'][now.weekday - 1]}',
        'today_water_ml': state.todayWater,
        'water_goal_ml': state.waterGoal,
        'water_progress': '${(state.waterProgress * 100).toInt()}%',
        'water_records_today': state.waterRecords.length,
        if (state.currentWeight != null) 'current_weight_kg': state.currentWeight,
        'medicine_reminders_count': state.medicineReminders.length,
        'sit_reminder_enabled': state.sitReminder.enabled,
        'sleep_reminder_enabled': state.sleepReminder.enabled,
        'eye_reminder_enabled': state.eyeReminder.enabled,
        if (state.periodReminder.lastDate.isNotEmpty)
          'next_period': state.periodReminder.predictNextPeriod(),
      };
    };
    _controller.registerCapabilities = (state) => [
      HealthWaterCapability(state),
      HealthWeightCapability(state),
      HealthAnalyzeCapability(state),
      HealthMedicineCapability(state),
      HealthPeriodCapability(state),
    ];
    _controller.init();
  }

  @override
  Widget build(BuildContext context) {
    return _controller.buildBrainPage(context);
  }
}
