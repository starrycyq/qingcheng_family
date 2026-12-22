import '../models/template.dart';
import '../services/template_loader.dart';

/// 文案模板库
/// 
/// 收集了网上流行的文案模板，涵盖多种场景
/// 总计 1800+ 个模板
class TemplateLibrary {
  TemplateLibrary._();

  static List<CopywritingTemplate>? _allTemplates;

  /// 获取所有模板（异步加载）
  static Future<List<CopywritingTemplate>> getAllTemplates() async {
    _allTemplates ??= await TemplateLoader.loadAllTemplates();
    return _allTemplates!;
  }

  /// 根据类别获取模板
  static Future<List<CopywritingTemplate>> getTemplatesByCategory(TemplateCategory category) async {
    final all = await getAllTemplates();
    return all.where((t) => t.category == category).toList();
  }

  /// 获取免费模板（全部免费）
  static Future<List<CopywritingTemplate>> getFreeTemplates() async {
    return getAllTemplates();
  }

  /// 根据 ID 获取模板
  static Future<CopywritingTemplate?> getTemplateById(String id) async {
    final all = await getAllTemplates();
    try {
      return all.firstWhere((t) => t.id == id);
    } catch (e) {
      return null;
    }
  }

  /// 获取模板数量
  static Future<int> getTemplateCount() async {
    final all = await getAllTemplates();
    return all.length;
  }

  /// 按类别统计模板数量
  static Future<Map<String, int>> getStatsByCategory() async {
    final all = await getAllTemplates();
    final stats = <String, int>{};
    
    for (var template in all) {
      final categoryName = template.category.name;
      stats[categoryName] = (stats[categoryName] ?? 0) + 1;
    }
    
    return stats;
  }
}
