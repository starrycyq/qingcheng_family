/// 清诚家族统一提醒系统
///
/// 提供完整的提醒功能，包括：
/// - 权限管理：通知、精确闹钟、震动权限
/// - 本地通知：即时、定时、重复通知
/// - 后台调度：后台任务调度和执行
/// - 六大健康提醒：吃药、久坐、睡眠、经期、护眼、饮水
///
/// ## 使用示例
///
/// ```dart
/// import 'package:reminder/reminder.dart';
///
/// // 初始化提醒服务
/// await ReminderService.instance.initialize();
///
/// // 设置吃药提醒
/// await ReminderService.instance.medicineReminder(
///   config: ReminderConfig(
///     type: ReminderType.MEDICINE,
///     hour: 8,
///     minute: 0,
///     repeatType: ReminderRepeatType.DAILY,
///   ),
/// );
///
/// // 设置久坐提醒（每小时）
/// await ReminderService.instance.sitReminder(intervalMinutes: 60);
///
/// // 设置睡眠提醒（晚上10点）
/// await ReminderService.instance.sleepReminder(hour: 22, minute: 0);
///
/// // 设置饮水提醒（每2小时）
/// await ReminderService.instance.waterReminder(intervalMinutes: 120);
///
/// // 设置护眼提醒（每45分钟）
/// await ReminderService.instance.eyeReminder(intervalMinutes: 45);
///
/// // 设置经期提醒
/// await ReminderService.instance.periodReminder(cycleDays: 28);
///
/// // 监听通知点击事件
/// ReminderService.instance.onNotificationClick.listen((payload) {
///   print('通知被点击: $payload');
/// });
///
/// // 取消提醒
/// await ReminderService.instance.cancelReminder(ReminderType.MEDICINE);
///
/// // 检查提醒状态
/// final isEnabled = ReminderService.instance.isReminderEnabled(ReminderType.MEDICINE);
/// ```
library qingcheng_reminder;

// 配置
export 'src/config/permission_config.dart';
export 'src/config/background_task_config.dart';
export 'src/config/reminder_config.dart';

// 数据模型
export 'src/models/reminder_type.dart';
export 'src/models/reminder_config.dart';

// 工具类
export 'src/utils/reminder_utils.dart';

// 权限管理
export 'src/permissions/reminder_permissions.dart';

// 本地通知
export 'src/notifications/local_notifications.dart';

// 后台调度
export 'src/scheduler/background_scheduler.dart';

// 提醒服务
export 'src/service/reminder_service.dart';
