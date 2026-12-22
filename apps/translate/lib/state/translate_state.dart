import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:storage/storage.dart';
import 'package:uuid/uuid.dart';

/// 工具类型
enum ToolType {
  unit('单位转换', Icons.straighten),
  encode('解码工具', Icons.lock_open),
  color('配色转换', Icons.palette),
  pinyin('拼音工具', Icons.auto_fix_high),
  markdown('智能排版', Icons.article),
  chinese('简繁转换', Icons.translate),
  term('术语翻译', Icons.school),
  classical('文言翻译', Icons.menu_book);

  final String label;
  final IconData icon;
  const ToolType(this.label, this.icon);
}

/// 历史记录
class TranslateRecord {
  final String id;
  final ToolType tool;
  final String input;
  final String output;
  final DateTime timestamp;

  const TranslateRecord({
    required this.id,
    required this.tool,
    required this.input,
    required this.output,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'tool': tool.name,
    'input': input,
    'output': output,
    'timestamp': timestamp.toIso8601String(),
  };

  factory TranslateRecord.fromJson(Map<String, dynamic> json) => TranslateRecord(
    id: json['id'] as String,
    tool: ToolType.values.firstWhere(
      (e) => e.name == json['tool'],
      orElse: () => ToolType.encode,
    ),
    input: json['input'] as String,
    output: json['output'] as String,
    timestamp: DateTime.parse(json['timestamp'] as String),
  );
}

/// 翻译应用状态管理
class TranslateState extends ChangeNotifier {
  final _uuid = const Uuid();

  List<TranslateRecord> _history = [];
  List<TranslateRecord> get history => List.unmodifiable(_history);

  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  List<TranslateRecord> get filteredHistory {
    if (_searchQuery.isEmpty) return _history;
    return _history
        .where((r) =>
            r.input.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            r.output.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();
  }

  Future<void> init() async {
    final data = QingChengStorage.instance.getFamilyData<String>('translate_history');
    if (data != null) {
      final list = jsonDecode(data) as List;
      _history = list
          .map((e) => TranslateRecord.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    notifyListeners();
  }

  Future<void> _save() async {
    await QingChengStorage.instance.setFamilyData(
      'translate_history',
      jsonEncode(_history.map((e) => e.toJson()).toList()),
    );
  }

  void addRecord(ToolType tool, String input, String output) {
    _history.insert(
      0,
      TranslateRecord(
        id: _uuid.v4(),
        tool: tool,
        input: input,
        output: output,
        timestamp: DateTime.now(),
      ),
    );
    _save();
    notifyListeners();
  }

  void deleteRecord(String id) {
    _history.removeWhere((r) => r.id == id);
    _save();
    notifyListeners();
  }

  void setSearchQuery(String q) {
    _searchQuery = q;
    notifyListeners();
  }
}