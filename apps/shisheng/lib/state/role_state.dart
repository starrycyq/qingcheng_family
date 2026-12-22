import 'package:flutter/material.dart';
import 'package:storage/storage.dart';
import '../models/models.dart';

/// 角色状态（仅管角色切换，不持有业务数据）
class RoleState extends ChangeNotifier {
  UserRole _currentRole = UserRole.teacher;
  UserRole get currentRole => _currentRole;

  String get roleLabel => _currentRole.displayName;
  bool get isTeacher => _currentRole == UserRole.teacher;
  bool get isStudent => _currentRole == UserRole.student;

  Future<void> init() async {
    final storage = QingChengStorage.instance;
    final roleData = storage.getFamilyData<String>('shisheng_role');
    if (roleData != null) {
      _currentRole = roleData == 'student' ? UserRole.student : UserRole.teacher;
    }
    notifyListeners();
  }

  Future<void> switchRole() async {
    _currentRole = _currentRole.opposite;
    final storage = QingChengStorage.instance;
    await storage.setFamilyData('shisheng_role', _currentRole.name);
    notifyListeners();
  }
}
