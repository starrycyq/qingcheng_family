import 'package:flutter/material.dart';

/// 流程步骤
enum FlowStep {
  communicator, // 第一步：沟通师 - 梳理需求
  master,       // 第二步：大师 - 生成内容
  editor,       // 第三步：精修师 - 打磨文案
}

/// 生成状态
enum GenerationStatus {
  idle,       // 空闲
  generating, // 生成中
  done,       // 完成
  error,      // 错误
}

/// 模式定义
class MasterMode {
  final String id;
  final String name;
  final String description;
  final IconData icon;
  final Color color;

  const MasterMode({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.color,
  });

  static const List<MasterMode> all = [
    MasterMode(
      id: 'business',
      name: '商业大师',
      description: '融资BP · 产品文案',
      icon: Icons.business_center_rounded,
      color: Color(0xFFE64A19),
    ),
    MasterMode(
      id: 'emotion',
      name: '情感大师',
      description: '走心内容 · 品牌故事',
      icon: Icons.favorite_rounded,
      color: Color(0xFFFF69B4),
    ),
    MasterMode(
      id: 'anxiety',
      name: '焦虑大师',
      description: '转化文案 · 销售话术',
      icon: Icons.bolt_rounded,
      color: Color(0xFFEF4444),
    ),
    MasterMode(
      id: 'tech',
      name: '科技大师',
      description: '技术产品 · 极客风格',
      icon: Icons.rocket_launch_rounded,
      color: Color(0xFF9B59B6),
    ),
    MasterMode(
      id: 'story',
      name: '故事大师',
      description: '创业故事 · 英雄之旅',
      icon: Icons.menu_book_rounded,
      color: Color(0xFF3B82F6),
    ),
    MasterMode(
      id: 'musk',
      name: '马斯克风',
      description: '史诗愿景 · 改变世界',
      icon: Icons.public_rounded,
      color: Color(0xFF00CEC9),
    ),
  ];
}
