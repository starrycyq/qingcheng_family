import 'package:flutter/material.dart';
import 'package:storage/storage.dart';
import 'dart:convert';
import 'package:logging/logging.dart';

final _logger = Logger('CalendarState');

/// 日程类别
enum EventCategory {
  /// 普通日程
  normal,
  /// 长期/每年重复（生日、纪念日等）
  recurring,
}

class CalendarEvent {
  final String id;
  final String title;
  final String? description;
  final DateTime startTime;
  final DateTime? endTime;
  final String? location;
  final Color color;
  final bool isAllDay;
  final String? templateKey; // EventTemplate name
  final EventCategory category;

  const CalendarEvent({
    required this.id,
    required this.title,
    this.description,
    required this.startTime,
    this.endTime,
    this.location,
    this.color = const Color(0xFF2E7D32),
    this.isAllDay = false,
    this.templateKey,
    this.category = EventCategory.normal,
  });

  /// 长期日程是否在指定日期匹配（月日相同）
  bool matchesDate(DateTime date) {
    if (category == EventCategory.recurring) {
      return startTime.month == date.month && startTime.day == date.day;
    }
    return startTime.year == date.year &&
        startTime.month == date.month &&
        startTime.day == date.day;
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'startTime': startTime.toIso8601String(),
    'endTime': endTime?.toIso8601String(),
    'location': location,
    'color': color.toARGB32(),
    'isAllDay': isAllDay,
    'templateKey': templateKey,
    'category': category.name,
  };

  factory CalendarEvent.fromJson(Map<String, dynamic> json) => CalendarEvent(
    id: json['id'] as String,
    title: json['title'] as String,
    description: json['description'] as String?,
    startTime: DateTime.parse(json['startTime'] as String),
    endTime: json['endTime'] != null
        ? DateTime.parse(json['endTime'] as String)
        : null,
    location: json['location'] as String?,
    color: Color(json['color'] as int? ?? 0xFFE65C2D),
    isAllDay: json['isAllDay'] as bool? ?? false,
    templateKey: json['templateKey'] as String?,
    category: json['category'] == 'recurring'
        ? EventCategory.recurring
        : EventCategory.normal,
  );
}

class CalendarState extends ChangeNotifier {
  static const _storageKey = 'calendar_events';
  static const _versionKey = 'calendar_events_version';

  DateTime _selectedDate = DateTime.now();
  DateTime get selectedDate => _selectedDate;

  DateTime _focusedMonth = DateTime.now();
  DateTime get focusedMonth => _focusedMonth;

  List<CalendarEvent> _events = [];
  List<CalendarEvent> get events => List.unmodifiable(_events);

  int _lastKnownVersion = 0;

  List<CalendarEvent> get selectedDateEvents {
    return _events
        .where((e) => e.matchesDate(_selectedDate))
        .toList();
  }

  bool hasEventsOnDay(DateTime day) {
    return _events.any((e) => e.matchesDate(day));
  }

  /// 获取当前及未来的普通日程
  List<CalendarEvent> get upcomingEvents {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return _events
        .where((e) => e.category == EventCategory.normal && !e.startTime.isBefore(today))
        .toList()
      ..sort((a, b) => a.startTime.compareTo(b.startTime));
  }

  /// 获取过去的普通日程
  List<CalendarEvent> get pastEvents {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return _events
        .where((e) => e.category == EventCategory.normal && e.startTime.isBefore(today))
        .toList()
      ..sort((a, b) => b.startTime.compareTo(a.startTime));
  }

  /// 获取长期/每年重复日程
  List<CalendarEvent> get recurringEvents {
    return _events
        .where((e) => e.category == EventCategory.recurring)
        .toList()
      ..sort((a, b) {
        final cmp = a.startTime.month.compareTo(b.startTime.month);
        return cmp != 0 ? cmp : a.startTime.day.compareTo(b.startTime.day);
      });
  }

  void selectDate(DateTime date) {
    _selectedDate = date;
    notifyListeners();
  }

  void changeMonth(int delta) {
    _focusedMonth = DateTime(
      _focusedMonth.year,
      _focusedMonth.month + delta,
      1,
    );
    notifyListeners();
  }

  Future<void> init() async {
    await _loadEvents();
  }

  Future<void> _loadEvents() async {
    final data = QingChengStorage.instance.getFamilyData<String>(_storageKey);
    if (data != null) {
      try {
        final list = jsonDecode(data) as List;
        _events = list
            .map((e) => CalendarEvent.fromJson(e as Map<String, dynamic>))
            .toList();
        _lastKnownVersion = _getVersion();
        notifyListeners();
      } catch (e, stackTrace) {
        _logger.severe('Failed to load calendar events', e, stackTrace);
      }
    }
  }

  int _getVersion() {
    final versionStr = QingChengStorage.instance.getFamilyData<String>(_versionKey);
    return versionStr != null ? int.tryParse(versionStr) ?? 0 : 0;
  }

  Future<void> _incrementVersion() async {
    final currentVersion = _getVersion();
    await QingChengStorage.instance.setFamilyData(_versionKey, (currentVersion + 1).toString());
    _lastKnownVersion = currentVersion + 1;
  }

  Future<void> checkForUpdates() async {
    final currentVersion = _getVersion();
    if (currentVersion > _lastKnownVersion) {
      _logger.info('Detected calendar data updates, reloading...');
      await _loadEvents();
    }
  }

  Future<void> _save() async {
    final json = jsonEncode(_events.map((e) => e.toJson()).toList());
    await QingChengStorage.instance.setFamilyData(_storageKey, json);
    await _incrementVersion();
  }

  Future<void> addEvent(CalendarEvent event) async {
    _events.add(event);
    notifyListeners();
    try {
      await _save();
    } catch (e, stackTrace) {
      _logger.severe('Failed to save calendar event', e, stackTrace);
      _events.removeWhere((e) => e.id == event.id);
      notifyListeners();
      rethrow;
    }
  }

  Future<void> updateEvent(CalendarEvent updatedEvent) async {
    final index = _events.indexWhere((e) => e.id == updatedEvent.id);
    if (index != -1) {
      final oldEvent = _events[index];
      _events[index] = updatedEvent;
      notifyListeners();
      try {
        await _save();
      } catch (e, stackTrace) {
        _logger.severe('Failed to update calendar event', e, stackTrace);
        _events[index] = oldEvent;
        notifyListeners();
        rethrow;
      }
    }
  }

  Future<void> removeEvent(String id) async {
    _events.removeWhere((e) => e.id == id);
    notifyListeners();
    try {
      await _save();
    } catch (e, stackTrace) {
      _logger.severe('Failed to remove calendar event', e, stackTrace);
      rethrow;
    }
  }
}
