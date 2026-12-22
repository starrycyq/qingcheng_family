import 'package:flutter/material.dart';
import 'package:design/design.dart';
import 'modern_article_card.dart';

/// Markdown 内容到卡片的转换器
///
/// 将 Markdown 格式的文章内容转换为视觉化的卡片展示
/// 支持多种卡片类型：标题、副标题、列表、表格、提示、警告、总结等
class MarkdownToCardConverter {
  /// 将 Markdown 内容转换为卡片列表
  static List<Widget> convertToCards(String content, BuildContext context) {
    final theme = Theme.of(context).extension<QThemeData>();
    final cards = <Widget>[];

    final lines = content.split('\n');
    final sections = _parseSections(lines);

    for (final section in sections) {
      if (section.type == MarkdownSectionType.title) {
        cards.add(_buildTitleCard(section, theme));
      } else if (section.type == MarkdownSectionType.subtitle) {
        cards.add(_buildSubtitleCard(section, theme));
      } else if (section.type == MarkdownSectionType.tips) {
        cards.add(_buildTipsCard(section, theme));
      } else if (section.type == MarkdownSectionType.warning) {
        cards.add(_buildWarningCard(section, theme));
      } else if (section.type == MarkdownSectionType.summary) {
        cards.add(_buildSummaryCard(section, theme));
      } else if (section.type == MarkdownSectionType.conclusion) {
        cards.add(_buildConclusionCard(section, theme));
      } else if (section.type == MarkdownSectionType.list) {
        cards.add(_buildListCard(section, theme));
      } else if (section.type == MarkdownSectionType.table) {
        cards.add(_buildTableCard(section, theme));
      } else if (section.type == MarkdownSectionType.quote) {
        cards.add(_buildQuoteCard(section, theme));
      } else if (section.type == MarkdownSectionType.content) {
        cards.add(_buildContentCard(section, theme));
      }
    }

    return cards;
  }

  /// 解析 Markdown 内容为多个部分
  static List<MarkdownSection> _parseSections(List<String> lines) {
    final sections = <MarkdownSection>[];
    MarkdownSection? currentSection;
    final buffer = <String>[];

    void saveCurrentSection() {
      if (currentSection != null) {
        currentSection.content = buffer.join('\n');
        sections.add(currentSection);
        buffer.clear();
      }
    }

    for (int i = 0; i < lines.length; i++) {
      final line = lines[i];

      // 一级标题
      if (line.startsWith('# ')) {
        saveCurrentSection();
        currentSection = MarkdownSection(
          type: MarkdownSectionType.title,
          title: line.substring(2),
        );
      }
      // 二级标题
      else if (line.startsWith('## ')) {
        saveCurrentSection();
        final title = line.substring(3);

        // 检测是否为特殊类型
        if (_isTipsTitle(title)) {
          currentSection = MarkdownSection(
            type: MarkdownSectionType.tips,
            title: title,
          );
        } else if (_isWarningTitle(title)) {
          currentSection = MarkdownSection(
            type: MarkdownSectionType.warning,
            title: title,
          );
        } else if (_isSummaryTitle(title)) {
          currentSection = MarkdownSection(
            type: MarkdownSectionType.summary,
            title: title,
          );
        } else {
          currentSection = MarkdownSection(
            type: MarkdownSectionType.subtitle,
            title: title,
          );
        }
      }
      // 引用块（可能是一句话总结）
      else if (line.startsWith('> ')) {
        if (currentSection?.type != MarkdownSectionType.quote) {
          saveCurrentSection();
          currentSection = MarkdownSection(
            type: MarkdownSectionType.quote,
            title: '总结',
          );
        }
        buffer.add(line.substring(2));
      }
      // 表格
      else if (line.startsWith('|')) {
        if (currentSection?.type != MarkdownSectionType.table) {
          saveCurrentSection();
          currentSection = MarkdownSection(
            type: MarkdownSectionType.table,
            title: '对比',
          );
        }
        buffer.add(line);
      }
      // 列表
      else if (line.startsWith('- ') || line.startsWith('* ')) {
        if (currentSection?.type != MarkdownSectionType.list) {
          saveCurrentSection();
          currentSection = MarkdownSection(
            type: MarkdownSectionType.list,
            title: '要点',
          );
        }
        buffer.add(line.substring(2));
      }
      // 空行
      else if (line.trim().isEmpty) {
        continue;
      }
      // 普通内容
      else {
        currentSection ??= MarkdownSection(
          type: MarkdownSectionType.content,
          title: '说明',
        );
        buffer.add(line);
      }
    }

    saveCurrentSection();
    return sections;
  }

  /// 检测是否为提示类标题
  static bool _isTipsTitle(String title) {
    final lowerTitle = title.toLowerCase();
    return lowerTitle.contains('技巧') ||
        lowerTitle.contains('小贴士') ||
        lowerTitle.contains('提示') ||
        lowerTitle.contains('建议') ||
        lowerTitle.contains('tip') ||
        lowerTitle.contains('省钱');
  }

  /// 检测是否为警告类标题
  static bool _isWarningTitle(String title) {
    final lowerTitle = title.toLowerCase();
    return lowerTitle.contains('注意') ||
        lowerTitle.contains('警告') ||
        lowerTitle.contains('安全') ||
        lowerTitle.contains('提醒') ||
        lowerTitle.contains('warning') ||
        lowerTitle.contains('别');
  }

  /// 检测是否为总结类标题
  static bool _isSummaryTitle(String title) {
    final lowerTitle = title.toLowerCase();
    return lowerTitle.contains('总结') ||
        lowerTitle.contains('结论') ||
        lowerTitle.contains('一句话');
  }

  /// 构建标题卡片
  static Widget _buildTitleCard(MarkdownSection section, QThemeData? theme) {
    return ConceptCard(
      concept: section.title,
      explanation: section.content,
      colors: const [Color(0xFFF59E0B), Color(0xFFEF4444)],
    );
  }

  /// 构建副标题卡片
  static Widget _buildSubtitleCard(MarkdownSection section, QThemeData? theme) {
    return ModernArticleCard(
      title: section.title,
      content: _buildFormattedContent(section.content, theme),
      icon: Icons.arrow_forward_ios,
      iconColors: [
        theme?.primaryColor ?? Colors.blue,
        theme?.secondaryColor ?? Colors.purple,
      ],
    );
  }

  /// 构建提示卡片
  static Widget _buildTipsCard(MarkdownSection section, QThemeData? theme) {
    final lines = section.content
        .split('\n')
        .where((s) => s.trim().isNotEmpty)
        .toList();

    // 如果有列表内容，使用列表展示
    if (lines.length > 1) {
      return TipsCard(title: section.title, tips: lines);
    }

    return TipsCard(title: section.title, content: section.content);
  }

  /// 构建警告卡片
  static Widget _buildWarningCard(MarkdownSection section, QThemeData? theme) {
    final lines = section.content
        .split('\n')
        .where((s) => s.trim().isNotEmpty)
        .toList();

    // 如果有列表内容，使用列表展示
    if (lines.length > 1) {
      return WarningCard(title: section.title, warnings: lines);
    }

    return WarningCard(title: section.title, content: section.content);
  }

  /// 构建总结卡片 - 使用高亮渐变样式
  static Widget _buildSummaryCard(MarkdownSection section, QThemeData? theme) {
    return HighlightSummaryCard(
      title: section.title,
      summary: section.content,
      gradientColors: [
        theme?.primaryColor ?? const Color(0xFF6366F1),
        theme?.secondaryColor ?? const Color(0xFF8B5CF6),
      ],
    );
  }

  /// 构建结论卡片
  static Widget _buildConclusionCard(
    MarkdownSection section,
    QThemeData? theme,
  ) {
    return SummaryCard(
      title: '总结',
      summary: section.content,
      colors: [
        theme?.primaryColor ?? Colors.blue,
        theme?.secondaryColor ?? Colors.purple,
      ],
    );
  }

  /// 构建列表卡片
  static Widget _buildListCard(MarkdownSection section, QThemeData? theme) {
    final points = section.content
        .split('\n')
        .where((s) => s.trim().isNotEmpty)
        .toList();
    return PointsCard(
      title: section.title.isNotEmpty ? section.title : '要点',
      points: points,
      colors: const [Color(0xFF10B981), Color(0xFF3B82F6)],
    );
  }

  /// 构建表格卡片
  static Widget _buildTableCard(MarkdownSection section, QThemeData? theme) {
    final rows = section.content
        .split('\n')
        .where((s) => s.trim().isNotEmpty)
        .toList();
    if (rows.isEmpty) {
      return const SizedBox.shrink();
    }

    final headers = rows.first
        .split('|')
        .where((s) => s.trim().isNotEmpty)
        .toList();
    final dataRows = rows.skip(2).map((row) {
      return row.split('|').where((s) => s.trim().isNotEmpty).toList();
    }).toList();

    final comparison = <String, List<String>>{};
    for (var i = 0; i < headers.length; i++) {
      final values = <String>[];
      for (final row in dataRows) {
        if (i < row.length) {
          values.add(row[i]);
        }
      }
      comparison[headers[i]] = values;
    }

    return ComparisonCard(
      title: section.title.isNotEmpty ? section.title : '对比',
      comparison: comparison,
      colors: const [Color(0xFF6366F1), Color(0xFF8B5CF6)],
    );
  }

  /// 构建引用卡片
  static Widget _buildQuoteCard(MarkdownSection section, QThemeData? theme) {
    return SummaryCard(
      title: '引用',
      summary: section.content,
      colors: [
        theme?.primaryColor ?? Colors.blue,
        theme?.secondaryColor ?? Colors.purple,
      ],
    );
  }

  /// 构建内容卡片
  static Widget _buildContentCard(MarkdownSection section, QThemeData? theme) {
    return ModernArticleCard(
      title: section.title,
      content: _buildFormattedContent(section.content, theme),
      icon: Icons.info_outline,
      iconColors: const [Color(0xFF64748B), Color(0xFF475569)],
    );
  }

  /// 构建格式化内容
  static Widget _buildFormattedContent(String content, QThemeData? theme) {
    // 处理加粗文本 **text**
    final parts = <InlineSpan>[];
    final boldRegex = RegExp(r'\*\*(.+?)\*\*');

    int currentIndex = 0;
    for (final match in boldRegex.allMatches(content)) {
      // 添加普通文本
      if (match.start > currentIndex) {
        parts.add(
          TextSpan(
            text: content.substring(currentIndex, match.start),
            style: TextStyle(
              fontSize: 15,
              color: theme?.textPrimary,
              height: 1.6,
            ),
          ),
        );
      }

      // 添加加粗文本
      parts.add(
        TextSpan(
          text: match.group(1),
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: theme?.primaryColor,
            height: 1.6,
          ),
        ),
      );

      currentIndex = match.end;
    }

    // 添加剩余文本
    if (currentIndex < content.length) {
      parts.add(
        TextSpan(
          text: content.substring(currentIndex),
          style: TextStyle(
            fontSize: 15,
            color: theme?.textPrimary,
            height: 1.6,
          ),
        ),
      );
    }

    if (parts.isEmpty) {
      return Text(
        content,
        style: TextStyle(
          fontSize: 15,
          height: 1.6,
          color: theme?.textPrimary ?? Colors.black87,
        ),
      );
    }

    return RichText(text: TextSpan(children: parts));
  }
}

/// Markdown 部分类型
enum MarkdownSectionType {
  title,
  subtitle,
  conclusion,
  list,
  table,
  quote,
  content,
  tips,
  warning,
  summary,
}

/// Markdown 部分
class MarkdownSection {
  MarkdownSectionType type;
  String title;
  String content;

  MarkdownSection({required this.type, required this.title, this.content = ''});
}
