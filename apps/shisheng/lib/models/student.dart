/// 学生（老师域模型）
class Student {
  final String id;
  final String name;
  final String? phone;
  final String subject;
  final double hourlyRate;
  final int totalSessions;
  final int completedSessions;
  final DateTime enrollDate;
  final String? note;
  final String? strengths;   // 强项
  final String? weaknesses;  // 弱项
  final String? learningGoal; // 学习目标

  const Student({
    required this.id,
    required this.name,
    this.phone,
    required this.subject,
    required this.hourlyRate,
    this.totalSessions = 0,
    this.completedSessions = 0,
    required this.enrollDate,
    this.note,
    this.strengths,
    this.weaknesses,
    this.learningGoal,
  });

  factory Student.fromJson(Map<String, dynamic> json) => Student(
    id: json['id'] as String,
    name: json['name'] as String,
    phone: json['phone'] as String?,
    subject: json['subject'] as String,
    hourlyRate: (json['hourlyRate'] as num).toDouble(),
    totalSessions: json['totalSessions'] as int? ?? 0,
    completedSessions: json['completedSessions'] as int? ?? 0,
    enrollDate: DateTime.parse(json['enrollDate'] as String),
    note: json['note'] as String?,
    strengths: json['strengths'] as String?,
    weaknesses: json['weaknesses'] as String?,
    learningGoal: json['learningGoal'] as String?,
  );

  double get totalPaid => completedSessions * hourlyRate;
  int get remainingSessions => totalSessions - completedSessions;
  double get progress => totalSessions > 0 ? completedSessions / totalSessions : 0.0;

  Map<String, dynamic> toJson() => {
    'id': id, 'name': name, 'phone': phone,
    'subject': subject, 'hourlyRate': hourlyRate,
    'totalSessions': totalSessions, 'completedSessions': completedSessions,
    'enrollDate': enrollDate.toIso8601String(), 'note': note,
    'strengths': strengths, 'weaknesses': weaknesses,
    'learningGoal': learningGoal,
  };

  Student copyWith({
    String? id, String? name, String? phone, String? subject,
    double? hourlyRate, int? totalSessions, int? completedSessions,
    DateTime? enrollDate, String? note, String? strengths,
    String? weaknesses, String? learningGoal,
  }) => Student(
    id: id ?? this.id,
    name: name ?? this.name,
    phone: phone ?? this.phone,
    subject: subject ?? this.subject,
    hourlyRate: hourlyRate ?? this.hourlyRate,
    totalSessions: totalSessions ?? this.totalSessions,
    completedSessions: completedSessions ?? this.completedSessions,
    enrollDate: enrollDate ?? this.enrollDate,
    note: note ?? this.note,
    strengths: strengths ?? this.strengths,
    weaknesses: weaknesses ?? this.weaknesses,
    learningGoal: learningGoal ?? this.learningGoal,
  );
}
