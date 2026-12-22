/// 周复排课模板（每周固定时间）
class RecurringSchedule {
  final String id;
  final String studentId;
  final String studentName;
  final String subject;
  final int weekday;       // 1=周一 ... 7=周日
  final int startHour;     // 开始小时
  final int startMinute;   // 开始分钟
  final int durationMinutes;
  final DateTime effectiveFrom;   // 生效日期
  final DateTime? effectiveUntil;  // 结束日期（null=长期）
  final bool isActive;
  final String? note;

  const RecurringSchedule({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.subject,
    required this.weekday,
    required this.startHour,
    required this.startMinute,
    this.durationMinutes = 60,
    required this.effectiveFrom,
    this.effectiveUntil,
    this.isActive = true,
    this.note,
  });

  factory RecurringSchedule.fromJson(Map<String, dynamic> json) => RecurringSchedule(
    id: json['id'] as String,
    studentId: json['studentId'] as String,
    studentName: json['studentName'] as String,
    subject: json['subject'] as String,
    weekday: json['weekday'] as int,
    startHour: json['startHour'] as int,
    startMinute: json['startMinute'] as int,
    durationMinutes: json['durationMinutes'] as int? ?? 60,
    effectiveFrom: DateTime.parse(json['effectiveFrom'] as String),
    effectiveUntil: json['effectiveUntil'] != null
        ? DateTime.parse(json['effectiveUntil'] as String)
        : null,
    isActive: json['isActive'] as bool? ?? true,
    note: json['note'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'id': id, 'studentId': studentId, 'studentName': studentName,
    'subject': subject, 'weekday': weekday,
    'startHour': startHour, 'startMinute': startMinute,
    'durationMinutes': durationMinutes,
    'effectiveFrom': effectiveFrom.toIso8601String(),
    'effectiveUntil': effectiveUntil?.toIso8601String(),
    'isActive': isActive, 'note': note,
  };

  RecurringSchedule copyWith({
    bool? isActive,
    DateTime? effectiveUntil,
    String? note,
    int? durationMinutes,
  }) => RecurringSchedule(
    id: id, studentId: studentId, studentName: studentName,
    subject: subject, weekday: weekday,
    startHour: startHour, startMinute: startMinute,
    durationMinutes: durationMinutes ?? this.durationMinutes,
    effectiveFrom: effectiveFrom,
    effectiveUntil: effectiveUntil ?? this.effectiveUntil,
    isActive: isActive ?? this.isActive,
    note: note ?? this.note,
  );

  /// 周几中文标签
  static const weekdayLabels = ['', '周一', '周二', '周三', '周四', '周五', '周六', '周日'];
  String get weekdayLabel => weekdayLabels[weekday];

  /// 时间显示
  String get timeLabel =>
      '$startHour:${startMinute.toString().padLeft(2, '0')}';

  /// 生成指定日期范围内的 Schedule 实例
  /// 返回该模板在 [from, to] 范围内每个匹配 weekday 的 DateTime
  List<DateTime> generateDates(DateTime from, DateTime to, {int weeksAhead = 8}) {
    final dates = <DateTime>[];
    final effectiveStart = effectiveFrom.isAfter(from) ? effectiveFrom : from;
    final effectiveEnd = effectiveUntil != null && effectiveUntil!.isBefore(to)
        ? effectiveUntil!
        : to;

    // 从 effectiveStart 开始找第一个匹配 weekday 的日期
    var cursor = DateTime(effectiveStart.year, effectiveStart.month, effectiveStart.day);
    // 如果 effectiveStart 的 weekday 不匹配，向后找
    while (cursor.weekday != weekday && cursor.isBefore(effectiveEnd)) {
      cursor = cursor.add(const Duration(days: 1));
    }

    // 每周生成一个
    while (cursor.isBefore(effectiveEnd) && dates.length < weeksAhead) {
      if (!cursor.isBefore(effectiveStart)) {
        dates.add(DateTime(
          cursor.year, cursor.month, cursor.day,
          startHour, startMinute,
        ));
      }
      cursor = cursor.add(const Duration(days: 7));
    }

    return dates;
  }
}
