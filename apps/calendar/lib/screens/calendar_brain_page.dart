import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import 'package:capability/capability.dart';
import 'package:ipc/ipc.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import '../state/calendar_state.dart';
import '../utils/lunar_calendar.dart';

/// 日历AI大脑面板 - 通过IPC调用清诚大脑
class CalendarBrainPage extends StatefulWidget {
  const CalendarBrainPage({super.key, this.onClose});

  final VoidCallback? onClose;

  @override
  State<CalendarBrainPage> createState() => _CalendarBrainPageState();
}

class _CalendarBrainPageState extends State<CalendarBrainPage> {
  final List<QBrainChatMessage> _messages = [];
  bool _isThinking = false;
  late final IpcClient _ipcClient;

  @override
  void initState() {
    super.initState();
    _ipcClient = IpcClient(appId: 'calendar');
  }

  List<QBrainCapability> get _capabilities {
    final handlers = CapabilityRegistry.instance.getByApp('calendar');
    final caps = <QBrainCapability>[];

    const iconMap = <String, IconData>{
      'list': PhosphorIconsFill.calendarCheck,
      'schedule': PhosphorIconsFill.plusCircle,
    };

    for (final handler in handlers) {
      caps.add(
        QBrainCapability(
          name: handler.description,
          description: handler.identifier.description,
          icon: iconMap[handler.identifier.action],
        ),
      );
    }

    caps.addAll([
      QBrainCapability(
        name: '假期查询',
        description: '查看最近节假日',
        icon: PhosphorIconsFill.airplane,
      ),
      QBrainCapability(
        name: '农历查询',
        description: '查农历日期和节日',
        icon: PhosphorIconsFill.moon,
      ),
    ]);

    return caps;
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<CalendarState>();

    return QBrainPage(
      appTitle: '清诚日历',
      onClose: () => widget.onClose?.call(),
      capabilities: _capabilities,
      chatMessages: _messages,
      onSendMessage: (msg) => _handleMessage(msg, state),
      suggestedActions: const [
        '今天有什么日程？',
        '下一个假期是什么时候？',
        '帮我添加明天下午3点的会议',
        '今天农历几号？',
      ],
      chatPlaceholder: '问日历助手...',
      isThinking: _isThinking,
    );
  }

  Future<String> _handleMessage(String msg, CalendarState state) async {
    final userMsg = QBrainChatMessage(content: msg, isUser: true);
    setState(() {
      _messages.add(userMsg);
      _isThinking = true;
    });

    String response;

    try {
      final ipcResponse = await _ipcClient.call(
        'brain',
        'ask',
        params: {
          'question': msg,
          'app_id': 'com.qingcheng.calendar',
          'context': _buildCalendarContext(state),
        },
        timeout: const Duration(seconds: 30),
      );

      if (ipcResponse.success && ipcResponse.data is Map) {
        response = ipcResponse.data['answer'] as String? ?? 'AI大脑返回了空结果';
      } else {
        response = ipcResponse.error ?? 'AI大脑调用失败，请确保已配置API Key。';
      }
    } catch (e) {
      // IPC失败，使用本地降级
      response = await _generateLocalResponse(msg, state);
    }

    setState(() {
      _isThinking = false;
      _messages.add(QBrainChatMessage(content: response, isUser: false));
    });

    return response;
  }

  Map<String, dynamic> _buildCalendarContext(CalendarState state) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final todayEvents = state.events
        .where((e) => e.matchesDate(today))
        .toList();

    return {
      'today': today.toIso8601String(),
      'today_events': todayEvents
          .map(
            (e) => {
              'title': e.title,
              'time': e.isAllDay
                  ? '全天'
                  : '${e.startTime.hour}:${e.startTime.minute.toString().padLeft(2, '0')}',
              'description': e.description ?? '',
            },
          )
          .toList(),
      'total_events': state.events.length,
      'lunar_date':
          '${LunarCalendar.getLunarMonth(now)}${LunarCalendar.getLunarDay(now)}',
    };
  }

  Future<String> _generateLocalResponse(String msg, CalendarState state) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final now = DateTime.now();

    if (msg.contains('今天') && (msg.contains('日程') || msg.contains('安排'))) {
      return _formatTodayEvents(state, now);
    }
    if (msg.contains('本周') || msg.contains('这周')) {
      return _formatWeekEvents(state, now);
    }
    if (msg.contains('假期') || msg.contains('节假日') || msg.contains('放假')) {
      return _findNextHoliday(now);
    }
    if (msg.contains('添加') || msg.contains('创建') || msg.contains('新建')) {
      return '请告诉我日程的详细信息，比如：\n- 标题\n- 日期和时间\n- 是否全天\n\n例如："帮我添加明天下午3点的会议"';
    }
    if (msg.contains('长期') || msg.contains('每年') || msg.contains('重复')) {
      return _formatRecurringEvents(state);
    }
    if (msg.contains('农历') || msg.contains('阴历') || msg.contains('初几')) {
      final lunarDay = LunarCalendar.getLunarDay(now);
      final lunarMonth = LunarCalendar.getLunarMonth(now);
      final holiday = LunarCalendar.getHoliday(now);
      var result = '今天是农历$lunarMonth$lunarDay';
      if (holiday != null) result += '，$holiday';
      return result;
    }

    return 'AI大脑暂不可用，本地助手可以帮你查看日程、查询假期、农历信息。请问需要什么帮助？';
  }

  String _formatTodayEvents(CalendarState state, DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    final events = state.events.where((e) => e.matchesDate(today)).toList();
    if (events.isEmpty) return '今天没有日程安排，轻松一天！';
    final lines = <String>['今天有${events.length}项日程：'];
    for (final e in events) {
      final time = e.isAllDay
          ? '全天'
          : '${e.startTime.hour}:${e.startTime.minute.toString().padLeft(2, '0')}';
      lines.add('- ${e.title} ($time)');
    }
    return lines.join('\n');
  }

  String _formatWeekEvents(CalendarState state, DateTime now) {
    final weekStart = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(Duration(days: now.weekday - 1));
    final weekEnd = weekStart.add(const Duration(days: 7));
    final events = state.events.where((e) {
      final d = DateTime(e.startTime.year, e.startTime.month, e.startTime.day);
      return !d.isBefore(weekStart) && d.isBefore(weekEnd);
    }).toList();
    if (events.isEmpty) return '本周没有日程安排。';
    final lines = <String>['本周有${events.length}项日程：'];
    for (final e in events) {
      final time = e.isAllDay
          ? '全天'
          : '${e.startTime.hour}:${e.startTime.minute.toString().padLeft(2, '0')}';
      lines.add('- ${e.startTime.month}/${e.startTime.day} ${e.title} ($time)');
    }
    return lines.join('\n');
  }

  String _findNextHoliday(DateTime now) {
    for (int i = 0; i < 365; i++) {
      final d = now.add(Duration(days: i + 1));
      final holiday = LunarCalendar.getHoliday(d);
      if (holiday != null) {
        final diff = d.difference(now).inDays;
        return '下一个假期是${d.month}月${d.day}日的$holiday，还有$diff天';
      }
    }
    return '未找到近期假期信息。';
  }

  String _formatRecurringEvents(CalendarState state) {
    final events = state.recurringEvents;
    if (events.isEmpty) return '还没有设置长期日程。长期日程每年重复，适合生日、纪念日等。';
    final lines = <String>['共有${events.length}个长期日程：'];
    for (final e in events) {
      lines.add('- ${e.startTime.month}/${e.startTime.day} ${e.title}');
    }
    return lines.join('\n');
  }
}
