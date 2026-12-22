import 'package:flutter/material.dart';

/// 药品提醒
class MedicineReminder {
  final String id;
  final String name;
  final List<String> times;
  final List<int> days; // 1=周一, 7=周日
  final bool enabled;
  final List<String> todayTaken;

  const MedicineReminder({
    required this.id,
    required this.name,
    this.times = const ['08:00'],
    this.days = const [1, 2, 3, 4, 5, 6, 7],
    this.enabled = true,
    this.todayTaken = const [],
  });

  factory MedicineReminder.fromJson(Map<String, dynamic> json) =>
      MedicineReminder(
        id: json['id'] as String,
        name: json['name'] as String,
        times: (json['times'] as List).cast<String>(),
        days: (json['days'] as List).cast<int>(),
        enabled: json['enabled'] as bool? ?? true,
        todayTaken: (json['todayTaken'] as List?)?.cast<String>() ?? [],
      );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'times': times,
    'days': days,
    'enabled': enabled,
    'todayTaken': todayTaken,
  };

  MedicineReminder copyWith({
    String? id,
    String? name,
    List<String>? times,
    List<int>? days,
    bool? enabled,
    List<String>? todayTaken,
  }) => MedicineReminder(
    id: id ?? this.id,
    name: name ?? this.name,
    times: times ?? this.times,
    days: days ?? this.days,
    enabled: enabled ?? this.enabled,
    todayTaken: todayTaken ?? this.todayTaken,
  );
}

/// 久坐提醒
class SitReminder {
  final bool enabled;
  final int intervalMinutes;
  final int startHour;
  final int endHour;
  final String lastStandTime;

  const SitReminder({
    this.enabled = true,
    this.intervalMinutes = 45,
    this.startHour = 9,
    this.endHour = 22,
    this.lastStandTime = '',
  });

  factory SitReminder.fromJson(Map<String, dynamic> json) => SitReminder(
    enabled: json['enabled'] as bool? ?? true,
    intervalMinutes: json['intervalMinutes'] as int? ?? 45,
    startHour: json['startHour'] as int? ?? 9,
    endHour: json['endHour'] as int? ?? 22,
    lastStandTime: json['lastStandTime'] as String? ?? '',
  );

  Map<String, dynamic> toJson() => {
    'enabled': enabled,
    'intervalMinutes': intervalMinutes,
    'startHour': startHour,
    'endHour': endHour,
    'lastStandTime': lastStandTime,
  };

  SitReminder copyWith({
    bool? enabled,
    int? intervalMinutes,
    int? startHour,
    int? endHour,
    String? lastStandTime,
  }) => SitReminder(
    enabled: enabled ?? this.enabled,
    intervalMinutes: intervalMinutes ?? this.intervalMinutes,
    startHour: startHour ?? this.startHour,
    endHour: endHour ?? this.endHour,
    lastStandTime: lastStandTime ?? this.lastStandTime,
  );
}

/// 睡眠准备
class SleepReminder {
  final bool enabled;
  final String prepareTime;
  final bool disconnectWifi;
  final bool nightMode;
  final bool dndMode;

  const SleepReminder({
    this.enabled = true,
    this.prepareTime = '22:30',
    this.disconnectWifi = true,
    this.nightMode = true,
    this.dndMode = true,
  });

  factory SleepReminder.fromJson(Map<String, dynamic> json) => SleepReminder(
    enabled: json['enabled'] as bool? ?? true,
    prepareTime: json['prepareTime'] as String? ?? '22:30',
    disconnectWifi: json['disconnectWifi'] as bool? ?? true,
    nightMode: json['nightMode'] as bool? ?? true,
    dndMode: json['dndMode'] as bool? ?? true,
  );

  Map<String, dynamic> toJson() => {
    'enabled': enabled,
    'prepareTime': prepareTime,
    'disconnectWifi': disconnectWifi,
    'nightMode': nightMode,
    'dndMode': dndMode,
  };

  SleepReminder copyWith({
    bool? enabled,
    String? prepareTime,
    bool? disconnectWifi,
    bool? nightMode,
    bool? dndMode,
  }) => SleepReminder(
    enabled: enabled ?? this.enabled,
    prepareTime: prepareTime ?? this.prepareTime,
    disconnectWifi: disconnectWifi ?? this.disconnectWifi,
    nightMode: nightMode ?? this.nightMode,
    dndMode: dndMode ?? this.dndMode,
  );
}

/// 经期提醒
class PeriodReminder {
  final bool enabled;
  final String lastDate;
  final int cycleDays;
  final int durationDays;
  final int remindBefore;

  const PeriodReminder({
    this.enabled = true,
    this.lastDate = '',
    this.cycleDays = 28,
    this.durationDays = 5,
    this.remindBefore = 2,
  });

  factory PeriodReminder.fromJson(Map<String, dynamic> json) => PeriodReminder(
    enabled: json['enabled'] as bool? ?? true,
    lastDate: json['lastDate'] as String? ?? '',
    cycleDays: json['cycleDays'] as int? ?? 28,
    durationDays: json['durationDays'] as int? ?? 5,
    remindBefore: json['remindBefore'] as int? ?? 2,
  );

  Map<String, dynamic> toJson() => {
    'enabled': enabled,
    'lastDate': lastDate,
    'cycleDays': cycleDays,
    'durationDays': durationDays,
    'remindBefore': remindBefore,
  };

  PeriodReminder copyWith({
    bool? enabled,
    String? lastDate,
    int? cycleDays,
    int? durationDays,
    int? remindBefore,
  }) => PeriodReminder(
    enabled: enabled ?? this.enabled,
    lastDate: lastDate ?? this.lastDate,
    cycleDays: cycleDays ?? this.cycleDays,
    durationDays: durationDays ?? this.durationDays,
    remindBefore: remindBefore ?? this.remindBefore,
  );

  /// 预测下次经期日期
  String predictNextPeriod() {
    if (lastDate.isEmpty) return '未设置';
    try {
      final last = DateTime.parse(lastDate);
      final next = last.add(Duration(days: cycleDays));
      return '${next.month}月${next.day}日';
    } catch (e) {
      return '未设置';
    }
  }

  /// 距离下次经期还有几天
  int? daysUntilNextPeriod() {
    if (lastDate.isEmpty) return null;
    try {
      final last = DateTime.parse(lastDate);
      final next = last.add(Duration(days: cycleDays));
      final now = DateTime.now();
      final diff = next
          .difference(DateTime(now.year, now.month, now.day))
          .inDays;
      return diff;
    } catch (e) {
      return null;
    }
  }

  /// 是否处于经期
  bool isInPeriod() {
    if (lastDate.isEmpty) return false;
    try {
      final last = DateTime.parse(lastDate);
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final start = DateTime(last.year, last.month, last.day);
      final end = start.add(Duration(days: durationDays - 1));
      return !today.isBefore(start) && !today.isAfter(end);
    } catch (e) {
      return false;
    }
  }
}

/// 护眼提醒
class EyeReminder {
  final bool enabled;
  final int intervalMinutes;
  final int startHour;
  final int endHour;

  const EyeReminder({
    this.enabled = true,
    this.intervalMinutes = 20,
    this.startHour = 9,
    this.endHour = 22,
  });

  factory EyeReminder.fromJson(Map<String, dynamic> json) => EyeReminder(
    enabled: json['enabled'] as bool? ?? true,
    intervalMinutes: json['intervalMinutes'] as int? ?? 20,
    startHour: json['startHour'] as int? ?? 9,
    endHour: json['endHour'] as int? ?? 22,
  );

  Map<String, dynamic> toJson() => {
    'enabled': enabled,
    'intervalMinutes': intervalMinutes,
    'startHour': startHour,
    'endHour': endHour,
  };

  EyeReminder copyWith({
    bool? enabled,
    int? intervalMinutes,
    int? startHour,
    int? endHour,
  }) => EyeReminder(
    enabled: enabled ?? this.enabled,
    intervalMinutes: intervalMinutes ?? this.intervalMinutes,
    startHour: startHour ?? this.startHour,
    endHour: endHour ?? this.endHour,
  );
}

/// 喝水记录
class WaterRecord {
  final int ml;
  final DateTime time;

  const WaterRecord({required this.ml, required this.time});

  factory WaterRecord.fromJson(Map<String, dynamic> json) => WaterRecord(
    ml: json['ml'] as int,
    time: DateTime.parse(json['time'] as String),
  );

  Map<String, dynamic> toJson() => {'ml': ml, 'time': time.toIso8601String()};
}

/// 喝水提醒
class WaterReminder {
  final bool enabled;
  final int targetMl;
  final int currentMl;
  final List<WaterRecord> records;

  WaterReminder({
    this.enabled = true,
    this.targetMl = 2000,
    this.currentMl = 0,
    this.records = const [],
  });

  factory WaterReminder.fromJson(Map<String, dynamic> json) => WaterReminder(
    enabled: json['enabled'] as bool? ?? true,
    targetMl: json['targetMl'] as int? ?? 2000,
    currentMl: json['currentMl'] as int? ?? 0,
    records:
        (json['records'] as List?)
            ?.map((e) => WaterRecord.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [],
  );

  Map<String, dynamic> toJson() => {
    'enabled': enabled,
    'targetMl': targetMl,
    'currentMl': currentMl,
    'records': records.map((e) => e.toJson()).toList(),
  };

  WaterReminder copyWith({
    bool? enabled,
    int? targetMl,
    int? currentMl,
    List<WaterRecord>? records,
  }) => WaterReminder(
    enabled: enabled ?? this.enabled,
    targetMl: targetMl ?? this.targetMl,
    currentMl: currentMl ?? this.currentMl,
    records: records ?? this.records,
  );

  double get progress => (currentMl / targetMl).clamp(0.0, 1.0);
}

/// 自定义闹钟
class CustomAlarm {
  final String id;
  final String time;
  final String label;
  final bool enabled;
  final List<int> days;

  const CustomAlarm({
    required this.id,
    this.time = '08:00',
    this.label = '提醒',
    this.enabled = true,
    this.days = const [1, 2, 3, 4, 5, 6, 7],
  });

  factory CustomAlarm.fromJson(Map<String, dynamic> json) => CustomAlarm(
    id: json['id'] as String,
    time: json['time'] as String? ?? '08:00',
    label: json['label'] as String? ?? '提醒',
    enabled: json['enabled'] as bool? ?? true,
    days: (json['days'] as List?)?.cast<int>() ?? [1, 2, 3, 4, 5, 6, 7],
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'time': time,
    'label': label,
    'enabled': enabled,
    'days': days,
  };

  CustomAlarm copyWith({
    String? id,
    String? time,
    String? label,
    bool? enabled,
    List<int>? days,
  }) => CustomAlarm(
    id: id ?? this.id,
    time: time ?? this.time,
    label: label ?? this.label,
    enabled: enabled ?? this.enabled,
    days: days ?? this.days,
  );
}

/// 体重记录
class WeightRecord {
  final double kg;
  final DateTime date;

  const WeightRecord({required this.kg, required this.date});

  factory WeightRecord.fromJson(Map<String, dynamic> json) => WeightRecord(
    kg: (json['kg'] as num).toDouble(),
    date: DateTime.parse(json['date'] as String),
  );

  Map<String, dynamic> toJson() => {'kg': kg, 'date': date.toIso8601String()};
}

/// 运动记录
class ExerciseRecord {
  final String id;
  final ExerciseType type;
  final int durationMinutes;
  final int calories;
  final DateTime date;
  final String? note;

  const ExerciseRecord({
    required this.id,
    required this.type,
    this.durationMinutes = 30,
    this.calories = 0,
    required this.date,
    this.note,
  });

  factory ExerciseRecord.fromJson(Map<String, dynamic> json) => ExerciseRecord(
    id: json['id'] as String,
    type: ExerciseType.fromName(json['type'] as String),
    durationMinutes: json['durationMinutes'] as int? ?? 30,
    calories: json['calories'] as int? ?? 0,
    date: DateTime.parse(json['date'] as String),
    note: json['note'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type.name,
    'durationMinutes': durationMinutes,
    'calories': calories,
    'date': date.toIso8601String(),
    'note': note,
  };
}

/// 运动类型
enum ExerciseType {
  running('跑步', Icons.directions_run, 10),
  walking('散步', Icons.directions_walk, 4),
  cycling('骑行', Icons.pedal_bike, 8),
  swimming('游泳', Icons.pool, 12),
  yoga('瑜伽', Icons.self_improvement, 5),
  strength('力量训练', Icons.fitness_center, 8),
  stretching('拉伸', Icons.accessibility_new, 3),
  other('其他', Icons.sports, 6);

  final String displayName;
  final IconData icon;
  final int caloriesPerMinute; // 估算每分钟消耗卡路里

  const ExerciseType(this.displayName, this.icon, this.caloriesPerMinute);

  static ExerciseType fromName(String name) {
    return ExerciseType.values.firstWhere(
      (e) => e.name == name,
      orElse: () => ExerciseType.other,
    );
  }
}

/// 运动计划
class ExercisePlan {
  final bool enabled;
  final int weeklyGoal; // 每周运动次数
  final int dailyStepsGoal; // 每日步数目标
  final List<ExerciseRecord> records;

  const ExercisePlan({
    this.enabled = false,
    this.weeklyGoal = 3,
    this.dailyStepsGoal = 8000,
    this.records = const [],
  });

  factory ExercisePlan.fromJson(Map<String, dynamic> json) => ExercisePlan(
    enabled: json['enabled'] as bool? ?? false,
    weeklyGoal: json['weeklyGoal'] as int? ?? 3,
    dailyStepsGoal: json['dailyStepsGoal'] as int? ?? 8000,
    records:
        (json['records'] as List?)
            ?.map((e) => ExerciseRecord.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [],
  );

  Map<String, dynamic> toJson() => {
    'enabled': enabled,
    'weeklyGoal': weeklyGoal,
    'dailyStepsGoal': dailyStepsGoal,
    'records': records.map((e) => e.toJson()).toList(),
  };

  ExercisePlan copyWith({
    bool? enabled,
    int? weeklyGoal,
    int? dailyStepsGoal,
    List<ExerciseRecord>? records,
  }) => ExercisePlan(
    enabled: enabled ?? this.enabled,
    weeklyGoal: weeklyGoal ?? this.weeklyGoal,
    dailyStepsGoal: dailyStepsGoal ?? this.dailyStepsGoal,
    records: records ?? this.records,
  );

  int get thisWeekCount {
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    final weekEnd = weekStart.add(const Duration(days: 7));
    return records
        .where(
          (r) =>
              r.date.isAfter(weekStart.subtract(const Duration(days: 1))) &&
              r.date.isBefore(weekEnd),
        )
        .length;
  }
}
