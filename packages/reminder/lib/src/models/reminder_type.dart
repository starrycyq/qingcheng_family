/// 提醒类型枚举
///
/// 定义六大健康提醒类型
enum ReminderType {
  /// 吃药提醒
  MEDICINE(
    id: 'medicine',
    displayName: '吃药提醒',
    description: '按时服药提醒，帮助您养成规律用药习惯',
    defaultTitle: '吃药时间到了',
    defaultBody: '请按时服药，保持健康',
    icon: 'pill',
  ),

  /// 久坐提醒
  SIT(
    id: 'sit',
    displayName: '久坐提醒',
    description: '定时起身活动，避免长时间久坐',
    defaultTitle: '该活动一下了',
    defaultBody: '您已经坐了很久了，起来活动一下吧',
    icon: 'chair',
  ),

  /// 睡眠提醒
  SLEEP(
    id: 'sleep',
    displayName: '睡眠提醒',
    description: '按时作息，保持良好的睡眠习惯',
    defaultTitle: '该休息了',
    defaultBody: '现在是休息时间，早点睡吧',
    icon: 'moon',
  ),

  /// 经期提醒
  PERIOD(
    id: 'period',
    displayName: '经期提醒',
    description: '经期周期追踪和提醒',
    defaultTitle: '经期提醒',
    defaultBody: '您的经期即将到来，请注意身体',
    icon: 'calendar_heart',
  ),

  /// 护眼提醒
  EYE(
    id: 'eye',
    displayName: '护眼提醒',
    description: '定时休息眼睛，保护视力',
    defaultTitle: '让眼睛休息一下',
    defaultBody: '您已经用眼较长时间了，休息一下吧',
    icon: 'eye',
  ),

  /// 饮水提醒
  WATER(
    id: 'water',
    displayName: '饮水提醒',
    description: '定时饮水提醒，保持身体水分充足',
    defaultTitle: '该喝水了',
    defaultBody: '记得补充水分，保持健康',
    icon: 'water_drop',
  );

  /// 提醒类型唯一标识符
  final String id;

  /// 显示名称
  final String displayName;

  /// 描述
  final String description;

  /// 默认通知标题
  final String defaultTitle;

  /// 默认通知内容
  final String defaultBody;

  /// 图标名称
  final String icon;

  const ReminderType({
    required this.id,
    required this.displayName,
    required this.description,
    required this.defaultTitle,
    required this.defaultBody,
    required this.icon,
  });

  /// 从ID获取提醒类型
  static ReminderType? fromId(String id) {
    for (final type in ReminderType.values) {
      if (type.id == id) {
        return type;
      }
    }
    return null;
  }

  /// 从索引获取提醒类型
  static ReminderType? fromIndex(int index) {
    if (index < 0 || index >= ReminderType.values.length) {
      return null;
    }
    return ReminderType.values[index];
  }
}

/// 提醒重复类型
enum ReminderRepeatType {
  /// 不重复
  NONE,

  /// 每天
  DAILY,

  /// 每周
  WEEKLY,

  /// 每月
  MONTHLY,

  /// 自定义间隔（分钟）
  CUSTOM_INTERVAL,
}

/// 提醒优先级
enum ReminderPriority {
  /// 低优先级
  LOW,

  /// 默认优先级
  DEFAULT,

  /// 高优先级
  HIGH,

  /// 最高优先级
  MAX,
}