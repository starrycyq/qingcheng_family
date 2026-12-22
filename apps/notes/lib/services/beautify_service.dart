import 'package:flutter/material.dart';
import '../models/content_block.dart';
import '../state/notes_state.dart';

/// 一键美化服务
/// 
/// 提供笔记美化和排版功能：
/// - 智能分析内容结构
/// - 自动分配颜色和样式
/// - 优化排版布局
class BeautifyService {
  
  /// 预置配色方案
  static final List<NoteColorScheme> _colorSchemes = [
    // 清新绿
    NoteColorScheme(
      name: '清新',
      primary: const Color(0xFF4CAF50),
      secondary: const Color(0xFF81C784),
      background: const Color(0xFFE8F5E9),
      accent: const Color(0xFF2E7D32),
    ),
    // 天空蓝
    NoteColorScheme(
      name: '天空',
      primary: const Color(0xFF2196F3),
      secondary: const Color(0xFF64B5F6),
      background: const Color(0xFFE3F2FD),
      accent: const Color(0xFF1565C0),
    ),
    // 温暖橙
    NoteColorScheme(
      name: '温暖',
      primary: const Color(0xFFFF9800),
      secondary: const Color(0xFFFFB74D),
      background: const Color(0xFFFFF3E0),
      accent: const Color(0xFFE65100),
    ),
    // 浪漫紫
    NoteColorScheme(
      name: '浪漫',
      primary: const Color(0xFF9C27B0),
      secondary: const Color(0xFFBA68C8),
      background: const Color(0xFFF3E5F5),
      accent: const Color(0xFF6A1B9A),
    ),
    // 樱桃红
    NoteColorScheme(
      name: '樱桃',
      primary: const Color(0xFFE91E63),
      secondary: const Color(0xFFF06292),
      background: const Color(0xFFFCE4EC),
      accent: const Color(0xFFC2185B),
    ),
    // 海洋青
    NoteColorScheme(
      name: '海洋',
      primary: const Color(0xFF009688),
      secondary: const Color(0xFF4DB6AC),
      background: const Color(0xFFE0F2F1),
      accent: const Color(0xFF00695C),
    ),
    // 日落黄
    NoteColorScheme(
      name: '日落',
      primary: const Color(0xFFFFC107),
      secondary: const Color(0xFFFFD54F),
      background: const Color(0xFFFFF8E1),
      accent: const Color(0xFFFF6F00),
    ),
    // 石墨灰
    NoteColorScheme(
      name: '石墨',
      primary: const Color(0xFF607D8B),
      secondary: const Color(0xFF90A4AE),
      background: const Color(0xFFECEFF1),
      accent: const Color(0xFF37474F),
    ),
  ];

  /// 根据内容智能选择配色方案
  static NoteColorScheme _selectScheme(String content) {
    // 基于内容哈希选择配色，确保同一内容总是得到相同配色
    final hash = content.hashCode.abs();
    return _colorSchemes[hash % _colorSchemes.length];
  }

  /// 一键美化笔记
  /// 
  /// 返回美化后的块列表和选中的颜色
  static BeautifyResult beautify(List<ContentBlock> blocks) {
    if (blocks.isEmpty) {
      return BeautifyResult(
        blocks: [ContentBlock.create(BlockType.heading1)],
        color: NoteColor.defaultColor,
        scheme: _colorSchemes.first,
      );
    }

    // 合并所有内容用于分析
    final fullContent = blocks.map((b) => b.content).join(' ');
    
    // 选择配色方案
    final scheme = _selectScheme(fullContent);
    
    // 根据内容长度和结构智能选择笔记颜色
    final NoteColor noteColor = _mapSchemeToNoteColor(scheme);
    
    // 优化块结构
    final optimizedBlocks = _optimizeBlocks(blocks, scheme);
    
    return BeautifyResult(
      blocks: optimizedBlocks,
      color: noteColor,
      scheme: scheme,
    );
  }

  /// 将配色方案映射到 NoteColor
  static NoteColor _mapSchemeToNoteColor(NoteColorScheme scheme) {
    // 根据主色调选择最接近的 NoteColor
    final hue = HSLColor.fromColor(scheme.primary).hue;
    
    if (hue >= 0 && hue < 30) return NoteColor.red;
    if (hue >= 30 && hue < 60) return NoteColor.orange;
    if (hue >= 60 && hue < 90) return NoteColor.yellow;
    if (hue >= 90 && hue < 150) return NoteColor.green;
    if (hue >= 150 && hue < 210) return NoteColor.blue;
    if (hue >= 210 && hue < 270) return NoteColor.purple;
    if (hue >= 270 && hue < 330) return NoteColor.pink;
    return NoteColor.defaultColor;
  }

  /// 优化块结构
  static List<ContentBlock> _optimizeBlocks(
    List<ContentBlock> blocks,
    NoteColorScheme scheme,
  ) {
    final result = <ContentBlock>[];
    
    for (var i = 0; i < blocks.length; i++) {
      final block = blocks[i];
      
      // 清理空块
      if (block.content.trim().isEmpty) continue;
      
      // 第一个块必须是标题
      if (i == 0 && block.type != BlockType.heading1) {
        result.add(ContentBlock.create(BlockType.heading1).copyWith(content: block.content));
        continue;
      }
      
      // 检测并转换列表
      final optimized = _detectAndConvertList(block);
      
      // 应用智能样式
      final styled = _applySmartStyles(optimized, scheme, i);
      
      result.add(styled);
    }
    
    // 确保至少有一个块
    if (result.isEmpty) {
      result.add(ContentBlock.create(BlockType.heading1));
    }
    
    return result;
  }

  /// 检测并转换列表
  static ContentBlock _detectAndConvertList(ContentBlock block) {
    final lines = block.content.split('\n');
    
    // 检测是否包含列表特征
    final hasBulletPoints = lines.any((line) => 
      line.trim().startsWith('•') || 
      line.trim().startsWith('-') ||
      line.trim().startsWith('*')
    );
    
    final hasNumberedPoints = lines.any((line) => 
      RegExp(r'^\d+[.、]').hasMatch(line.trim())
    );
    
    if ((hasBulletPoints || hasNumberedPoints) && block.type != BlockType.list) {
      // 清理列表标记并转换
      final cleanedContent = lines.map((line) {
        return line.trim()
          .replaceAll(RegExp(r'^[•\-\*]\s*'), '')
          .replaceAll(RegExp(r'^\d+[.、]\s*'), '');
      }).join('\n');
      
      return block.copyWith(
        content: cleanedContent,
      );
    }
    
    return block;
  }

  /// 应用智能样式
  static ContentBlock _applySmartStyles(
    ContentBlock block,
    NoteColorScheme scheme,
    int index,
  ) {
    final styles = <TextStyleType>[];
    
    // 标题块：根据层级应用不同样式
    if (block.type == BlockType.heading1) {
      // 主标题可以加粗
      if (!styles.contains(TextStyleType.bold)) {
        styles.add(TextStyleType.bold);
      }
    }
    
    // 关键内容检测：包含"重要"、"注意"等关键词
    final keywords = ['重要', '注意', '关键', '核心', '必须', '务必'];
    if (keywords.any((k) => block.content.contains(k))) {
      if (!styles.contains(TextStyleType.highlight)) {
        styles.add(TextStyleType.highlight);
      }
    }
    
    // 强调内容检测：包含引号的内容
    if (block.content.contains('"') || block.content.contains('「')) {
      if (!styles.contains(TextStyleType.italic)) {
        styles.add(TextStyleType.italic);
      }
    }
    
    return block.copyWith(styles: styles);
  }

  /// 获取所有配色方案预览
  static List<NoteColorScheme> get colorSchemes => List.unmodifiable(_colorSchemes);
}

/// 配色方案
class NoteColorScheme {
  final String name;
  final Color primary;
  final Color secondary;
  final Color background;
  final Color accent;

  const NoteColorScheme({
    required this.name,
    required this.primary,
    required this.secondary,
    required this.background,
    required this.accent,
  });
}

/// 美化结果
class BeautifyResult {
  final List<ContentBlock> blocks;
  final NoteColor color;
  final NoteColorScheme scheme;

  const BeautifyResult({
    required this.blocks,
    required this.color,
    required this.scheme,
  });
}
