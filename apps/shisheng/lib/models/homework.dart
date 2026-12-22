import 'homework_status.dart';

/// 作业（带状态机）
class Homework {
  final String id;
  final String sessionId;
  final String studentId;
  final String content;
  final DateTime dueDate;
  final HomeworkStatus status;
  final DateTime? completedAt;
  final String? teacherFeedback; // 老师批改反馈

  const Homework({
    required this.id,
    required this.sessionId,
    required this.studentId,
    required this.content,
    required this.dueDate,
    this.status = HomeworkStatus.assigned,
    this.completedAt,
    this.teacherFeedback,
  });

  /// 兼容旧数据的 bool completed
  bool get completed => status.isCompleted;

  factory Homework.fromJson(Map<String, dynamic> json) {
    final statusStr = json['status'] as String?;
    final oldCompleted = json['completed'] as bool? ?? false;
    return Homework(
      id: json['id'] as String,
      sessionId: json['sessionId'] as String,
      studentId: json['studentId'] as String,
      content: json['content'] as String,
      dueDate: DateTime.parse(json['dueDate'] as String),
      status: statusStr != null
          ? HomeworkStatus.values.byName(statusStr)
          : (oldCompleted ? HomeworkStatus.graded : HomeworkStatus.assigned),
      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'] as String)
          : null,
      teacherFeedback: json['teacherFeedback'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id, 'sessionId': sessionId, 'studentId': studentId,
    'content': content, 'dueDate': dueDate.toIso8601String(),
    'status': status.name,
    'completedAt': completedAt?.toIso8601String(),
    'teacherFeedback': teacherFeedback,
  };

  Homework copyWith({
    HomeworkStatus? status,
    DateTime? completedAt,
    String? teacherFeedback,
  }) => Homework(
    id: id, sessionId: sessionId, studentId: studentId,
    content: content, dueDate: dueDate,
    status: status ?? this.status,
    completedAt: completedAt ?? this.completedAt,
    teacherFeedback: teacherFeedback ?? this.teacherFeedback,
  );
}
