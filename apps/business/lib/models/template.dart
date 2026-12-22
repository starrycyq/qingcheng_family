import 'package:flutter/material.dart';

// 文案模板模型
//
// 用于存储和管理各种文案模板

/// 模板类别
enum TemplateCategory {
  moments('朋友圈', Icons.camera_alt_rounded),
  xiaohongshu('小红书', Icons.book_rounded),
  douyin('抖音/快手', Icons.music_note_rounded),
  ecommerce('电商文案', Icons.shopping_cart_rounded),
  brand('品牌故事', Icons.domain_rounded),
  marketing('营销推广', Icons.campaign_rounded),
  greeting('节日祝福', Icons.celebration_rounded),
  workplace('职场沟通', Icons.work_rounded),
  love('情感表达', Icons.favorite_rounded),
  funny('搞笑段子', Icons.sentiment_very_satisfied_rounded),
  ;

  final String name;
  final IconData icon;

  const TemplateCategory(this.name, this.icon);
}

/// 文案模板数据模型
class CopywritingTemplate {
  final String id;
  final String title;
  final String description;
  final TemplateCategory category;
  final String prompt; // 发送给 LLM 的提示词
  final String example; // 示例输出
  final List<String> tags;
  final int usageCount; // 使用次数
  final double rating; // 评分

  const CopywritingTemplate({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.prompt,
    required this.example,
    required this.tags,
    this.usageCount = 0,
    this.rating = 0.0,
  });

  /// 创建副本并更新使用次数
  CopywritingTemplate copyWith({
    String? id,
    String? title,
    String? description,
    TemplateCategory? category,
    String? prompt,
    String? example,
    List<String>? tags,
    int? usageCount,
    double? rating,
  }) {
    return CopywritingTemplate(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      prompt: prompt ?? this.prompt,
      example: example ?? this.example,
      tags: tags ?? this.tags,
      usageCount: usageCount ?? this.usageCount,
      rating: rating ?? this.rating,
    );
  }

  /// 增加使用次数
  CopywritingTemplate incrementUsage() {
    return copyWith(usageCount: usageCount + 1);
  }

  /// 更新评分
  CopywritingTemplate updateRating(double newRating) {
    // 简单平均
    final totalRatings = usageCount > 0 ? usageCount : 1;
    final updatedRating = ((rating * (totalRatings - 1)) + newRating) / totalRatings;
    return copyWith(rating: updatedRating);
  }
}
