import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:storage/storage.dart';

/// 快捷方式类型
enum ShortcutType {
  call('电话', Icons.call, '快速拨号'),
  sms('短信', Icons.sms, '快捷短信'),
  contact('联系人', Icons.contacts, '常用联系人'),
  app('应用', Icons.apps, '快捷启动'),
  setting('设置', Icons.settings, '系统设置'),
  wifi('WiFi', Icons.wifi, 'WiFi开关'),
  bluetooth('蓝牙', Icons.bluetooth, '蓝牙开关'),
  flashlight('手电', Icons.lightbulb, '闪光灯');

  final String label;
  final IconData icon;
  final String description;
  const ShortcutType(this.label, this.icon, this.description);
}

/// 快捷方式
class Shortcut {
  final String id;
  final String name;
  final ShortcutType type;
  final String? target;
  final String? subtitle;

  const Shortcut({
    required this.id,
    required this.name,
    required this.type,
    this.target,
    this.subtitle,
  });

  factory Shortcut.fromJson(Map<String, dynamic> json) => Shortcut(
    id: json['id'] as String,
    name: json['name'] as String,
    type: ShortcutType.values.byName(json['type'] as String),
    target: json['target'] as String?,
    subtitle: json['subtitle'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'id': id, 'name': name, 'type': type.name,
    'target': target, 'subtitle': subtitle,
  };
}

/// MyPhone 状态
class ShortcutState extends ChangeNotifier {
  ShortcutState();

  List<Shortcut> _shortcuts = [];
  List<Shortcut> get shortcuts => List.unmodifiable(_shortcuts);

  Future<void> init() async {
    final data = QingChengStorage.instance.getFamilyData<String>('myphone_shortcuts');
    if (data != null) {
      final list = jsonDecode(data) as List;
      _shortcuts = list.map((e) => Shortcut.fromJson(e as Map<String, dynamic>)).toList();
    } else {
      // 首次使用，加载预设快捷方式
      _shortcuts = const [
        Shortcut(id: '1', name: '打电话', type: ShortcutType.call, subtitle: '快速拨号'),
        Shortcut(id: '2', name: '发短信', type: ShortcutType.sms, subtitle: '快捷短信'),
        Shortcut(id: '3', name: 'WiFi', type: ShortcutType.wifi, subtitle: '开关'),
        Shortcut(id: '4', name: '蓝牙', type: ShortcutType.bluetooth, subtitle: '开关'),
        Shortcut(id: '5', name: '手电筒', type: ShortcutType.flashlight, subtitle: '开关'),
        Shortcut(id: '6', name: '系统设置', type: ShortcutType.setting, subtitle: '打开设置'),
      ];
      await _save();
    }
    notifyListeners();
  }

  Future<void> _save() async {
    await QingChengStorage.instance.setFamilyData(
      'myphone_shortcuts',
      jsonEncode(_shortcuts.map((e) => e.toJson()).toList()),
    );
  }

  void addShortcut(Shortcut shortcut) {
    _shortcuts.add(shortcut);
    _save();
    notifyListeners();
  }

  void removeShortcut(String id) {
    _shortcuts.removeWhere((s) => s.id == id);
    _save();
    notifyListeners();
  }
}
