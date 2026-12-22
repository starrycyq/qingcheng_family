import 'dart:convert';

import 'package:flutter/material.dart';

/// 内容块类型
enum BlockType {
  heading1, // 大标题
  heading2, // 小标题
  paragraph, // 正文
  list, // 列表（支持自动编号）
}

/// 文本样式
enum TextStyleType {
  bold, // 粗体
  italic, // 斜体
  underline, // 下划线
  wave, // 波浪线
  highlight, // 高亮
}

/// 内容块模型
class ContentBlock {
  final String id;
  final BlockType type;
  final String content;
  final List<TextStyleType> styles;
  final int? listIndex; // 列表序号

  const ContentBlock({
    required this.id,
    required this.type,
    this.content = '',
    this.styles = const [],
    this.listIndex,
  });

  ContentBlock copyWith({
    String? content,
    List<TextStyleType>? styles,
    int? listIndex,
  }) {
    return ContentBlock(
      id: id,
      type: type,
      content: content ?? this.content,
      styles: styles ?? this.styles,
      listIndex: listIndex ?? this.listIndex,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type.name,
    'content': content,
    'styles': styles.map((s) => s.name).toList(),
    'listIndex': listIndex,
  };

  factory ContentBlock.fromJson(Map<String, dynamic> json) => ContentBlock(
    id: json['id'] as String,
    type: BlockType.values.firstWhere(
      (t) => t.name == json['type'],
      orElse: () => BlockType.paragraph,
    ),
    content: json['content'] as String? ?? '',
    styles:
        (json['styles'] as List<dynamic>?)
            ?.map(
              (s) => TextStyleType.values.firstWhere(
                (t) => t.name == s,
                orElse: () => TextStyleType.bold,
              ),
            )
            .toList() ??
        [],
    listIndex: json['listIndex'] as int?,
  );

  /// 获取块类型显示名称
  String get displayName {
    switch (type) {
      case BlockType.heading1:
        return '大标题';
      case BlockType.heading2:
        return '小标题';
      case BlockType.paragraph:
        return '正文';
      case BlockType.list:
        return '列表';
    }
  }

  /// 获取块类型图标
  IconData get icon {
    switch (type) {
      case BlockType.heading1:
        return Icons.title;
      case BlockType.heading2:
        return Icons.text_fields;
      case BlockType.paragraph:
        return Icons.article_outlined;
      case BlockType.list:
        return Icons.format_list_numbered;
    }
  }

  /// 创建新块
  factory ContentBlock.create(BlockType type, {int? listIndex}) {
    // 列表块默认添加 "1. " 前缀
    final initialContent = type == BlockType.list ? '1. ' : '';
    
    return ContentBlock(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: type,
      content: initialContent,
      listIndex: listIndex,
    );
  }

  /// 将块列表序列化为字符串
  static String serializeBlocks(List<ContentBlock> blocks) {
    final List<Map<String, dynamic>> jsonList = blocks
        .map((b) => b.toJson())
        .toList();
    return jsonEncode(jsonList);
  }

  /// 从字符串解析块列表
  static List<ContentBlock> parseContent(String content) {
    if (content.isEmpty) return [];

    try {
      // 尝试解析 JSON 格式
      final List<dynamic> jsonList = jsonDecode(content);
      return jsonList
          .map((json) => ContentBlock.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      // 如果不是 JSON，则作为纯文本处理，创建一个正文块
      return [
        ContentBlock(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          type: BlockType.paragraph,
          content: content,
        ),
      ];
    }
  }
}

/// 文本范围样式
class TextRangeStyle {
  final int start;
  final int end;
  final TextStyleType style;

  const TextRangeStyle({
    required this.start,
    required this.end,
    required this.style,
  });

  Map<String, dynamic> toJson() => {
    'start': start,
    'end': end,
    'style': style.name,
  };

  factory TextRangeStyle.fromJson(Map<String, dynamic> json) => TextRangeStyle(
    start: json['start'] as int,
    end: json['end'] as int,
    style: TextStyleType.values.firstWhere(
      (s) => s.name == json['style'],
      orElse: () => TextStyleType.bold,
    ),
  );
}
