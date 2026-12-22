import 'package:flutter/material.dart';
import '../core/business_core.dart';

/// 角色类型
enum RoleType {
  communicator, // 沟通师
  master,       // 大师
  editor,       // 精修师
}

/// 角色定义
class Role {
  final RoleType type;
  final String name;
  final String description;
  final IconData icon;
  final Color color;

  const Role({
    required this.type,
    required this.name,
    required this.description,
    required this.icon,
    required this.color,
  });

  static const List<Role> all = [
    Role(
      type: RoleType.communicator,
      name: '沟通师',
      description: '帮你梳理需求',
      icon: Icons.support_agent_rounded,
      color: BusinessColors.info,
    ),
    Role(
      type: RoleType.master,
      name: '大师',
      description: '疯狂输出',
      icon: Icons.theater_comedy_rounded,
      color: BusinessColors.primary,
    ),
    Role(
      type: RoleType.editor,
      name: '精修师',
      description: '精修文案',
      icon: Icons.auto_fix_high_rounded,
      color: BusinessColors.tech,
    ),
  ];
}
