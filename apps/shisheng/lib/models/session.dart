/// 课程记录（授课记录，实际上完课后生成）
class Session {
  final String id;
  final String studentId;
  final String studentName;
  final String subject;
  final DateTime date;
  final int durationMinutes;
  final double amount;
  final String? content;
  final String? homework;
  final String? feedback;    // 学生反馈
  final String? nextPlan;    // 下节课计划

  const Session({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.subject,
    required this.date,
    this.durationMinutes = 60,
    required this.amount,
    this.content,
    this.homework,
    this.feedback,
    this.nextPlan,
  });

  factory Session.fromJson(Map<String, dynamic> json) => Session(
    id: json['id'] as String,
    studentId: json['studentId'] as String,
    studentName: json['studentName'] as String,
    subject: json['subject'] as String,
    date: DateTime.parse(json['date'] as String),
    durationMinutes: json['durationMinutes'] as int? ?? 60,
    amount: (json['amount'] as num).toDouble(),
    content: json['content'] as String?,
    homework: json['homework'] as String?,
    feedback: json['feedback'] as String?,
    nextPlan: json['nextPlan'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'id': id, 'studentId': studentId, 'studentName': studentName,
    'subject': subject, 'date': date.toIso8601String(),
    'durationMinutes': durationMinutes, 'amount': amount,
    'content': content, 'homework': homework,
    'feedback': feedback, 'nextPlan': nextPlan,
  };

  Session copyWith({
    String? id, String? studentId, String? studentName, String? subject,
    DateTime? date, int? durationMinutes, double? amount,
    String? content, String? homework, String? feedback, String? nextPlan,
  }) => Session(
    id: id ?? this.id,
    studentId: studentId ?? this.studentId,
    studentName: studentName ?? this.studentName,
    subject: subject ?? this.subject,
    date: date ?? this.date,
    durationMinutes: durationMinutes ?? this.durationMinutes,
    amount: amount ?? this.amount,
    content: content ?? this.content,
    homework: homework ?? this.homework,
    feedback: feedback ?? this.feedback,
    nextPlan: nextPlan ?? this.nextPlan,
  );
}
