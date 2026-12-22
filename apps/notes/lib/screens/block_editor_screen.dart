import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import '../models/content_block.dart';
import '../state/notes_state.dart';
import '../widgets/block_editor.dart';

/// 块级编辑器页面
class BlockEditorScreen extends StatefulWidget {
  final String? noteId;

  const BlockEditorScreen({super.key, this.noteId});

  @override
  State<BlockEditorScreen> createState() => _BlockEditorScreenState();
}

class _BlockEditorScreenState extends State<BlockEditorScreen> {
  late List<ContentBlock> _blocks;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _blocks = [];
    _initNote();
  }

  void _initNote() {
    if (widget.noteId != null) {
      final state = context.read<NotesState>();
      final note = state.notes.firstWhere(
        (n) => n.id == widget.noteId,
        orElse: () => throw Exception('Note not found'),
      );

      if (note.blocks.isNotEmpty) {
        _blocks = List.from(note.blocks);
      } else {
        // 兼容旧数据：从 content 创建块
        final titleBlock = note.title.isNotEmpty
            ? ContentBlock.create(
                BlockType.heading1,
              ).copyWith(content: note.title)
            : ContentBlock.create(BlockType.heading1);
        final contentBlock = note.content.isNotEmpty
            ? ContentBlock.create(
                BlockType.paragraph,
              ).copyWith(content: note.content)
            : ContentBlock.create(BlockType.paragraph);
        _blocks = [titleBlock, contentBlock];
      }
    } else {
      // 新建笔记：默认一个大标题块
      _blocks = [ContentBlock.create(BlockType.heading1)];
    }
    _isInitialized = true;
  }

  void _onBlocksChanged(List<ContentBlock> blocks) {
    setState(() => _blocks = blocks);
  }

  Future<void> _save() async {
    if (!_isInitialized) return;

    final state = context.read<NotesState>();

    if (widget.noteId != null) {
      await state.updateNoteBlocks(widget.noteId!, _blocks);
    } else {
      // 获取标题
      final titleBlock = _blocks.firstWhere(
        (b) => b.type == BlockType.heading1,
        orElse: () => _blocks.first,
      );
      final title = titleBlock.content.isEmpty ? '无标题' : titleBlock.content;
      final content = _blocks.map((b) => b.content).join('\n');

      // 新建笔记时也要保存 blocks 结构！
      await state.addNote(title, content, blocks: _blocks);
    }

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);

    return Scaffold(
      backgroundColor: theme.backgroundColor,
      appBar: AppBar(
        backgroundColor: theme.backgroundColor,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(Icons.arrow_back_ios, color: theme.textPrimary),
        ),
        title: Text(
          widget.noteId != null ? '编辑笔记' : '新建笔记',
          style: QTextStyles.titleMedium.copyWith(color: theme.textPrimary),
        ),
        actions: [
          // 保存按钮
          TextButton(
            onPressed: _save,
            child: Text(
              '完成',
              style: QTextStyles.bodyLarge.copyWith(
                color: theme.primaryColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: Column(
        children: [
          // 块编辑器
          Expanded(
            child: BlockEditor(
              blocks: _blocks,
              onChanged: _onBlocksChanged,
              noteColor: theme.primaryColor,
            ),
          ),
        ],
      ),
    );
  }
}
