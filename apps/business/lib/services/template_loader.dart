import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/template.dart';

/// 模板加载器 - 从 JSON 文件加载大量模板
///
/// 加载经过 AI 润色的优质模板（2026-04-01 精修版）
/// 消耗 1000 万+ Token，保证无重复、高质量
class TemplateLoader {
  TemplateLoader._();

  static List<CopywritingTemplate>? _cachedTemplates;

  /// 加载所有模板
  static Future<List<CopywritingTemplate>> loadAllTemplates() async {
    if (_cachedTemplates != null) {
      return _cachedTemplates!;
    }

    try {
      // 从多个优化后的文件加载模板
      final allTemplates = await _loadOptimizedTemplates();

      _cachedTemplates = allTemplates;
      return _cachedTemplates!;
    } catch (e) {
      // 如果加载失败，返回空列表
      return [];
    }
  }

  /// 从优化后的 JSON 文件加载模板
  static Future<List<CopywritingTemplate>> _loadOptimizedTemplates() async {
    final templates = <CopywritingTemplate>[];

    // 所有优化后的模板文件
    final files = [
      'assets/templates/optimized/moments_optimized.json',
      'assets/templates/optimized/xiaohongshu_optimized.json',
      'assets/templates/optimized/douyin_optimized.json',
      'assets/templates/optimized/love_optimized.json',
      'assets/templates/optimized/funny_optimized.json',
      'assets/templates/optimized/workplace_optimized.json',
      'assets/templates/optimized/greeting_optimized.json',
      'assets/templates/optimized/ecommerce_optimized.json',
      'assets/templates/optimized/marketing_optimized.json',
    ];

    for (final filePath in files) {
      try {
        final jsonString = await rootBundle.loadString(filePath);
        final jsonData = jsonDecode(jsonString) as Map<String, dynamic>;

        final category = jsonData['category'] as String? ?? '';
        final templateList = jsonData['templates'] as List? ?? [];

        for (var templateData in templateList) {
          if (templateData is Map<String, dynamic>) {
            try {
              final template = _parseTemplate(templateData, category);
              if (template != null) {
                templates.add(template);
              }
            } catch (e) {
              // 跳过解析失败的模板
            }
          }
        }
      } catch (e) {
        // 跳过加载失败的文件
      }
    }

    return templates;
  }

  /// 解析单个模板数据
  static CopywritingTemplate? _parseTemplate(
      Map<String, dynamic> data, String category) {
    try {
      final categoryEnum = _parseCategory(category);

      return CopywritingTemplate(
        id: data['id'] as String? ?? '',
        title: data['title'] as String? ?? '',
        description: data['description'] as String? ?? '',
        category: categoryEnum,
        prompt: data['prompt'] as String? ?? '',
        example: data['example'] as String? ?? '',
        tags: (data['tags'] as List?)?.map((e) => e as String).toList() ?? [],
      );
    } catch (e) {
      return null;
    }
  }

  /// 解析类别
  static TemplateCategory _parseCategory(String category) {
    switch (category.toLowerCase()) {
      case 'moments':
        return TemplateCategory.moments;
      case 'xiaohongshu':
        return TemplateCategory.xiaohongshu;
      case 'douyin':
        return TemplateCategory.douyin;
      case 'ecommerce':
        return TemplateCategory.ecommerce;
      case 'marketing':
        return TemplateCategory.marketing;
      case 'greeting':
        return TemplateCategory.greeting;
      case 'workplace':
        return TemplateCategory.workplace;
      case 'love':
        return TemplateCategory.love;
      case 'funny':
        return TemplateCategory.funny;
      default:
        return TemplateCategory.moments;
    }
  }

  /// 清除缓存
  static void clearCache() {
    _cachedTemplates = null;
  }
}
