import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:storage/storage.dart';

/// 薪资模式 - 对齐原始 Android 版
enum SalaryMode {
  hourly('时薪', '按小时计薪'),
  daily('日薪', '按天计薪'),
  monthly('月薪', '按月固定薪资'),
  hourlyWorker('小时工', '小时工计薪'),
  equalPay('同工同酬', '底薪制'),
  total('总计', '所有模式汇总');

  final String label;
  final String description;
  const SalaryMode(this.label, this.description);
}

/// 薪资模式颜色扩展 - 统一管理，避免重复定义
extension SalaryModeColor on SalaryMode {
  Color get color {
    switch (this) {
      case SalaryMode.hourly:
        return const Color(0xFF11998e);
      case SalaryMode.daily:
        return const Color(0xFF2196F3);
      case SalaryMode.monthly:
        return const Color(0xFF9C27B0);
      case SalaryMode.hourlyWorker:
        return const Color(0xFFFF9800);
      case SalaryMode.equalPay:
        return const Color(0xFFE91E63);
      case SalaryMode.total:
        return const Color(0xFF607D8B);
    }
  }
}

/// 小时工计薪类型
enum HourlyWorkerType {
  fixed('固定时薪'),
  tiered('阶梯时薪');

  final String label;
  const HourlyWorkerType(this.label);
}

/// 薪资设置
class SalarySettings {
  double hourlyRate;
  double dailyRate;
  double monthlyRate;
  HourlyWorkerType hourlyWorkerType;
  double fixedRate;
  int threshold;
  double rateAbove;
  double rateBelow;
  double baseSalary;

  SalarySettings({
    this.hourlyRate = 30,
    this.dailyRate = 200,
    this.monthlyRate = 8000,
    this.hourlyWorkerType = HourlyWorkerType.fixed,
    this.fixedRate = 18,
    this.threshold = 70,
    this.rateAbove = 19,
    this.rateBelow = 18,
    this.baseSalary = 2500,
  });

  Map<String, dynamic> toJson() => {
    'hourlyRate': hourlyRate,
    'dailyRate': dailyRate,
    'monthlyRate': monthlyRate,
    'hourlyWorkerType': hourlyWorkerType.name,
    'fixedRate': fixedRate,
    'threshold': threshold,
    'rateAbove': rateAbove,
    'rateBelow': rateBelow,
    'baseSalary': baseSalary,
  };

  factory SalarySettings.fromJson(Map<String, dynamic> json) => SalarySettings(
    hourlyRate: (json['hourlyRate'] as num?)?.toDouble() ?? 30,
    dailyRate: (json['dailyRate'] as num?)?.toDouble() ?? 200,
    monthlyRate: (json['monthlyRate'] as num?)?.toDouble() ?? 8000,
    hourlyWorkerType: HourlyWorkerType.values.firstWhere(
      (e) => e.name == json['hourlyWorkerType'],
      orElse: () => HourlyWorkerType.fixed,
    ),
    fixedRate: (json['fixedRate'] as num?)?.toDouble() ?? 18,
    threshold: (json['threshold'] as int?) ?? 70,
    rateAbove: (json['rateAbove'] as num?)?.toDouble() ?? 19,
    rateBelow: (json['rateBelow'] as num?)?.toDouble() ?? 18,
    baseSalary: (json['baseSalary'] as num?)?.toDouble() ?? 2500,
  );
}

/// 打卡记录
class PunchRecord {
  final String id;
  final DateTime punchIn;
  final DateTime? punchOut;
  final SalaryMode mode;
  final double? baseAmount;
  final String workType;
  final Duration pausedDuration;
  final SalarySettings settings;

  const PunchRecord({
    required this.id,
    required this.punchIn,
    this.punchOut,
    required this.mode,
    this.baseAmount,
    this.workType = '',
    this.pausedDuration = Duration.zero,
    required this.settings,
  });

  Duration get rawDuration =>
      punchOut != null ? punchOut!.difference(punchIn) : Duration.zero;

  Duration get duration => rawDuration - pausedDuration;

  double get workHours => duration.inMinutes / 60.0;

  double get earned {
    // 优先使用打卡时计算的 baseAmount（阶梯模式等需要月度上下文的场景）
    if (baseAmount != null) return baseAmount!;
    final hours = workHours;
    switch (mode) {
      case SalaryMode.hourly:
        return hours * settings.hourlyRate;
      case SalaryMode.daily:
        return hours * (settings.dailyRate / 8);
      case SalaryMode.monthly:
        return hours * (settings.monthlyRate / 21.75 / 8);
      case SalaryMode.hourlyWorker:
        if (settings.hourlyWorkerType == HourlyWorkerType.fixed) {
          return hours * settings.fixedRate;
        }
        // 阶梯模式无 baseAmount 时用低费率保守估计
        return hours * settings.rateBelow;
      case SalaryMode.equalPay:
        return hours * (settings.baseSalary / 21.75 / 8);
      case SalaryMode.total:
        return 0;
    }
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'punchIn': punchIn.toIso8601String(),
    'punchOut': punchOut?.toIso8601String(),
    'mode': mode.name,
    'baseAmount': baseAmount,
    'workType': workType,
    'pausedDuration': pausedDuration.inSeconds,
    'settings': settings.toJson(),
  };

  factory PunchRecord.fromJson(Map<String, dynamic> json) => PunchRecord(
    id: json['id'] as String,
    punchIn: DateTime.parse(json['punchIn'] as String),
    punchOut: json['punchOut'] != null
        ? DateTime.parse(json['punchOut'] as String)
        : null,
    mode: SalaryMode.values.firstWhere((e) => e.name == json['mode']),
    baseAmount: (json['baseAmount'] as num?)?.toDouble(),
    workType: json['workType'] as String? ?? '',
    pausedDuration: Duration(seconds: (json['pausedDuration'] as int?) ?? 0),
    settings: json['settings'] != null
        ? SalarySettings.fromJson(json['settings'] as Map<String, dynamic>)
        : SalarySettings(),
  );
}

/// 鼓励语
class Encouragement {
  static const beforeWork = [
    '新的一天，加油！',
    '准备开始奋斗！',
    '今天也要元气满满！',
    '目标明确，全力以赴！',
    '早安，美好的一天！',
  ];

  static const working = [
    '奋斗中，你最棒！',
    '专注当下，效率翻倍！',
    '每一分努力都算数！',
    '认真工作的你最闪亮！',
    '保持专注，创造奇迹！',
  ];

  static const done = [
    '辛苦了，好好休息！',
    '今日任务完成！',
    '下班快乐！明天见！',
    '又是充实的一天！',
    '今天的你超厉害！',
  ];

  static String getBeforeWork() => beforeWork[Random().nextInt(beforeWork.length)];
  static String getWorking() => working[Random().nextInt(working.length)];
  static String getDone() => done[Random().nextInt(done.length)];
}

class WorkState extends ChangeNotifier {
  SalaryMode _salaryMode = SalaryMode.hourly;
  SalaryMode get salaryMode => _salaryMode;

  // 当前模式的设置
  SalarySettings _currentSettings = SalarySettings();
  SalarySettings get currentSettings => _currentSettings;

  // 各模式独立设置
  final Map<SalaryMode, SalarySettings> _allSettings = {};

  String _workType = '';
  String get workType => _workType;

  List<PunchRecord> _records = [];
  List<PunchRecord> get records => List.unmodifiable(_records);

  PunchRecord? _activePunch;
  PunchRecord? get activePunch => _activePunch;

  // 统一时钟定时器（替代之前的双定时器）
  Timer? _clockTimer;

  bool _isPaused = false;
  bool get isPaused => _isPaused;

  DateTime? _pauseStart;
  Duration _totalPaused = Duration.zero;

  // 实时时钟
  DateTime _currentTime = DateTime.now();
  DateTime get currentTime => _currentTime;

  // 鼓励语
  String _encouragement = Encouragement.getBeforeWork();
  String get encouragement => _encouragement;

  bool get isPunchedIn => _activePunch != null;
  bool get isTotalMode => _salaryMode == SalaryMode.total;

  /// 当前工作时长（暂停时冻结在暂停时刻）
  Duration get currentDuration {
    if (_activePunch == null) return Duration.zero;
    // 暂停时使用 _pauseStart 作为终点，非暂停时使用当前时间
    final endpoint = _isPaused ? _pauseStart! : DateTime.now();
    return endpoint.difference(_activePunch!.punchIn) - _totalPaused;
  }

  double get currentWorkHours => currentDuration.inMinutes / 60.0;

  // 今日记录（当前模式）
  List<PunchRecord> get todayRecords {
    final now = DateTime.now();
    return _records
        .where((r) =>
            r.punchIn.year == now.year &&
            r.punchIn.month == now.month &&
            r.punchIn.day == now.day &&
            r.mode == _salaryMode)
        .toList();
  }

  // 今日已完成记录
  List<PunchRecord> get todayFinishedRecords {
    return todayRecords.where((r) => r.punchOut != null).toList();
  }

  // 今日已完成统计
  ({double hours, double earning}) get todayFinishedStats {
    final finished = todayFinishedRecords;
    return (
      hours: finished.fold(0.0, (sum, r) => sum + r.workHours),
      earning: finished.fold(0.0, (sum, r) => sum + r.earned),
    );
  }

  Duration get monthWorkDuration {
    final now = DateTime.now();
    if (_salaryMode == SalaryMode.total) {
      return _records
          .where((r) => r.punchIn.year == now.year && r.punchIn.month == now.month)
          .fold(Duration.zero, (sum, r) => sum + r.duration);
    }
    return _records
        .where((r) =>
            r.punchIn.year == now.year &&
            r.punchIn.month == now.month &&
            r.mode == _salaryMode)
        .fold(Duration.zero, (sum, r) => sum + r.duration);
  }

  double get monthWorkHours => monthWorkDuration.inMinutes / 60.0;

  double get monthEarnings {
    final now = DateTime.now();
    if (_salaryMode == SalaryMode.total) {
      return _records
          .where((r) => r.punchIn.year == now.year && r.punchIn.month == now.month)
          .fold(0.0, (sum, r) => sum + r.earned);
    }
    return _records
        .where((r) =>
            r.punchIn.year == now.year &&
            r.punchIn.month == now.month &&
            r.mode == _salaryMode)
        .fold(0.0, (sum, r) => sum + r.earned);
  }

  /// 今日工时（总计模式下聚合所有模式）
  Duration get todayDuration {
    final now = DateTime.now();
    if (_salaryMode == SalaryMode.total) {
      return _records
          .where((r) =>
              r.punchIn.year == now.year &&
              r.punchIn.month == now.month &&
              r.punchIn.day == now.day)
          .fold(Duration.zero, (sum, r) => sum + r.duration);
    }
    return _records
        .where((r) =>
            r.punchIn.year == now.year &&
            r.punchIn.month == now.month &&
            r.punchIn.day == now.day &&
            r.mode == _salaryMode)
        .fold(Duration.zero, (sum, r) => sum + r.duration);
  }

  List<PunchRecord> getMonthRecords(int year, int month) {
    if (_salaryMode == SalaryMode.total) {
      return _records
          .where((r) => r.punchIn.year == year && r.punchIn.month == month)
          .toList();
    }
    return _records
        .where((r) =>
            r.punchIn.year == year &&
            r.punchIn.month == month &&
            r.mode == _salaryMode)
        .toList();
  }

  Future<void> init() async {
    try {
      final recordsJson = QingChengStorage.instance.getFamilyData<String>('work_timer_records');
      if (recordsJson != null) {
        final list = jsonDecode(recordsJson) as List<dynamic>;
        _records = list
            .map((e) => PunchRecord.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    } catch (e) {
      debugPrint('[work_timer] 加载记录失败: $e');
    }

    final savedMode = QingChengStorage.instance.getFamilyData<String>('work_timer_salary_mode');
    if (savedMode != null) {
      _salaryMode = SalaryMode.values.firstWhere(
        (e) => e.name == savedMode,
        orElse: () => SalaryMode.hourly,
      );
    }

    // 加载各模式设置
    for (final mode in SalaryMode.values) {
      if (mode == SalaryMode.total) continue;
      final saved = QingChengStorage.instance.getFamilyData<String>('work_timer_settings_${mode.name}');
      if (saved != null) {
        try {
          _allSettings[mode] = SalarySettings.fromJson(jsonDecode(saved) as Map<String, dynamic>);
        } catch (e) {
          debugPrint('[work_timer] 加载${mode.name}设置失败: $e');
        }
      }
    }
    _currentSettings = _allSettings[_salaryMode] ?? SalarySettings();

    final savedType = QingChengStorage.instance.getFamilyData<String>('work_timer_work_type');
    if (savedType != null) _workType = savedType;

    // 恢复未完成的打卡
    _restoreActivePunch();

    _startClock();
    notifyListeners();
  }

  /// 恢复活跃打卡（应用重启后）
  void _restoreActivePunch() {
    try {
      final activeJson = QingChengStorage.instance.getFamilyData<String>('work_timer_active_punch');
      if (activeJson != null) {
        final json = jsonDecode(activeJson) as Map<String, dynamic>;
        _activePunch = PunchRecord.fromJson(json);
        _totalPaused = _activePunch!.pausedDuration;
        _encouragement = Encouragement.getWorking();
        debugPrint('[work_timer] 恢复活跃打卡: ${_activePunch!.id}');
      }
    } catch (e) {
      debugPrint('[work_timer] 恢复活跃打卡失败: $e');
    }
  }

  /// 保存活跃打卡到存储
  void _saveActivePunch() {
    if (_activePunch != null) {
      QingChengStorage.instance.setFamilyData(
        'work_timer_active_punch',
        jsonEncode(_activePunch!.toJson()),
      );
    } else {
      QingChengStorage.instance.setFamilyData('work_timer_active_punch', '');
    }
  }

  void _startClock() {
    _clockTimer?.cancel();
    // 统一时钟：每秒更新当前时间并通知 UI
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _currentTime = DateTime.now();
      notifyListeners();
    });
  }

  void setSalaryMode(SalaryMode mode) {
    _salaryMode = mode;
    _currentSettings = _allSettings[mode] ?? SalarySettings();
    QingChengStorage.instance.setFamilyData('work_timer_salary_mode', mode.name);
    if (mode == SalaryMode.total) {
      _encouragement = '所有模式汇总 - 查看完整记录';
    } else {
      _encouragement = Encouragement.getBeforeWork();
    }
    notifyListeners();
  }

  void setWorkType(String type) {
    _workType = type;
    QingChengStorage.instance.setFamilyData('work_timer_work_type', type);
    notifyListeners();
  }

  // 保存当前模式的设置
  void saveCurrentSettings(SalarySettings settings) {
    _allSettings[_salaryMode] = settings;
    _currentSettings = settings;
    QingChengStorage.instance.setFamilyData(
      'work_timer_settings_${_salaryMode.name}',
      jsonEncode(settings.toJson()),
    );
    notifyListeners();
  }

  void punchIn() {
    if (_salaryMode == SalaryMode.total) return;
    _isPaused = false;
    _totalPaused = Duration.zero;
    _pauseStart = null;
    _encouragement = Encouragement.getWorking();
    _activePunch = PunchRecord(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      punchIn: DateTime.now(),
      mode: _salaryMode,
      workType: _workType,
      settings: SalarySettings(
        hourlyRate: _currentSettings.hourlyRate,
        dailyRate: _currentSettings.dailyRate,
        monthlyRate: _currentSettings.monthlyRate,
        hourlyWorkerType: _currentSettings.hourlyWorkerType,
        fixedRate: _currentSettings.fixedRate,
        threshold: _currentSettings.threshold,
        rateAbove: _currentSettings.rateAbove,
        rateBelow: _currentSettings.rateBelow,
        baseSalary: _currentSettings.baseSalary,
      ),
    );
    _saveActivePunch();
    notifyListeners();
  }

  void togglePause() {
    if (_activePunch == null) return;
    if (!_isPaused) {
      _isPaused = true;
      _pauseStart = DateTime.now();
      _encouragement = '已暂停';
    } else {
      _isPaused = false;
      if (_pauseStart != null) {
        _totalPaused += DateTime.now().difference(_pauseStart!);
      }
      _pauseStart = null;
      _encouragement = Encouragement.getWorking();
    }
    notifyListeners();
  }

  Future<void> punchOut() async {
    if (_activePunch == null) return;
    _isPaused = false;
    _pauseStart = null;
    _encouragement = Encouragement.getDone();

    // 小时工阶梯模式：根据月度工时计算实际费率
    double? baseAmount;
    if (_salaryMode == SalaryMode.hourlyWorker &&
        _currentSettings.hourlyWorkerType == HourlyWorkerType.tiered) {
      final monthHoursBefore = monthWorkHours;
      final rate = monthHoursBefore >= _currentSettings.threshold
          ? _currentSettings.rateAbove
          : _currentSettings.rateBelow;
      baseAmount = currentWorkHours * rate;
    }

    final record = PunchRecord(
      id: _activePunch!.id,
      punchIn: _activePunch!.punchIn,
      punchOut: DateTime.now(),
      mode: _activePunch!.mode,
      baseAmount: baseAmount,
      workType: _activePunch!.workType,
      pausedDuration: _totalPaused,
      settings: _activePunch!.settings,
    );
    _records.insert(0, record);
    _activePunch = null;
    _totalPaused = Duration.zero;
    _saveActivePunch();
    await _saveRecords();
    notifyListeners();
  }

  Future<void> _saveRecords() async {
    await QingChengStorage.instance.setFamilyData(
      'work_timer_records',
      jsonEncode(_records.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> deleteRecord(String id) async {
    _records.removeWhere((r) => r.id == id);
    await _saveRecords();
    notifyListeners();
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    super.dispose();
  }
}
