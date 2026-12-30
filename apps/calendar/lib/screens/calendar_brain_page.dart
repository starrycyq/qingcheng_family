import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:brain_core/brain_core.dart';
import '../state/calendar_state.dart';
import '../utils/lunar_calendar.dart';
import '../main.dart';

/// 日历AI大脑面板
class CalendarBrainPage extends StatefulWidget {
  const CalendarBrainPage({super.key});

  @override
  State<CalendarBrainPage> createState() => _CalendarBrainPageState();
}

class _CalendarBrainPageState extends State<CalendarBrainPage> {
  late final BrainPageController<CalendarState> _controller;

  @override
  void initState() {
    super.initState();
    _controller = BrainPageController<CalendarState>(this);
    _controller.configure(const BrainConfig(
      appId: 'calendar',
      packageName: 'com.qingcheng.calendar',
      displayName: '清诚日历',
      systemPrompt: '你是清诚日历的专属AI助手。你的职责是帮助用户高效管理时间。\n\n你的核心能力：\n1. 帮助规划和优化日程\n2. 设置智能提醒\n3. 分析时间使用效率\n4. 提供时间管理建议\n\n请用高效、有条理的语气回复。帮助用户更好地掌控时间。',
      profileKey: 'calendar_brain_profile',
      capabilities: [
        BrainCapabilityConfig(action: 'list', description: '查询日程', paramHint: '日期（如 2026-01-01，不传查全部）'),
        BrainCapabilityConfig(action: 'schedule', description: '添加日程', paramHint: '标题|日期|时间|描述（如 开会|2026-01-01|14:00|项目讨论）'),
      ],
      suggestedActions: [
        '今天有什么日程？',
        '下一个假期是什么时候？',
        '帮我添加明天下午3点的会议',
        '今天农历几号？',
      ],
      chatPlaceholder: '问日历助手...',
    ));
    _controller.setAppState(context.read<CalendarState>());
    _controller.buildContext = (state) {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final todayEvents = state.events.where((e) => e.matchesDate(today)).toList();
      return {
        'today': today.toIso8601String(),
        'today_events': todayEvents
            .map((e) => {
                  'title': e.title,
                  'time': e.isAllDay
                      ? '全天'
                      : '${e.startTime.hour}:${e.startTime.minute.toString().padLeft(2, '0')}',
                  'description': e.description ?? '',
                })
            .toList(),
        'total_events': state.events.length,
        'lunar_date':
            '${LunarCalendar.getLunarMonth(now)}${LunarCalendar.getLunarDay(now)}',
      };
    };
    _controller.registerCapabilities = (state) => [
          CalendarQueryCapability(),
          CalendarAddCapability(),
        ];
    _controller.init();
  }

  @override
  Widget build(BuildContext context) {
    return _controller.buildBrainPage(context);
  }
}
