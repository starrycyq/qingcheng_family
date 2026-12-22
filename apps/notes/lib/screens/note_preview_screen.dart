import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import '../models/content_block.dart';
import '../services/beautify_service.dart';
import '../state/notes_state.dart';
import 'block_editor_screen.dart';

/// 笔记预览/详情页面
class NotePreviewScreen extends StatefulWidget {
  final String noteId;

  const NotePreviewScreen({super.key, required this.noteId});

  @override
  State<NotePreviewScreen> createState() => _NotePreviewScreenState();
}

class _NotePreviewScreenState extends State<NotePreviewScreen> {
  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final state = context.watch<NotesState>();
    final note = state.notes.firstWhere(
      (n) => n.id == widget.noteId,
      orElse: () => throw Exception('Note not found'),
    );

    // 获取内容块：优先使用 blocks 字段，否则从 content 解析
    final blocks = note.blocks.isNotEmpty
        ? note.blocks
        : (note.content.isNotEmpty
              ? ContentBlock.parseContent(note.content)
              : <ContentBlock>[]);

    // 获取背景色：优先使用笔记颜色，如果没有则使用主题背景
    // 使用纯色背景，不透明
    final backgroundColor = note.color != NoteColor.defaultColor
        ? note.color.color
        : theme.backgroundColor;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(Icons.arrow_back_ios, color: theme.textPrimary),
        ),
        title: Text(
          '笔记详情',
          style: QTextStyles.titleMedium.copyWith(color: theme.textPrimary),
        ),
        actions: [
          // 一键复制按钮
          if (blocks.isNotEmpty || note.content.isNotEmpty)
            IconButton(
              onPressed: () => _copyContent(context, note, blocks),
              icon: Icon(Icons.copy, color: theme.textPrimary),
              tooltip: '复制内容',
            ),
          // 风格选择下拉菜单
          if (blocks.isNotEmpty)
            _buildStyleMenu(context, state, note, blocks, theme),
          // 编辑按钮
          IconButton(
            onPressed: () => _editNote(context),
            icon: Icon(Icons.edit, color: theme.textPrimary),
            tooltip: '编辑',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Container(
        color: backgroundColor,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 内容块预览（不单独显示标题，避免重复）
              if (blocks.isNotEmpty)
                ...() {
                  // 计算列表索引（只计算列表块）
                  var listCounter = 0;
                  return blocks.asMap().entries.map((entry) {
                    final block = entry.value;
                    if (block.type == BlockType.list) {
                      listCounter++;
                    }
                    return _buildBlockPreview(block, theme, listCounter);
                  });
                }()
              else if (note.content.isNotEmpty)
                // 纯文本内容
                Text(
                  note.content,
                  style: QTextStyles.bodyLarge.copyWith(
                    color: theme.textPrimary,
                    height: 1.8,
                  ),
                ),

              // 时间信息
              const SizedBox(height: 32),
              Row(
                children: [
                  Icon(Icons.access_time, size: 14, color: theme.textHint),
                  const SizedBox(width: 6),
                  Text(
                    '创建于 ${_formatDateTime(note.createdAt)}',
                    style: QTextStyles.bodySmall.copyWith(
                      color: theme.textHint,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(Icons.update, size: 14, color: theme.textHint),
                  const SizedBox(width: 6),
                  Text(
                    '更新于 ${_formatDateTime(note.updatedAt)}',
                    style: QTextStyles.bodySmall.copyWith(
                      color: theme.textHint,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 格式化日期时间
  String _formatDateTime(DateTime dt) {
    return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')} '
        '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }

  Widget _buildBlockPreview(
    ContentBlock block,
    QThemeData theme,
    int listIndex,
  ) {
    // 根据块类型构建不同的预览样式
    // 大标题居中，小标题左对齐，正文缩进2格，列表缩进4格
    switch (block.type) {
      case BlockType.heading1:
        // 大标题：居中显示
        return Padding(
          padding: const EdgeInsets.only(bottom: 20, top: 8),
          child: Center(
            child: Text(
              block.content,
              textAlign: TextAlign.center,
              style: QTextStyles.headlineSmall.copyWith(
                color: theme.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        );

      case BlockType.heading2:
        // 小标题：左对齐（默认）
        return Padding(
          padding: const EdgeInsets.only(bottom: 12, top: 16),
          child: Text(
            block.content,
            style: QTextStyles.titleLarge.copyWith(
              color: theme.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        );

      case BlockType.paragraph:
        // 正文：缩进2格（约32像素）
        return Padding(
          padding: const EdgeInsets.only(bottom: 16, left: 32),
          child: Text(
            block.content,
            style: _applyStyles(
              QTextStyles.bodyLarge.copyWith(
                color: theme.textPrimary,
                height: 1.8,
              ),
              block.styles,
            ),
          ),
        );

      case BlockType.list:
        // 列表：缩进4格（约64像素）
        return Padding(
          padding: const EdgeInsets.only(bottom: 8, left: 64),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$listIndex. ',
                style: QTextStyles.bodyLarge.copyWith(
                  color: theme.primaryColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Expanded(
                child: Text(
                  block.content,
                  style: _applyStyles(
                    QTextStyles.bodyLarge.copyWith(
                      color: theme.textPrimary,
                      height: 1.8,
                    ),
                    block.styles,
                  ),
                ),
              ),
            ],
          ),
        );
    }
  }

  TextStyle _applyStyles(TextStyle baseStyle, List<TextStyleType> styles) {
    var style = baseStyle;
    for (final s in styles) {
      switch (s) {
        case TextStyleType.bold:
          style = style.copyWith(fontWeight: FontWeight.bold);
        case TextStyleType.italic:
          style = style.copyWith(fontStyle: FontStyle.italic);
        case TextStyleType.underline:
          style = style.copyWith(decoration: TextDecoration.underline);
        case TextStyleType.wave:
          style = style.copyWith(
            decoration: TextDecoration.underline,
            decorationStyle: TextDecorationStyle.wavy,
          );
        case TextStyleType.highlight:
          style = style.copyWith(
            backgroundColor: Colors.yellow.withValues(alpha: 0.3),
          );
      }
    }
    return style;
  }

  /// 构建风格选择菜单
  Widget _buildStyleMenu(
    BuildContext context,
    NotesState state,
    Note note,
    List<ContentBlock> blocks,
    QThemeData theme,
  ) {
    final schemes = BeautifyService.colorSchemes;

    return PopupMenuButton<NoteColorScheme>(
      icon: Icon(Icons.palette, color: theme.primaryColor),
      tooltip: '选择风格',
      onSelected: (scheme) => _applyStyle(context, state, note, blocks, scheme),
      itemBuilder: (context) => schemes.map((scheme) {
        return PopupMenuItem<NoteColorScheme>(
          value: scheme,
          child: Row(
            children: [
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: scheme.primary,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                scheme.name,
                style: QTextStyles.bodyMedium.copyWith(
                  color: theme.textPrimary,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  /// 应用指定风格
  Future<void> _applyStyle(
    BuildContext context,
    NotesState state,
    Note note,
    List<ContentBlock> blocks,
    NoteColorScheme scheme,
  ) async {
    // 在 async 之前获取 scaffoldMessenger
    final scaffoldMessenger = ScaffoldMessenger.of(context);

    await Future.delayed(const Duration(milliseconds: 200));

    if (!mounted) return;

    // 根据 scheme 获取 NoteColor
    final NoteColor noteColor = _mapSchemeToNoteColor(scheme);

    // 只更新颜色，不修改内容结构！保持原有 blocks 不变
    await state.updateNote(note.id, color: noteColor);

    if (!mounted) return;

    scaffoldMessenger.showSnackBar(
      SnackBar(
        content: Text(
          '已应用「${scheme.name}」风格',
          style: QTextStyles.bodyMedium.copyWith(color: Colors.white),
        ),
        backgroundColor: scheme.primary,
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  /// 将配色方案映射到 NoteColor
  NoteColor _mapSchemeToNoteColor(NoteColorScheme scheme) {
    // 根据配色方案名称映射到 NoteColor
    return switch (scheme.name) {
      '清新' => NoteColor.green,
      '天空' => NoteColor.blue,
      '温暖' => NoteColor.orange,
      '浪漫' => NoteColor.purple,
      '樱桃' => NoteColor.pink,
      '海洋' => NoteColor.blue,
      '日落' => NoteColor.yellow,
      '石墨' => NoteColor.purple, // 石墨用紫色
      _ => NoteColor.blue, // 默认用天空蓝，不用透明
    };
  }

  void _editNote(BuildContext context) {
    Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => BlockEditorScreen(noteId: widget.noteId),
      ),
    );
  }

  /// 一键复制笔记内容
  void _copyContent(
    BuildContext context,
    Note note,
    List<ContentBlock> blocks,
  ) {
    final theme = QThemeProvider.of(context);

    // 构建复制文本
    final String textToCopy;
    if (blocks.isNotEmpty) {
      // 从 blocks 构建格式化文本
      final buffer = StringBuffer();
      for (var i = 0; i < blocks.length; i++) {
        final block = blocks[i];
        switch (block.type) {
          case BlockType.heading1:
            buffer.writeln(block.content);
            buffer.writeln(); // 标题后空一行
          case BlockType.heading2:
            buffer.writeln(block.content);
            buffer.writeln(); // 小标题后空一行
          case BlockType.paragraph:
            buffer.writeln('  ${block.content}'); // 正文缩进2格
            buffer.writeln();
          case BlockType.list:
            buffer.writeln('    $i. ${block.content}'); // 列表缩进4格
            buffer.writeln();
        }
      }
      textToCopy = buffer.toString().trim();
    } else {
      // 没有 blocks，使用 content
      textToCopy = note.content;
    }

    // 复制到剪贴板
    Clipboard.setData(ClipboardData(text: textToCopy));

    // 显示提示
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '内容已复制到剪贴板',
          style: QTextStyles.bodyMedium.copyWith(color: Colors.white),
        ),
        backgroundColor: theme.primaryColor,
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
