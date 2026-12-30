import 'package:flutter/material.dart';
import 'package:storage/storage.dart';
import 'dart:convert';
import '../models/health_models.dart';

class HealthState extends ChangeNotifier {
  bool _brainAvailable = false;
  bool get brainAvailable => _brainAvailable;

  void setBrainAvailable(bool v) {
    _brainAvailable = v;
    notifyListeners();
  }

  HealthState();

  // Storage keys
  static const _medicinesKey = 'health_medicines';
  static const _sitKey = 'health_sit_reminder';
  static const _sleepKey = 'health_sleep_reminder';
  static const _periodKey = 'health_period_reminder';
  static const _eyeKey = 'health_eye_reminder';
  static const _waterKey = 'health_water_reminder';
  static const _alarmsKey = 'health_custom_alarms';
  static const _weightKey = 'health_weight_records';
  static const _exerciseKey = 'health_exercise_plan';
  static const _todayKey = 'health_today_date';

  // ========== 6大健康提醒 ==========
  List<MedicineReminder> _medicineReminders = [];
  List<MedicineReminder> get medicineReminders =>
      List.unmodifiable(_medicineReminders);

  SitReminder _sitReminder = const SitReminder();
  SitReminder get sitReminder => _sitReminder;

  SleepReminder _sleepReminder = const SleepReminder();
  SleepReminder get sleepReminder => _sleepReminder;

  PeriodReminder _periodReminder = const PeriodReminder();
  PeriodReminder get periodReminder => _periodReminder;

  EyeReminder _eyeReminder = const EyeReminder();
  EyeReminder get eyeReminder => _eyeReminder;

  WaterReminder _waterReminder = WaterReminder();
  WaterReminder get waterReminder => _waterReminder;

  // ========== 自定义闹钟 ==========
  List<CustomAlarm> _customAlarms = [];
  List<CustomAlarm> get customAlarms => List.unmodifiable(_customAlarms);

  // ========== 体重记录 ==========
  List<WeightRecord> _weightRecords = [];
  List<WeightRecord> get weightRecords => List.unmodifiable(_weightRecords);

  double? get currentWeight =>
      _weightRecords.isNotEmpty ? _weightRecords.last.kg : null;

  // ========== 运动计划 ==========
  ExercisePlan _exercisePlan = const ExercisePlan();
  ExercisePlan get exercisePlan => _exercisePlan;

  // ========== 今日日期（用于重置每日数据） ==========
  String _todayDate = '';
  String get todayDate => _todayDate;

  // ========== 计算属性 ==========
  int get todayWater => _waterReminder.currentMl;
  int get waterGoal => _waterReminder.targetMl;
  double get waterProgress => _waterReminder.progress;
  List<WaterRecord> get waterRecords => _waterReminder.records;

  // ========== 初始化 ==========
  Future<void> init() async {
    final storage = QingChengStorage.instance;
    final now = DateTime.now();
    _todayDate =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

    // 检查是否是新的一天，如果是则重置今日数据
    final savedDate = storage.getFamilyData<String>(_todayKey);
    final isNewDay = savedDate != _todayDate;
    if (isNewDay) {
      await storage.setFamilyData(_todayKey, _todayDate);
    }

    // 加载吃药提醒
    final medicinesData = storage.getFamilyData<String>(_medicinesKey);
    if (medicinesData != null) {
      try {
        final list = jsonDecode(medicinesData) as List;
        _medicineReminders = list
            .map((e) => MedicineReminder.fromJson(e as Map<String, dynamic>))
            .toList();
        // 新的一天重置今日已服用记录
        if (isNewDay) {
          _medicineReminders = _medicineReminders
              .map((m) => m.copyWith(todayTaken: []))
              .toList();
          await _saveMedicines();
        }
      } catch (_) {}
    }

    // 加载久坐提醒
    final sitData = storage.getFamilyData<String>(_sitKey);
    if (sitData != null) {
      try {
        _sitReminder = SitReminder.fromJson(jsonDecode(sitData));
      } catch (_) {}
    }

    // 加载睡眠提醒
    final sleepData = storage.getFamilyData<String>(_sleepKey);
    if (sleepData != null) {
      try {
        _sleepReminder = SleepReminder.fromJson(jsonDecode(sleepData));
      } catch (_) {}
    }

    // 加载经期提醒
    final periodData = storage.getFamilyData<String>(_periodKey);
    if (periodData != null) {
      try {
        _periodReminder = PeriodReminder.fromJson(jsonDecode(periodData));
      } catch (_) {}
    }

    // 加载护眼提醒
    final eyeData = storage.getFamilyData<String>(_eyeKey);
    if (eyeData != null) {
      try {
        _eyeReminder = EyeReminder.fromJson(jsonDecode(eyeData));
      } catch (_) {}
    }

    // 加载喝水提醒（按日期存储）
    final waterData = storage.getFamilyData<String>('${_waterKey}_$_todayDate');
    if (waterData != null) {
      try {
        _waterReminder = WaterReminder.fromJson(jsonDecode(waterData));
      } catch (_) {}
    }

    // 加载自定义闹钟
    final alarmsData = storage.getFamilyData<String>(_alarmsKey);
    if (alarmsData != null) {
      try {
        final list = jsonDecode(alarmsData) as List;
        _customAlarms = list
            .map((e) => CustomAlarm.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {}
    }

    // 加载体重记录
    final weightData = storage.getFamilyData<String>(_weightKey);
    if (weightData != null) {
      try {
        final list = jsonDecode(weightData) as List;
        _weightRecords = list
            .map((e) => WeightRecord.fromJson(e as Map<String, dynamic>))
            .toList();
        // 只保留最近30条
        if (_weightRecords.length > 30) {
          _weightRecords = _weightRecords.sublist(_weightRecords.length - 30);
        }
      } catch (_) {}
    }

    // 加载运动计划
    final exerciseData = storage.getFamilyData<String>(_exerciseKey);
    if (exerciseData != null) {
      try {
        _exercisePlan = ExercisePlan.fromJson(jsonDecode(exerciseData));
      } catch (_) {}
    }

    notifyListeners();
  }

  // ========== 吃药提醒 ==========
  Future<void> addMedicine(MedicineReminder medicine) async {
    _medicineReminders = [..._medicineReminders, medicine];
    await _saveMedicines();
    notifyListeners();
  }

  Future<void> updateMedicine(MedicineReminder medicine) async {
    _medicineReminders = _medicineReminders
        .map((m) => m.id == medicine.id ? medicine : m)
        .toList();
    await _saveMedicines();
    notifyListeners();
  }

  Future<void> deleteMedicine(String id) async {
    _medicineReminders = _medicineReminders.where((m) => m.id != id).toList();
    await _saveMedicines();
    notifyListeners();
  }

  Future<void> markMedicineTaken(String medicineId, String time) async {
    _medicineReminders = _medicineReminders.map((m) {
      if (m.id == medicineId && !m.todayTaken.contains(time)) {
        return m.copyWith(todayTaken: [...m.todayTaken, time]);
      }
      return m;
    }).toList();
    await _saveMedicines();
    notifyListeners();
  }

  Future<void> _saveMedicines() async {
    await QingChengStorage.instance.setFamilyData(
      _medicinesKey,
      jsonEncode(_medicineReminders.map((e) => e.toJson()).toList()),
    );
  }

  // ========== 久坐提醒 ==========
  Future<void> updateSitReminder(SitReminder reminder) async {
    _sitReminder = reminder;
    await _saveSitReminder();
    notifyListeners();
  }

  Future<void> recordStandUp() async {
    final now = DateTime.now();
    _sitReminder = _sitReminder.copyWith(
      lastStandTime:
          '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}',
    );
    await _saveSitReminder();
    notifyListeners();
  }

  Future<void> _saveSitReminder() async {
    await QingChengStorage.instance.setFamilyData(
      _sitKey,
      jsonEncode(_sitReminder.toJson()),
    );
  }

  // ========== 睡眠提醒 ==========
  Future<void> updateSleepReminder(SleepReminder reminder) async {
    _sleepReminder = reminder;
    await _saveSleepReminder();
    notifyListeners();
  }

  Future<void> _saveSleepReminder() async {
    await QingChengStorage.instance.setFamilyData(
      _sleepKey,
      jsonEncode(_sleepReminder.toJson()),
    );
  }

  // ========== 经期提醒 ==========
  Future<void> updatePeriodReminder(PeriodReminder reminder) async {
    _periodReminder = reminder;
    await _savePeriodReminder();
    notifyListeners();
  }

  Future<void> recordPeriodStart() async {
    final now = DateTime.now();
    _periodReminder = _periodReminder.copyWith(
      lastDate:
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}',
    );
    await _savePeriodReminder();
    notifyListeners();
  }

  /// 记录指定日期为经期开始（弹窗选择日期后调用）
  Future<void> recordPeriodStartOn(String date) async {
    _periodReminder = _periodReminder.copyWith(lastDate: date);
    await _savePeriodReminder();
    notifyListeners();
  }

  Future<void> _savePeriodReminder() async {
    await QingChengStorage.instance.setFamilyData(
      _periodKey,
      jsonEncode(_periodReminder.toJson()),
    );
  }

  // ========== 护眼提醒 ==========
  Future<void> updateEyeReminder(EyeReminder reminder) async {
    _eyeReminder = reminder;
    await _saveEyeReminder();
    notifyListeners();
  }

  Future<void> _saveEyeReminder() async {
    await QingChengStorage.instance.setFamilyData(
      _eyeKey,
      jsonEncode(_eyeReminder.toJson()),
    );
  }

  // ========== 喝水提醒 ==========
  Future<void> addWater(int ml) async {
    final now = DateTime.now();
    final record = WaterRecord(ml: ml, time: now);
    _waterReminder = _waterReminder.copyWith(
      currentMl: _waterReminder.currentMl + ml,
      records: [..._waterReminder.records, record],
    );
    await _saveWaterReminder();
    notifyListeners();
  }

  Future<void> undoLastWater() async {
    if (_waterReminder.records.isNotEmpty) {
      final last = _waterReminder.records.last;
      _waterReminder = _waterReminder.copyWith(
        currentMl: (_waterReminder.currentMl - last.ml).clamp(0, 99999).toInt(),
        records: _waterReminder.records.sublist(
          0,
          _waterReminder.records.length - 1,
        ),
      );
      await _saveWaterReminder();
      notifyListeners();
    }
  }

  Future<void> updateWaterTarget(int target) async {
    _waterReminder = _waterReminder.copyWith(targetMl: target);
    await _saveWaterReminder();
    notifyListeners();
  }

  Future<void> clearTodayWater() async {
    _waterReminder = _waterReminder.copyWith(currentMl: 0, records: []);
    await _saveWaterReminder();
    notifyListeners();
  }

  Future<void> _saveWaterReminder() async {
    await QingChengStorage.instance.setFamilyData(
      '${_waterKey}_$_todayDate',
      jsonEncode(_waterReminder.toJson()),
    );
  }

  // ========== 自定义闹钟 ==========
  Future<void> addCustomAlarm(CustomAlarm alarm) async {
    _customAlarms = [..._customAlarms, alarm];
    await _saveAlarms();
    notifyListeners();
  }

  Future<void> updateCustomAlarm(CustomAlarm alarm) async {
    _customAlarms = _customAlarms
        .map((a) => a.id == alarm.id ? alarm : a)
        .toList();
    await _saveAlarms();
    notifyListeners();
  }

  Future<void> deleteCustomAlarm(String id) async {
    _customAlarms = _customAlarms.where((a) => a.id != id).toList();
    await _saveAlarms();
    notifyListeners();
  }

  Future<void> _saveAlarms() async {
    await QingChengStorage.instance.setFamilyData(
      _alarmsKey,
      jsonEncode(_customAlarms.map((e) => e.toJson()).toList()),
    );
  }

  // ========== 体重记录 ==========
  Future<void> recordWeight(double kg) async {
    final record = WeightRecord(kg: kg, date: DateTime.now());
    _weightRecords = [..._weightRecords, record];
    if (_weightRecords.length > 30) {
      _weightRecords = _weightRecords.sublist(_weightRecords.length - 30);
    }
    await _saveWeight();
    notifyListeners();
  }

  Future<void> _saveWeight() async {
    await QingChengStorage.instance.setFamilyData(
      _weightKey,
      jsonEncode(_weightRecords.map((e) => e.toJson()).toList()),
    );
  }

  // ========== 便捷方法 ==========
  Future<void> toggleMedicineEnabled(String id, bool enabled) async {
    final matches = _medicineReminders.where((m) => m.id == id);
    if (matches.isEmpty) return;
    await updateMedicine(matches.first.copyWith(enabled: enabled));
  }

  Future<void> toggleAlarmEnabled(String id, bool enabled) async {
    final matches = _customAlarms.where((a) => a.id == id);
    if (matches.isEmpty) return;
    await updateCustomAlarm(matches.first.copyWith(enabled: enabled));
  }

  // ========== 运动计划 ==========
  Future<void> updateExercisePlan(ExercisePlan plan) async {
    _exercisePlan = plan;
    await _saveExercise();
    notifyListeners();
  }

  Future<void> addExerciseRecord(ExerciseRecord record) async {
    _exercisePlan = _exercisePlan.copyWith(
      records: [..._exercisePlan.records, record],
    );
    await _saveExercise();
    notifyListeners();
  }

  Future<void> deleteExerciseRecord(String id) async {
    _exercisePlan = _exercisePlan.copyWith(
      records: _exercisePlan.records.where((r) => r.id != id).toList(),
    );
    await _saveExercise();
    notifyListeners();
  }

  Future<void> toggleExerciseEnabled(bool enabled) async {
    _exercisePlan = _exercisePlan.copyWith(enabled: enabled);
    await _saveExercise();
    notifyListeners();
  }

  Future<void> _saveExercise() async {
    await QingChengStorage.instance.setFamilyData(
      _exerciseKey,
      jsonEncode(_exercisePlan.toJson()),
    );
  }
}
