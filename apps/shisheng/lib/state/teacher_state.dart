import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:storage/storage.dart';
import 'package:uuid/uuid.dart';
import '../models/models.dart';

/// 老师域状态（学生管理、排课、授课记录、作业布置与批改、科目、设置）
class TeacherState extends ChangeNotifier {
  TeacherState();

  // ========== 学生 ==========
  List<Student> _students = [];
  List<Student> get students => List.unmodifiable(_students);

  // ========== 授课记录 ==========
  List<Session> _sessions = [];
  List<Session> get sessions => List.unmodifiable(_sessions);

  // ========== 排课 ==========
  List<Schedule> _schedules = [];
  List<Schedule> get schedules => List.unmodifiable(_schedules);

  // ========== 周复排课模板 ==========
  List<RecurringSchedule> _recurringSchedules = [];
  List<RecurringSchedule> get recurringSchedules => List.unmodifiable(_recurringSchedules);

  // ========== 授课计划 ==========
  List<TeachingPlan> _teachingPlans = [];
  List<TeachingPlan> get teachingPlans => List.unmodifiable(_teachingPlans);

  // ========== 作业 ==========
  List<Homework> _homeworks = [];
  List<Homework> get homeworks => List.unmodifiable(_homeworks);

  // ========== 科目 ==========
  List<String> _subjects = [];
  List<String> get subjects => List.unmodifiable(_subjects);

  // ========== 设置 ==========
  double _defaultHourlyRate = 100;
  double get defaultHourlyRate => _defaultHourlyRate;

  bool _reminderEnabled = true;
  bool get reminderEnabled => _reminderEnabled;

  int _reminderMinutes = 30;
  int get reminderMinutes => _reminderMinutes;

  // ========== 计算属性 ==========
  double get monthIncome {
    final now = DateTime.now();
    return _sessions
        .where((s) => s.date.year == now.year && s.date.month == now.month)
        .fold(0.0, (sum, s) => sum + s.amount);
  }

  int get monthSessionCount {
    final now = DateTime.now();
    return _sessions
        .where((s) => s.date.year == now.year && s.date.month == now.month)
        .length;
  }

  int get activeStudentCount =>
      _students.where((s) => s.remainingSessions > 0).length;

  List<Session> get todaySessions {
    final now = DateTime.now();
    return _sessions
        .where((s) =>
            s.date.year == now.year &&
            s.date.month == now.month &&
            s.date.day == now.day)
        .toList();
  }

  List<Schedule> get todaySchedules =>
      _schedules.where((s) => s.isToday && s.status == ScheduleStatus.planned).toList();

  List<Schedule> get upcomingSchedules => _schedules
      .where((s) => s.status == ScheduleStatus.planned && !s.isPast)
      .toList()
    ..sort((a, b) => a.startTime.compareTo(b.startTime));

  List<Homework> get pendingHomeworks =>
      _homeworks.where((h) => h.status.isPending).toList();

  List<Homework> get needGradingHomeworks =>
      _homeworks.where((h) => h.status.needsGrading).toList();

  List<Homework> get completedHomeworks =>
      _homeworks.where((h) => h.status.isCompleted).toList();

  // ========== 初始化 ==========
  Future<void> init() async {
    final storage = QingChengStorage.instance;

    // 一次性迁移：旧键 -> 新键
    await _migrateOldKeys(storage);

    final studentsData = storage.getFamilyData<String>('shisheng_t_students');
    if (studentsData != null) {
      final list = jsonDecode(studentsData) as List;
      _students =
          list.map((e) => Student.fromJson(e as Map<String, dynamic>)).toList();
    }

    final sessionsData = storage.getFamilyData<String>('shisheng_t_sessions');
    if (sessionsData != null) {
      final list = jsonDecode(sessionsData) as List;
      _sessions =
          list.map((e) => Session.fromJson(e as Map<String, dynamic>)).toList();
    }

    final schedulesData = storage.getFamilyData<String>('shisheng_t_schedules');
    if (schedulesData != null) {
      final list = jsonDecode(schedulesData) as List;
      _schedules =
          list.map((e) => Schedule.fromJson(e as Map<String, dynamic>)).toList();
    }

    final recurringData =
        storage.getFamilyData<String>('shisheng_t_recurring');
    if (recurringData != null) {
      final list = jsonDecode(recurringData) as List;
      _recurringSchedules = list
          .map((e) => RecurringSchedule.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    final plansData =
        storage.getFamilyData<String>('shisheng_t_plans');
    if (plansData != null) {
      final list = jsonDecode(plansData) as List;
      _teachingPlans = list
          .map((e) => TeachingPlan.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    final homeworksData =
        storage.getFamilyData<String>('shisheng_t_homeworks');
    if (homeworksData != null) {
      final list = jsonDecode(homeworksData) as List;
      _homeworks =
          list.map((e) => Homework.fromJson(e as Map<String, dynamic>)).toList();
    }

    final subjectsData = storage.getFamilyData<String>('shisheng_t_subjects');
    if (subjectsData != null) {
      _subjects = List<String>.from(jsonDecode(subjectsData) as List);
    }

    final defaultRate =
        storage.getFamilyData<String>('shisheng_t_default_rate');
    if (defaultRate != null) {
      _defaultHourlyRate = double.tryParse(defaultRate) ?? 100;
    }

    final reminderEnabled =
        storage.getFamilyData<String>('shisheng_t_reminder_enabled');
    if (reminderEnabled != null) {
      _reminderEnabled = reminderEnabled == 'true';
    }

    final reminderMinutes =
        storage.getFamilyData<String>('shisheng_t_reminder_minutes');
    if (reminderMinutes != null) {
      _reminderMinutes = int.tryParse(reminderMinutes) ?? 30;
    }

    // 从周复模板生成未来排课实例
    _generateUpcomingSchedules();

    notifyListeners();
  }

  /// 旧键一次性迁移到命名空间键
  Future<void> _migrateOldKeys(QingChengStorage storage) async {
    final migrations = {
      'shisheng_students': 'shisheng_t_students',
      'shisheng_sessions': 'shisheng_t_sessions',
      'shisheng_homeworks': 'shisheng_t_homeworks',
      'shisheng_subjects': 'shisheng_t_subjects',
      'shisheng_default_rate': 'shisheng_t_default_rate',
      'shisheng_reminder_enabled': 'shisheng_t_reminder_enabled',
      'shisheng_reminder_minutes': 'shisheng_t_reminder_minutes',
    };

    for (final entry in migrations.entries) {
      final oldData = storage.getFamilyData<String>(entry.key);
      final newData = storage.getFamilyData<String>(entry.value);
      if (newData == null && oldData != null) {
        await storage.setFamilyData(entry.value, oldData);
      }
    }
  }

  // ========== 持久化 ==========
  Future<void> _save() async {
    final storage = QingChengStorage.instance;
    await storage.setFamilyData('shisheng_t_students',
        jsonEncode(_students.map((e) => e.toJson()).toList()));
    await storage.setFamilyData('shisheng_t_sessions',
        jsonEncode(_sessions.map((e) => e.toJson()).toList()));
    await storage.setFamilyData('shisheng_t_schedules',
        jsonEncode(_schedules.map((e) => e.toJson()).toList()));
    await storage.setFamilyData('shisheng_t_homeworks',
        jsonEncode(_homeworks.map((e) => e.toJson()).toList()));
  }

  Future<void> _saveRecurring() async {
    final storage = QingChengStorage.instance;
    await storage.setFamilyData('shisheng_t_recurring',
        jsonEncode(_recurringSchedules.map((e) => e.toJson()).toList()));
  }

  Future<void> _savePlans() async {
    final storage = QingChengStorage.instance;
    await storage.setFamilyData('shisheng_t_plans',
        jsonEncode(_teachingPlans.map((e) => e.toJson()).toList()));
  }

  Future<void> _saveSubjects() async {
    final storage = QingChengStorage.instance;
    await storage.setFamilyData('shisheng_t_subjects', jsonEncode(_subjects));
  }

  // ========== 学生管理 ==========
  void addStudent(Student student) {
    _students.add(student);
    _save();
    notifyListeners();
  }

  void removeStudent(String id) {
    _students.removeWhere((s) => s.id == id);
    _save();
    notifyListeners();
  }

  void updateStudent(Student student) {
    final idx = _students.indexWhere((s) => s.id == student.id);
    if (idx >= 0) _students[idx] = student;
    _save();
    notifyListeners();
  }

  // ========== 排课管理 ==========
  void addSchedule(Schedule schedule) {
    _schedules.add(schedule);
    _save();
    notifyListeners();
  }

  void deleteSchedule(String id) {
    _schedules.removeWhere((s) => s.id == id);
    _save();
    notifyListeners();
  }

  void updateSchedule(Schedule schedule) {
    final idx = _schedules.indexWhere((s) => s.id == schedule.id);
    if (idx >= 0) _schedules[idx] = schedule;
    _save();
    notifyListeners();
  }

  /// 完成排课 -> 自动生成授课记录
  void completeSchedule(String scheduleId) {
    final idx = _schedules.indexWhere((s) => s.id == scheduleId);
    if (idx < 0) return;
    final schedule = _schedules[idx];
    if (schedule.status != ScheduleStatus.planned) return;

    // 生成授课记录
    final session = Session(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      studentId: schedule.studentId,
      studentName: schedule.studentName,
      subject: schedule.subject,
      date: schedule.startTime,
      durationMinutes: schedule.durationMinutes,
      amount: _calcAmount(schedule.studentId, schedule.durationMinutes),
    );

    // 更新学生已完成课时
    final sIdx = _students.indexWhere((s) => s.id == schedule.studentId);
    if (sIdx >= 0) {
      final student = _students[sIdx];
      if (student.completedSessions < student.totalSessions) {
        _students[sIdx] =
            student.copyWith(completedSessions: student.completedSessions + 1);
      }
    }

    _sessions.add(session);
    _schedules[idx] = schedule.copyWith(
      status: ScheduleStatus.completed,
      sessionId: session.id,
    );
    _save();
    notifyListeners();
  }

  void cancelSchedule(String id) {
    final idx = _schedules.indexWhere((s) => s.id == id);
    if (idx >= 0) {
      _schedules[idx] =
          _schedules[idx].copyWith(status: ScheduleStatus.cancelled);
      _save();
      notifyListeners();
    }
  }

  double _calcAmount(String studentId, int minutes) {
    final student = _students.firstWhere(
      (s) => s.id == studentId,
      orElse: () => Student(
        id: '', name: '', subject: '', hourlyRate: _defaultHourlyRate, enrollDate: DateTime.now(),
      ),
    );
    return student.hourlyRate * minutes / 60;
  }

  // ========== 授课记录管理 ==========
  void addSession(Session session) {
    final idx = _students.indexWhere((s) => s.id == session.studentId);
    if (idx >= 0) {
      final student = _students[idx];
      if (student.completedSessions >= student.totalSessions) return;
      _students[idx] =
          student.copyWith(completedSessions: student.completedSessions + 1);
    }
    _sessions.add(session);
    _save();
    notifyListeners();
  }

  void updateSession(Session session) {
    final idx = _sessions.indexWhere((s) => s.id == session.id);
    if (idx >= 0) _sessions[idx] = session;
    _save();
    notifyListeners();
  }

  void deleteSession(String id) {
    _sessions.removeWhere((s) => s.id == id);
    _save();
    notifyListeners();
  }

  // ========== 作业管理 ==========
  void addHomework(Homework homework) {
    _homeworks.add(homework);
    _save();
    notifyListeners();
  }

  /// 老师批改作业
  void gradeHomework(String id, String feedback) {
    final idx = _homeworks.indexWhere((h) => h.id == id);
    if (idx >= 0) {
      _homeworks[idx] = _homeworks[idx].copyWith(
        status: HomeworkStatus.graded,
        completedAt: DateTime.now(),
        teacherFeedback: feedback,
      );
    }
    _save();
    notifyListeners();
  }

  void deleteHomework(String id) {
    _homeworks.removeWhere((h) => h.id == id);
    _save();
    notifyListeners();
  }

  // ========== 便捷查询 ==========
  List<Session> getSessionsForStudent(String studentId) =>
      _sessions.where((s) => s.studentId == studentId).toList();

  List<Homework> getHomeworksForStudent(String studentId) =>
      _homeworks.where((h) => h.studentId == studentId).toList();

  double getTotalPaidForStudent(String studentId) =>
      _sessions
          .where((s) => s.studentId == studentId)
          .fold(0.0, (sum, s) => sum + s.amount);

  List<Schedule> getSchedulesForStudent(String studentId) =>
      _schedules.where((s) => s.studentId == studentId).toList();

  int getStudentCountForSubject(String subject) =>
      _students.where((s) => s.subject == subject).length;

  // ========== 科目管理 ==========
  void addSubject(String subject) {
    final trimmed = subject.trim();
    if (trimmed.isEmpty || _subjects.contains(trimmed)) return;
    _subjects.add(trimmed);
    _saveSubjects();
    notifyListeners();
  }

  void removeSubject(String subject) {
    _subjects.remove(subject);
    _saveSubjects();
    notifyListeners();
  }

  // ========== 设置 ==========
  Future<void> setDefaultHourlyRate(double rate) async {
    _defaultHourlyRate = rate;
    final storage = QingChengStorage.instance;
    await storage.setFamilyData('shisheng_t_default_rate', rate.toString());
    notifyListeners();
  }

  Future<void> setReminderEnabled(bool enabled) async {
    _reminderEnabled = enabled;
    final storage = QingChengStorage.instance;
    await storage.setFamilyData(
        'shisheng_t_reminder_enabled', enabled ? 'true' : 'false');
    notifyListeners();
  }

  Future<void> setReminderMinutes(int minutes) async {
    _reminderMinutes = minutes;
    final storage = QingChengStorage.instance;
    await storage.setFamilyData('shisheng_t_reminder_minutes', minutes.toString());
    notifyListeners();
  }

  // ========== 周复排课模板管理 ==========
  void addRecurringSchedule(RecurringSchedule recurring) {
    _recurringSchedules.add(recurring);
    _saveRecurring();
    _generateUpcomingSchedules();
    notifyListeners();
  }

  void updateRecurringSchedule(RecurringSchedule recurring) {
    final idx = _recurringSchedules.indexWhere((r) => r.id == recurring.id);
    if (idx >= 0) {
      _recurringSchedules[idx] = recurring;
      _saveRecurring();
      _generateUpcomingSchedules();
      notifyListeners();
    }
  }

  void deleteRecurringSchedule(String id) {
    _recurringSchedules.removeWhere((r) => r.id == id);
    // 删除由该模板生成的、尚未完成的排课实例
    _schedules.removeWhere(
        (s) => s.recurringId == id && s.status == ScheduleStatus.planned);
    _saveRecurring();
    _save();
    notifyListeners();
  }

  void toggleRecurringActive(String id) {
    final idx = _recurringSchedules.indexWhere((r) => r.id == id);
    if (idx >= 0) {
      final r = _recurringSchedules[idx];
      _recurringSchedules[idx] = r.copyWith(isActive: !r.isActive);
      _saveRecurring();
      notifyListeners();
    }
  }

  List<RecurringSchedule> getRecurringForStudent(String studentId) =>
      _recurringSchedules.where((r) => r.studentId == studentId).toList();

  /// 从所有活跃的周复模板生成未来 8 周排课实例
  void _generateUpcomingSchedules() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final horizon = today.add(const Duration(days: 56)); // 8 周

    for (final recurring in _recurringSchedules) {
      if (!recurring.isActive) continue;

      final dates = recurring.generateDates(today, horizon);
      for (final date in dates) {
        // 用 originalDate 去重：同一模板同一原始日期不重复生成
        final exists = _schedules.any((s) =>
            s.recurringId == recurring.id &&
            s.originalDate != null &&
            s.originalDate!.year == date.year &&
            s.originalDate!.month == date.month &&
            s.originalDate!.day == date.day);
        if (!exists) {
          _schedules.add(Schedule(
            id: const Uuid().v4(),
            studentId: recurring.studentId,
            studentName: recurring.studentName,
            subject: recurring.subject,
            startTime: date,
            durationMinutes: recurring.durationMinutes,
            recurringId: recurring.id,
            originalDate: date,
          ));
        }
      }
    }
    _schedules.sort((a, b) => a.startTime.compareTo(b.startTime));
  }

  /// 手动触发重新生成排课（添加/修改模板后调用）
  void regenerateSchedules() {
    _generateUpcomingSchedules();
    _save();
    notifyListeners();
  }

  // ========== 单周调整 ==========
  /// 调整某次排课的时间/时长/备注（保留 originalDate 防止重新生成覆盖）
  void adjustSchedule({
    required String scheduleId,
    DateTime? newStartTime,
    int? newDuration,
    String? note,
  }) {
    final idx = _schedules.indexWhere((s) => s.id == scheduleId);
    if (idx < 0) return;
    final s = _schedules[idx];
    _schedules[idx] = s.copyWith(
      startTime: newStartTime ?? s.startTime,
      durationMinutes: newDuration ?? s.durationMinutes,
      note: note ?? s.note,
    );
    _save();
    notifyListeners();
  }

  // ========== 授课计划管理 ==========
  void addTeachingPlan(TeachingPlan plan) {
    _teachingPlans.add(plan);
    _savePlans();
    notifyListeners();
  }

  void updateTeachingPlan(TeachingPlan plan) {
    final idx = _teachingPlans.indexWhere((p) => p.id == plan.id);
    if (idx >= 0) {
      _teachingPlans[idx] = plan;
      _savePlans();
      notifyListeners();
    }
  }

  void deleteTeachingPlan(String id) {
    _teachingPlans.removeWhere((p) => p.id == id);
    _savePlans();
    notifyListeners();
  }

  List<TeachingPlan> getPlansForStudent(String studentId) =>
      _teachingPlans.where((p) => p.studentId == studentId).toList();

  // ========== 教学单元管理 ==========
  void addTeachingUnit(String planId, TeachingUnit unit) {
    final idx = _teachingPlans.indexWhere((p) => p.id == planId);
    if (idx < 0) return;
    final plan = _teachingPlans[idx];
    final units = List<TeachingUnit>.from(plan.units);
    // sortOrder 默认取最大值 +1
    final newUnit = unit.sortOrder == 0
        ? unit.copyWith(sortOrder: units.length)
        : unit;
    units.add(newUnit);
    units.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    // 如果是第一个单元且计划还是草稿状态，自动变为进行中
    final newStatus = plan.status == PlanStatus.draft
        ? PlanStatus.inProgress
        : plan.status;
    _teachingPlans[idx] = plan.copyWith(units: units, status: newStatus);
    _savePlans();
    notifyListeners();
  }

  void updateTeachingUnit(String planId, TeachingUnit unit) {
    final idx = _teachingPlans.indexWhere((p) => p.id == planId);
    if (idx < 0) return;
    final plan = _teachingPlans[idx];
    final units = plan.units.map((u) => u.id == unit.id ? unit : u).toList();
    _teachingPlans[idx] = plan.copyWith(units: units);
    _savePlans();
    notifyListeners();
  }

  void deleteTeachingUnit(String planId, String unitId) {
    final idx = _teachingPlans.indexWhere((p) => p.id == planId);
    if (idx < 0) return;
    final plan = _teachingPlans[idx];
    final units = plan.units.where((u) => u.id != unitId).toList();
    _teachingPlans[idx] = plan.copyWith(units: units);
    _savePlans();
    notifyListeners();
  }

  /// 更新教学单元状态（标记开始/完成）
  void updateUnitStatus(String planId, String unitId, UnitStatus status) {
    final idx = _teachingPlans.indexWhere((p) => p.id == planId);
    if (idx < 0) return;
    final plan = _teachingPlans[idx];
    final units = plan.units.map((u) {
      if (u.id != unitId) return u;
      return u.copyWith(
        status: status,
        completedDate:
            status == UnitStatus.completed ? DateTime.now() : u.completedDate,
      );
    }).toList();
    // 如果所有单元完成，计划自动变为已完成
    final allDone = units.every((u) => u.status == UnitStatus.completed);
    final newStatus = allDone ? PlanStatus.completed : plan.status;
    _teachingPlans[idx] =
        plan.copyWith(units: units, status: newStatus);
    _savePlans();
    notifyListeners();
  }

  // ========== 数据备份 ==========
  String exportData() {
    return jsonEncode({
      'students': _students.map((e) => e.toJson()).toList(),
      'sessions': _sessions.map((e) => e.toJson()).toList(),
      'schedules': _schedules.map((e) => e.toJson()).toList(),
      'recurringSchedules': _recurringSchedules.map((e) => e.toJson()).toList(),
      'teachingPlans': _teachingPlans.map((e) => e.toJson()).toList(),
      'homeworks': _homeworks.map((e) => e.toJson()).toList(),
      'subjects': _subjects,
      'defaultHourlyRate': _defaultHourlyRate,
      'reminderEnabled': _reminderEnabled,
      'reminderMinutes': _reminderMinutes,
      'exportedAt': DateTime.now().toIso8601String(),
    });
  }

  Future<bool> importData(String jsonStr) async {
    try {
      final data = jsonDecode(jsonStr) as Map<String, dynamic>;
      if (data['students'] != null) {
        _students = (data['students'] as List)
            .map((e) => Student.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      if (data['sessions'] != null) {
        _sessions = (data['sessions'] as List)
            .map((e) => Session.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      if (data['schedules'] != null) {
        _schedules = (data['schedules'] as List)
            .map((e) => Schedule.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      if (data['recurringSchedules'] != null) {
        _recurringSchedules = (data['recurringSchedules'] as List)
            .map((e) => RecurringSchedule.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      if (data['teachingPlans'] != null) {
        _teachingPlans = (data['teachingPlans'] as List)
            .map((e) => TeachingPlan.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      if (data['homeworks'] != null) {
        _homeworks = (data['homeworks'] as List)
            .map((e) => Homework.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      if (data['subjects'] != null) {
        _subjects = List<String>.from(data['subjects'] as List);
      }
      _save();
      _saveSubjects();
      _saveRecurring();
      _savePlans();
      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }
}
