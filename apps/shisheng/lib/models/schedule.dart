/// 排课状态
enum ScheduleStatus {
  planned('待上课'),
  completed('已完成'),
  cancelled('已取消');

  final String label;
  const ScheduleStatus(this.label);

  bool get isPlanned => this == planned;
  bool get isCompleted => this == completed;
}

/// 排课（计划中的课程，与授课记录 Session 分离）
class Schedule {
  final String id;
  final String studentId;
  final String studentName;
  final String subject;
  final DateTime startTime;
  final int durationMinutes;
  final ScheduleStatus status;
  final String? sessionId;    // 完成后关联的授课记录 ID
  final String? note;
  final String? recurringId;  // 关联的周复模板 ID（null=单次排课）
  final DateTime? originalDate; // 模板生成的原始日期（调整时间后仍保留，防止重新生成覆盖）

  const Schedule({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.subject,
    required this.startTime,
    this.durationMinutes = 60,
    this.status = ScheduleStatus.planned,
    this.sessionId,
    this.note,
    this.recurringId,
    this.originalDate,
  });

  factory Schedule.fromJson(Map<String, dynamic> json) => Schedule(
    id: json['id'] as String,
    studentId: json['studentId'] as String,
    studentName: json['studentName'] as String,
    subject: json['subject'] as String,
    startTime: DateTime.parse(json['startTime'] as String),
    durationMinutes: json['durationMinutes'] as int? ?? 60,
    status: ScheduleStatus.values.byName(json['status'] as String? ?? 'planned'),
    sessionId: json['sessionId'] as String?,
    note: json['note'] as String?,
    recurringId: json['recurringId'] as String?,
    originalDate: json['originalDate'] != null
        ? DateTime.parse(json['originalDate'] as String)
        : null,
  );

  Map<String, dynamic> toJson() => {
    'id': id, 'studentId': studentId, 'studentName': studentName,
    'subject': subject, 'startTime': startTime.toIso8601String(),
    'durationMinutes': durationMinutes, 'status': status.name,
    'sessionId': sessionId, 'note': note, 'recurringId': recurringId,
    'originalDate': originalDate?.toIso8601String(),
  };

  Schedule copyWith({
    ScheduleStatus? status,
    String? sessionId,
    String? note,
    DateTime? startTime,
    int? durationMinutes,
    DateTime? originalDate,
  }) => Schedule(
    id: id, studentId: studentId, studentName: studentName,
    subject: subject, startTime: startTime ?? this.startTime,
    durationMinutes: durationMinutes ?? this.durationMinutes,
    status: status ?? this.status,
    sessionId: sessionId ?? this.sessionId,
    note: note ?? this.note,
    recurringId: recurringId,
    originalDate: originalDate ?? this.originalDate,
  );

  /// 结束时间
  DateTime get endTime => startTime.add(Duration(minutes: durationMinutes));

  /// 是否今天
  bool get isToday {
    final now = DateTime.now();
    return startTime.year == now.year &&
        startTime.month == now.month &&
        startTime.day == now.day;
  }

  /// 是否已过
  bool get isPast => startTime.isBefore(DateTime.now());

  /// 是否由周复模板生成
  bool get isRecurring => recurringId != null;

  /// 是否已被手动调整（原始日期与开始时间不一致）
  bool get isAdjusted => originalDate != null &&
      (originalDate!.year != startTime.year ||
       originalDate!.month != startTime.month ||
       originalDate!.day != startTime.day ||
       originalDate!.hour != startTime.hour ||
       originalDate!.minute != startTime.minute);
}
