import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:storage/storage.dart';
import '../models/models.dart';

/// 学生域状态（我的老师、我的课程、我的作业、学习评估）
class StudentState extends ChangeNotifier {
  StudentState();

  // ========== 我的老师信息 ==========
  String _teacherName = '';
  String get teacherName => _teacherName;

  String _teacherPhone = '';
  String get teacherPhone => _teacherPhone;

  String _teacherSubject = '';
  String get teacherSubject => _teacherSubject;

  double _teacherHourlyRate = 0;
  double get teacherHourlyRate => _teacherHourlyRate;

  bool get hasTeacherInfo => _teacherName.isNotEmpty;

  // ========== 我的课程记录 ==========
  List<Session> _sessions = [];
  List<Session> get sessions => List.unmodifiable(_sessions);

  // ========== 我的排课（即将到来的课） ==========
  List<Schedule> _schedules = [];
  List<Schedule> get schedules => List.unmodifiable(_schedules);

  // ========== 我的作业 ==========
  List<Homework> _homeworks = [];
  List<Homework> get homeworks => List.unmodifiable(_homeworks);

  // ========== 学习评估（学生自评） ==========
  String? _learningGoal;
  String? get learningGoal => _learningGoal;

  String? _strengths;
  String? get strengths => _strengths;

  String? _weaknesses;
  String? get weaknesses => _weaknesses;

  // ========== 计算属性 ==========
  int get totalSessions => _sessions.length;

  double get totalPaid =>
      _sessions.fold(0.0, (sum, s) => sum + s.amount);

  List<Homework> get pendingHomeworks =>
      _homeworks.where((h) => h.status.needsAction).toList();

  List<Homework> get submittedHomeworks =>
      _homeworks.where((h) => h.status == HomeworkStatus.submitted).toList();

  List<Homework> get completedHomeworks =>
      _homeworks.where((h) => h.status.isCompleted).toList();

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

  // ========== 初始化 ==========
  Future<void> init() async {
    final storage = QingChengStorage.instance;

    // 一次性迁移：旧键 -> 新键
    await _migrateOldKeys(storage);

    final teacherName =
        storage.getFamilyData<String>('shisheng_s_teacher_name');
    if (teacherName != null) _teacherName = teacherName;

    final teacherPhone =
        storage.getFamilyData<String>('shisheng_s_teacher_phone');
    if (teacherPhone != null) _teacherPhone = teacherPhone;

    final teacherSubject =
        storage.getFamilyData<String>('shisheng_s_teacher_subject');
    if (teacherSubject != null) _teacherSubject = teacherSubject;

    final teacherRate =
        storage.getFamilyData<String>('shisheng_s_teacher_rate');
    if (teacherRate != null) {
      _teacherHourlyRate = double.tryParse(teacherRate) ?? 0;
    }

    final sessionsData =
        storage.getFamilyData<String>('shisheng_s_sessions');
    if (sessionsData != null) {
      final list = jsonDecode(sessionsData) as List;
      _sessions =
          list.map((e) => Session.fromJson(e as Map<String, dynamic>)).toList();
    }

    final schedulesData =
        storage.getFamilyData<String>('shisheng_s_schedules');
    if (schedulesData != null) {
      final list = jsonDecode(schedulesData) as List;
      _schedules =
          list.map((e) => Schedule.fromJson(e as Map<String, dynamic>)).toList();
    }

    final homeworksData =
        storage.getFamilyData<String>('shisheng_s_homeworks');
    if (homeworksData != null) {
      final list = jsonDecode(homeworksData) as List;
      _homeworks =
          list.map((e) => Homework.fromJson(e as Map<String, dynamic>)).toList();
    }

    final goal = storage.getFamilyData<String>('shisheng_s_learning_goal');
    if (goal != null) _learningGoal = goal;

    final strengths = storage.getFamilyData<String>('shisheng_s_strengths');
    if (strengths != null) _strengths = strengths;

    final weaknesses = storage.getFamilyData<String>('shisheng_s_weaknesses');
    if (weaknesses != null) _weaknesses = weaknesses;

    notifyListeners();
  }

  /// 旧键一次性迁移
  Future<void> _migrateOldKeys(QingChengStorage storage) async {
    final migrations = {
      'shisheng_teacher_name': 'shisheng_s_teacher_name',
      'shisheng_teacher_phone': 'shisheng_s_teacher_phone',
      'shisheng_teacher_subject': 'shisheng_s_teacher_subject',
      'shisheng_teacher_rate': 'shisheng_s_teacher_rate',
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
    await storage.setFamilyData('shisheng_s_sessions',
        jsonEncode(_sessions.map((e) => e.toJson()).toList()));
    await storage.setFamilyData('shisheng_s_schedules',
        jsonEncode(_schedules.map((e) => e.toJson()).toList()));
    await storage.setFamilyData('shisheng_s_homeworks',
        jsonEncode(_homeworks.map((e) => e.toJson()).toList()));
  }

  // ========== 老师信息 ==========
  Future<void> setTeacherInfo({
    String? name,
    String? phone,
    String? subject,
    double? hourlyRate,
  }) async {
    final storage = QingChengStorage.instance;
    if (name != null) {
      _teacherName = name;
      await storage.setFamilyData('shisheng_s_teacher_name', name);
    }
    if (phone != null) {
      _teacherPhone = phone;
      await storage.setFamilyData('shisheng_s_teacher_phone', phone);
    }
    if (subject != null) {
      _teacherSubject = subject;
      await storage.setFamilyData('shisheng_s_teacher_subject', subject);
    }
    if (hourlyRate != null) {
      _teacherHourlyRate = hourlyRate;
      await storage.setFamilyData(
          'shisheng_s_teacher_rate', hourlyRate.toString());
    }
    notifyListeners();
  }

  // ========== 课程记录 ==========
  void addSession(Session session) {
    _sessions.add(session);
    _save();
    notifyListeners();
  }

  // ========== 作业管理（学生侧） ==========
  /// 学生查看作业 -> 状态变为已查看
  void viewHomework(String id) {
    final idx = _homeworks.indexWhere((h) => h.id == id);
    if (idx >= 0 && _homeworks[idx].status == HomeworkStatus.assigned) {
      _homeworks[idx] =
          _homeworks[idx].copyWith(status: HomeworkStatus.viewed);
      _save();
      notifyListeners();
    }
  }

  /// 学生开始做作业 -> 进行中
  void startHomework(String id) {
    final idx = _homeworks.indexWhere((h) => h.id == id);
    if (idx >= 0) {
      final h = _homeworks[idx];
      if (h.status == HomeworkStatus.assigned ||
          h.status == HomeworkStatus.viewed) {
        _homeworks[idx] =
            h.copyWith(status: HomeworkStatus.inProgress);
        _save();
        notifyListeners();
      }
    }
  }

  /// 学生提交作业 -> 已提交
  void submitHomework(String id) {
    final idx = _homeworks.indexWhere((h) => h.id == id);
    if (idx >= 0) {
      final h = _homeworks[idx];
      if (h.status != HomeworkStatus.graded) {
        _homeworks[idx] =
            h.copyWith(status: HomeworkStatus.submitted);
        _save();
        notifyListeners();
      }
    }
  }

  /// 快捷标记完成（兼容旧 UI，直接跳到已批改）
  void markHomeworkDone(String id) {
    final idx = _homeworks.indexWhere((h) => h.id == id);
    if (idx >= 0) {
      _homeworks[idx] = _homeworks[idx].copyWith(
        status: HomeworkStatus.graded,
        completedAt: DateTime.now(),
      );
      _save();
      notifyListeners();
    }
  }

  // ========== 学习评估 ==========
  Future<void> setLearningGoal(String? goal) async {
    _learningGoal = goal;
    final storage = QingChengStorage.instance;
    await storage.setFamilyData('shisheng_s_learning_goal', goal ?? '');
    notifyListeners();
  }

  Future<void> setStrengths(String? value) async {
    _strengths = value;
    final storage = QingChengStorage.instance;
    await storage.setFamilyData('shisheng_s_strengths', value ?? '');
    notifyListeners();
  }

  Future<void> setWeaknesses(String? value) async {
    _weaknesses = value;
    final storage = QingChengStorage.instance;
    await storage.setFamilyData('shisheng_s_weaknesses', value ?? '');
    notifyListeners();
  }

  // ========== 数据备份 ==========
  String exportData() {
    return jsonEncode({
      'teacherName': _teacherName,
      'teacherPhone': _teacherPhone,
      'teacherSubject': _teacherSubject,
      'teacherHourlyRate': _teacherHourlyRate,
      'sessions': _sessions.map((e) => e.toJson()).toList(),
      'schedules': _schedules.map((e) => e.toJson()).toList(),
      'homeworks': _homeworks.map((e) => e.toJson()).toList(),
      'learningGoal': _learningGoal,
      'strengths': _strengths,
      'weaknesses': _weaknesses,
      'exportedAt': DateTime.now().toIso8601String(),
    });
  }

  Future<bool> importData(String jsonStr) async {
    try {
      final data = jsonDecode(jsonStr) as Map<String, dynamic>;
      if (data['teacherName'] != null) _teacherName = data['teacherName'] as String;
      if (data['teacherPhone'] != null) _teacherPhone = data['teacherPhone'] as String;
      if (data['teacherSubject'] != null) _teacherSubject = data['teacherSubject'] as String;
      if (data['teacherHourlyRate'] != null) {
        _teacherHourlyRate = (data['teacherHourlyRate'] as num).toDouble();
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
      if (data['homeworks'] != null) {
        _homeworks = (data['homeworks'] as List)
            .map((e) => Homework.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      _learningGoal = data['learningGoal'] as String?;
      _strengths = data['strengths'] as String?;
      _weaknesses = data['weaknesses'] as String?;
      _save();
      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }
}
