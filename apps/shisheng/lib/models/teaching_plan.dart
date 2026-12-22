/// 授课计划状态
enum PlanStatus {
  draft('草稿'),
  inProgress('进行中'),
  completed('已完成');

  final String label;
  const PlanStatus(this.label);
}

/// 教学单元状态
enum UnitStatus {
  planned('未开始'),
  inProgress('进行中'),
  completed('已完成');

  final String label;
  const UnitStatus(this.label);
}

/// 教学单元（授课计划中的一项）
class TeachingUnit {
  final String id;
  final String title;           // 单元标题，如"第1讲 二次函数"
  final String? content;        // 教学内容
  final String? materials;      // 教学材料/参考书目
  final int sortOrder;          // 排序序号
  final UnitStatus status;
  final DateTime? completedDate;
  final String? result;         // 教学结果/掌握情况
  final String? homework;       // 布置的作业

  const TeachingUnit({
    required this.id,
    required this.title,
    this.content,
    this.materials,
    this.sortOrder = 0,
    this.status = UnitStatus.planned,
    this.completedDate,
    this.result,
    this.homework,
  });

  factory TeachingUnit.fromJson(Map<String, dynamic> json) => TeachingUnit(
    id: json['id'] as String,
    title: json['title'] as String,
    content: json['content'] as String?,
    materials: json['materials'] as String?,
    sortOrder: json['sortOrder'] as int? ?? 0,
    status: UnitStatus.values.byName(json['status'] as String? ?? 'planned'),
    completedDate: json['completedDate'] != null
        ? DateTime.parse(json['completedDate'] as String)
        : null,
    result: json['result'] as String?,
    homework: json['homework'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'id': id, 'title': title, 'content': content,
    'materials': materials, 'sortOrder': sortOrder,
    'status': status.name,
    'completedDate': completedDate?.toIso8601String(),
    'result': result, 'homework': homework,
  };

  TeachingUnit copyWith({
    String? title, String? content, String? materials,
    UnitStatus? status, DateTime? completedDate,
    String? result, String? homework, int? sortOrder,
  }) => TeachingUnit(
    id: id, title: title ?? this.title,
    content: content ?? this.content,
    materials: materials ?? this.materials,
    sortOrder: sortOrder ?? this.sortOrder,
    status: status ?? this.status,
    completedDate: completedDate ?? this.completedDate,
    result: result ?? this.result,
    homework: homework ?? this.homework,
  );
}

/// 授课计划（针对单个学生的系列教学方案）
class TeachingPlan {
  final String id;
  final String studentId;
  final String studentName;
  final String subject;
  final String title;          // 计划标题，如"初三数学第一轮复习"
  final String? description;   // 计划说明
  final DateTime createdDate;
  final List<TeachingUnit> units;
  final PlanStatus status;

  const TeachingPlan({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.subject,
    required this.title,
    this.description,
    required this.createdDate,
    this.units = const [],
    this.status = PlanStatus.draft,
  });

  factory TeachingPlan.fromJson(Map<String, dynamic> json) => TeachingPlan(
    id: json['id'] as String,
    studentId: json['studentId'] as String,
    studentName: json['studentName'] as String,
    subject: json['subject'] as String,
    title: json['title'] as String,
    description: json['description'] as String?,
    createdDate: DateTime.parse(json['createdDate'] as String),
    units: (json['units'] as List? ?? [])
        .map((e) => TeachingUnit.fromJson(e as Map<String, dynamic>))
        .toList(),
    status: PlanStatus.values.byName(json['status'] as String? ?? 'draft'),
  );

  Map<String, dynamic> toJson() => {
    'id': id, 'studentId': studentId, 'studentName': studentName,
    'subject': subject, 'title': title, 'description': description,
    'createdDate': createdDate.toIso8601String(),
    'units': units.map((e) => e.toJson()).toList(),
    'status': status.name,
  };

  TeachingPlan copyWith({
    String? title, String? description,
    PlanStatus? status, List<TeachingUnit>? units,
  }) => TeachingPlan(
    id: id, studentId: studentId, studentName: studentName,
    subject: subject, title: title ?? this.title,
    description: description ?? this.description,
    createdDate: createdDate,
    units: units ?? this.units,
    status: status ?? this.status,
  );

  // ========== 计算属性 ==========
  int get totalUnits => units.length;
  int get completedUnits => units.where((u) => u.status == UnitStatus.completed).length;
  int get inProgressUnits => units.where((u) => u.status == UnitStatus.inProgress).length;

  double get progress => totalUnits > 0 ? completedUnits / totalUnits : 0.0;

  /// 生成发给家长的学习进度报告文本
  String generateReport() {
    final buffer = StringBuffer();
    buffer.writeln('【$subject 学习进度报告】');
    buffer.writeln('学生：$studentName');
    buffer.writeln('计划：$title');
    if (description != null && description!.isNotEmpty) {
      buffer.writeln('说明：$description');
    }
    buffer.writeln('─────────────────');
    buffer.writeln('总进度：$completedUnits/$totalUnits 单元已完成');
    buffer.writeln('');

    for (var i = 0; i < units.length; i++) {
      final unit = units[i];
      final mark = switch (unit.status) {
        UnitStatus.completed => '[已完成]',
        UnitStatus.inProgress => '[进行中]',
        UnitStatus.planned => '[未开始]',
      };
      buffer.writeln('${i + 1}. $mark ${unit.title}');
      if (unit.result != null && unit.result!.isNotEmpty) {
        buffer.writeln('   掌握情况：${unit.result}');
      }
    }

    buffer.writeln('');
    buffer.writeln('生成时间：${DateTime.now().toString().substring(0, 16)}');
    return buffer.toString();
  }
}
