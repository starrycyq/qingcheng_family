import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import 'package:capability/capability.dart';
import 'package:storage/storage.dart';
import 'package:ipc/ipc.dart';
import 'package:logging/logging.dart';
import 'utils/calendar_theme.dart';
import 'state/calendar_state.dart';
import 'screens/calendar_view_screen.dart';

final _logger = Logger('CalendarApp');

CalendarState? _globalCalendarState;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await QingChengStorage.instance.init();
  QingChengStorage.instance.setCurrentAppId('com.qingcheng.calendar');

  CapabilityRegistry.instance.register(CalendarQueryCapability());
  CapabilityRegistry.instance.register(CalendarAddCapability());

  try {
    final discovery = IpcDiscovery(appId: 'calendar', packageName: 'com.qingcheng.calendar');
    await discovery.register(
      FamilyAppInfo(
        appId: 'calendar',
        packageName: 'com.qingcheng.calendar',
        version: '1.0.0',
        displayName: '清诚日历',
        capabilities: [
          const AppCapability(method: 'list', description: '查询日程'),
          const AppCapability(method: 'schedule', description: '添加日程'),
        ],
      ),
    );
  } catch (e) {
    debugPrint('[calendar] 注册到家族生态失败: $e');
    // 注册失败不影响应用独立运行
  }

  final calendarState = CalendarState();
  await calendarState.init();
  _globalCalendarState = calendarState;

    // 启动 IPC 服务端，把进程内能力桥接为跨进程能力
  final ipcServer = IpcServer(appId: 'calendar', packageName: 'com.qingcheng.calendar');
  ipcServer.registerCapabilityHandlers(CapabilityRegistry.instance);
  await ipcServer.start();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => QThemeProvider(customTheme: CalendarTheme.sprout),
        ),
        ChangeNotifierProvider.value(value: calendarState),
      ],
      child: const QingChengCalendarApp(),
    ),
  );
}

class QingChengCalendarApp extends StatelessWidget {
  const QingChengCalendarApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<QThemeProvider>();
    return MaterialApp(
      title: '清诚日历',
      debugShowCheckedModeBanner: false,
      locale: const Locale('zh', 'CN'),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('zh', 'CN'), Locale('en', 'US')],
      theme: themeProvider.materialTheme,
      home: const CalendarViewScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      context.read<CalendarState>().checkForUpdates();
    }
  }

  @override
  Widget build(BuildContext context) {
    return const CalendarViewScreen();
  }
}

class CalendarQueryCapability extends CapabilityHandler {
  @override
  String get app => 'calendar';
  @override
  CapabilityIdentifier get identifier => CapabilityIdentifier(
    app: 'calendar',
    action: 'list',
    description: '查看日程',
  );
  @override
  String get description => '查询日程';
  @override
  Future<CapabilityResult> handle(Map<String, dynamic> params) async {
    try {
      final state = _globalCalendarState;
      if (state == null) {
        return CapabilityResult.error('Calendar state not initialized');
      }

      // rawParam 即查询日期（可空——不传查全部）
      final dateStr = params['rawParam'] as String?;
      DateTime? targetDate;
      if (dateStr != null && dateStr.trim().isNotEmpty) {
        try {
          targetDate = DateTime.parse(dateStr.trim());
        } catch (e) {
          return CapabilityResult.error('Invalid date format: $dateStr');
        }
      }

      List<CalendarEvent> events;
      if (targetDate != null) {
        final td = targetDate;
        events = state.events
            .where(
              (e) =>
                  e.startTime.year == td.year &&
                  e.startTime.month == td.month &&
                  e.startTime.day == td.day,
            )
            .toList();
      } else {
        events = state.events;
      }

      return CapabilityResult.success({
        'count': events.length,
        'events': events.map((e) => e.toJson()).toList(),
      });
    } catch (e, stackTrace) {
      _logger.severe('Calendar query failed', e, stackTrace);
      return CapabilityResult.error('Query failed: $e');
    }
  }
}

class CalendarAddCapability extends CapabilityHandler {
  @override
  String get app => 'calendar';
  @override
  CapabilityIdentifier get identifier => CapabilityIdentifier(
    app: 'calendar',
    action: 'schedule',
    description: '添加日程',
  );
  @override
  String get description => '添加日程';
  @override
  Future<CapabilityResult> handle(Map<String, dynamic> params) async {
    try {
      final state = _globalCalendarState;
      if (state == null) {
        return CapabilityResult.error('Calendar state not initialized');
      }

      // rawParam 格式：标题|日期|时间|描述（如 开会|2026-01-01|14:00|项目讨论）
      // 日期/时间/描述可省略（省略则用当前时间、全天）
      final raw = params['rawParam'] as String? ?? '';
      if (raw.trim().isEmpty) {
        return const CapabilityResult.error('缺少日程参数（格式：标题|日期|时间|描述）');
      }
      final parts = raw.split('|').map((p) => p.trim()).toList();
      final title = parts.isNotEmpty ? parts[0] : '';
      final dateStr = parts.length > 1 ? parts[1] : null;
      final timeStr = parts.length > 2 ? parts[2] : null;
      final description = parts.length > 3 ? parts.sublist(3).join('|') : null;
      final isAllDay = timeStr == null || timeStr.isEmpty;

      if (title.isEmpty) {
        return const CapabilityResult.error('缺少日程标题');
      }

      DateTime eventDate;
      if (dateStr != null && dateStr.isNotEmpty) {
        try {
          eventDate = DateTime.parse(dateStr);
        } catch (e) {
          return CapabilityResult.error('Invalid date format: $dateStr');
        }
      } else {
        eventDate = DateTime.now();
      }

      int hour = eventDate.hour;
      int minute = eventDate.minute;
      if (!isAllDay && timeStr != null && timeStr.isNotEmpty) {
          try {
            final tp = timeStr.split(':');
            hour = int.parse(tp[0]);
            minute = int.parse(tp[1]);
          } catch (e) {
            return CapabilityResult.error('Invalid time format: $timeStr');
          }
        }

      final event = CalendarEvent(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: title.trim(),
        description: description?.trim(),
        startTime: DateTime(
          eventDate.year,
          eventDate.month,
          eventDate.day,
          hour,
          minute,
        ),
        isAllDay: isAllDay,
      );

      await state.addEvent(event);

      return CapabilityResult.success({
        'id': event.id,
        'title': event.title,
        'startTime': event.startTime.toIso8601String(),
        'message': '日程已添加',
      });
    } catch (e, stackTrace) {
      _logger.severe('Calendar add failed', e, stackTrace);
      return CapabilityResult.error('Add failed: $e');
    }
  }
}
