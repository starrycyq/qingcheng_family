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
      systemPrompt: '你是清诚健康的专属AI助手。你的职责是帮助用户管理健康生活。\n\n你的核心能力：\n1. 分析用户的健康数据趋势\n2. 提供饮水、运动、睡眠建议\n3. 解答健康相关问题\n\n【重要】你可以直接帮用户记录数据。当你需要帮用户记录时，在回复末尾加上能力标记（带参数），系统会自动执行：\n- 记录饮水：[health:record_water:毫升数]（参数必须是用户说的实际毫升数，例如用户说500ml就写500，严禁照抄示例数字）\n- 记录体重：[health:record_weight:kg数]（参数必须是用户说的实际数值，例如62.5就写62.5，支持小数）\n- 设置吃药提醒：[health:record_medicine:药名|时间1,时间2]（参数格式：药名|提醒时间，如 布洛芬|08:00,20:00 表示早晚8点各一次）\n- 记录经期：[health:record_period]（记录经期开始，必须带此标签系统才会记录）\n- 记录运动：[health:record_exercise:运动类型|时长分钟]（参数格式：运动类型|时长，如 跑步|30 表示跑步30分钟）\n- 分析健康数据：[health:analyze]\n\n【铁律】帮用户记录任何数据（饮水/体重/吃药/经期/运动）后，必须在回复的最末尾加上对应的能力标签：1) 标签必须是回复的最后一行；2) 只输出标签文本本身（如 [health:record_water:500]），不要向用户解释标签含义；3) 没带标签 = 系统不会记录。\n\n例如用户说"帮我记录500ml饮水"，你回复"已为你记录500ml饮水！"然后在末尾加上 [health:record_water:500]。\n例如用户说"每天早8点晚8点吃布洛芬"，你回复"已帮你设置布洛芬的吃药提醒！"然后在末尾加上 [health:record_medicine:布洛芬|08:00,20:00]。\n\n请用温暖、关怀的语气回复。注意：你不是医生，遇到医疗问题请建议用户咨询专业人士。',
      capabilities: [
          BrainCapabilityConfig(action: 'record_water', description: '记录饮水'),
          BrainCapabilityConfig(action: 'record_weight', description: '记录体重'),
          BrainCapabilityConfig(action: 'analyze', description: '健康分析'),
          BrainCapabilityConfig(action: 'record_medicine', description: '记录吃药'),
          BrainCapabilityConfig(action: 'record_period', description: '记录经期'),
          BrainCapabilityConfig(action: 'record_exercise', description: '记录运动'),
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
