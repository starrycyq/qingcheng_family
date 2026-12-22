import 'package:flutter/material.dart';
import 'package:design/design.dart';
import '../models/content_block.dart';

/// 块级编辑器组件
class BlockEditor extends StatefulWidget {
  final List<ContentBlock> blocks;
  final Function(List<ContentBlock>) onChanged;
  final Color noteColor;

  const BlockEditor({
    super.key,
    required this.blocks,
    required this.onChanged,
    required this.noteColor,
  });

  @override
  State<BlockEditor> createState() => _BlockEditorState();
}

class _BlockEditorState extends State<BlockEditor> {
  late List<ContentBlock> _blocks;
  final Map<String, TextEditingController> _controllers = {};
  final Map<String, FocusNode> _focusNodes = {};

  @override
  void initState() {
    super.initState();
    _blocks = List.from(widget.blocks);
    if (_blocks.isEmpty) {
      _addBlock(BlockType.heading1);
    }
    _initControllers();
  }

  void _initControllers() {
    for (final block in _blocks) {
      _controllers[block.id] = TextEditingController(text: block.content);
      _focusNodes[block.id] = FocusNode();
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    for (final node in _focusNodes.values) {
      node.dispose();
    }
    super.dispose();
  }

  void _addBlock(BlockType type) {
    final newBlock = ContentBlock.create(type);
    setState(() {
      _blocks.add(newBlock);
      _controllers[newBlock.id] = TextEditingController();
      _focusNodes[newBlock.id] = FocusNode();
    });
    widget.onChanged(_blocks);

    // 自动聚焦到新块
    Future.delayed(const Duration(milliseconds: 100), () {
      _focusNodes[newBlock.id]?.requestFocus();
    });
  }

  void _removeBlock(String id) {
    final index = _blocks.indexWhere((b) => b.id == id);
    if (index < 0) return;

    setState(() {
      _controllers[id]?.dispose();
      _focusNodes[id]?.dispose();
      _controllers.remove(id);
      _focusNodes.remove(id);
      _blocks.removeAt(index);

      // 如果删除后没有块了，自动创建一个正文块
      if (_blocks.isEmpty) {
        final newBlock = ContentBlock.create(BlockType.paragraph);
        _blocks.add(newBlock);
        _controllers[newBlock.id] = TextEditingController();
        _focusNodes[newBlock.id] = FocusNode();
      }
    });
    widget.onChanged(_blocks);
  }

  void _updateBlockContent(String id, String content) {
    final index = _blocks.indexWhere((b) => b.id == id);
    if (index < 0) return;

    setState(() {
      _blocks[index] = _blocks[index].copyWith(content: content);
    });
    widget.onChanged(_blocks);
  }

  void _updateBlockStyles(String id, List<TextStyleType> styles) {
    final index = _blocks.indexWhere((b) => b.id == id);
    if (index < 0) return;

    setState(() {
      _blocks[index] = _blocks[index].copyWith(styles: styles);
    });
    widget.onChanged(_blocks);
  }

  void _toggleStyle(String id, TextStyleType style) {
    final index = _blocks.indexWhere((b) => b.id == id);
    if (index < 0) return;

    final currentStyles = List<TextStyleType>.from(_blocks[index].styles);
    if (currentStyles.contains(style)) {
      currentStyles.remove(style);
    } else {
      currentStyles.add(style);
    }
    _updateBlockStyles(id, currentStyles);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // 块列表
        ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: _blocks.length,
          itemBuilder: (context, index) {
            final block = _blocks[index];
            return _BlockItem(
              block: block,
              controller: _controllers[block.id]!,
              focusNode: _focusNodes[block.id]!,
              noteColor: widget.noteColor,
              onContentChanged: (content) =>
                  _updateBlockContent(block.id, content),
              onStyleToggle: (style) => _toggleStyle(block.id, style),
              onDelete: () => _removeBlock(block.id),
              isLast: index == _blocks.length - 1,
            );
          },
        ),

        // 右下角添加按钮
        Positioned(
          right: 16,
          bottom: 16,
          child: _AddBlockButton(
            onBlockSelected: _addBlock,
            noteColor: widget.noteColor,
          ),
        ),
      ],
    );
  }
}

/// 单个块组件
class _BlockItem extends StatelessWidget {
  final ContentBlock block;
  final TextEditingController controller;
  final FocusNode focusNode;
  final Color noteColor;
  final Function(String) onContentChanged;
  final Function(TextStyleType) onStyleToggle;
  final VoidCallback onDelete;
  final bool isLast;

  const _BlockItem({
    required this.block,
    required this.controller,
    required this.focusNode,
    required this.noteColor,
    required this.onContentChanged,
    required this.onStyleToggle,
    required this.onDelete,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: theme.textHint.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 块类型标识
            _buildBlockTypeHeader(theme),

            // 输入区域
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _buildTextField(theme),
            ),

            // 标题块添加底部间距
            if (block.type == BlockType.heading1 ||
                block.type == BlockType.heading2)
              const SizedBox(height: 12),

            // 格式工具栏
            _buildFormatToolbar(theme),
          ],
        ),
      ),
    );
  }

  Widget _buildBlockTypeHeader(QThemeData theme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
      child: Row(
        children: [
          Icon(block.icon, size: 16, color: noteColor),
          const SizedBox(width: 8),
          Text(
            block.displayName,
            style: QTextStyles.labelSmall.copyWith(
              color: noteColor,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          // 删除按钮（所有块类型都可删除）
          IconButton(
            onPressed: onDelete,
            icon: Icon(Icons.close, size: 18, color: theme.textHint),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(QThemeData theme) {
    return TextField(
      controller: controller,
      focusNode: focusNode,
      maxLines: null,
      minLines: block.type == BlockType.paragraph ? 3 : 1,
      style: _getTextStyle(theme),
      cursorColor: noteColor,
      cursorWidth: 2,
      cursorHeight: 20,
      decoration: const InputDecoration(
        hintText: '',
        border: InputBorder.none,
        contentPadding: EdgeInsets.zero,
        isDense: true,
      ),
      onChanged: onContentChanged,
    );
  }

  TextStyle _getTextStyle(QThemeData theme) {
    TextStyle baseStyle;

    switch (block.type) {
      case BlockType.heading1:
        baseStyle = QTextStyles.headlineSmall;
        break;
      case BlockType.heading2:
        baseStyle = QTextStyles.titleLarge;
        break;
      case BlockType.paragraph:
      case BlockType.list:
        baseStyle = QTextStyles.bodyLarge;
        break;
    }

    // 应用样式
    var style = baseStyle.copyWith(color: theme.textPrimary);

    for (final s in block.styles) {
      switch (s) {
        case TextStyleType.bold:
          style = style.copyWith(fontWeight: FontWeight.bold);
        case TextStyleType.italic:
          style = style.copyWith(fontStyle: FontStyle.italic);
        case TextStyleType.underline:
          style = style.copyWith(
            decoration: TextDecoration.underline,
            decorationColor: theme.textPrimary,
          );
        case TextStyleType.wave:
          style = style.copyWith(
            decoration: TextDecoration.underline,
            decorationStyle: TextDecorationStyle.wavy,
            decorationColor: noteColor,
          );
        case TextStyleType.highlight:
          style = style.copyWith(
            backgroundColor: noteColor.withValues(alpha: 0.3),
          );
      }
    }

    return style;
  }

  Widget _buildFormatToolbar(QThemeData theme) {
    // 只有正文和列表才显示格式工具栏
    if (block.type == BlockType.heading1 || block.type == BlockType.heading2) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _buildStyleButton(
              Icons.format_bold,
              '粗体',
              TextStyleType.bold,
              theme,
            ),
            _buildStyleButton(
              Icons.format_italic,
              '斜体',
              TextStyleType.italic,
              theme,
            ),
            _buildStyleButton(
              Icons.format_underlined,
              '下划线',
              TextStyleType.underline,
              theme,
            ),
            _buildStyleButton(Icons.waves, '波浪线', TextStyleType.wave, theme),
            _buildStyleButton(
              Icons.highlight,
              '高亮',
              TextStyleType.highlight,
              theme,
            ),
            // 列表块显示添加行按钮
            if (block.type == BlockType.list) _buildAddLineButton(theme),
          ],
        ),
      ),
    );
  }

  Widget _buildAddLineButton(QThemeData theme) {
    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          onTap: () {
            // 在当前内容末尾添加换行和新的编号
            final lines = block.content.split('\n');
            final newLineNumber = lines.length + 1;
            final newContent = '${block.content}\n$newLineNumber. ';
            onContentChanged(newContent);
            // 将光标移到末尾
            controller.text = newContent;
            controller.selection = TextSelection.fromPosition(
              TextPosition(offset: newContent.length),
            );
          },
          borderRadius: BorderRadius.circular(8),
          child: Tooltip(
            message: '添加新行',
            child: Container(
              padding: const EdgeInsets.all(8),
              child: Icon(Icons.add, size: 18, color: noteColor),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStyleButton(
    IconData icon,
    String tooltip,
    TextStyleType style,
    QThemeData theme,
  ) {
    final isActive = block.styles.contains(style);

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Material(
        color: isActive ? noteColor.withValues(alpha: 0.2) : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          onTap: () => onStyleToggle(style),
          borderRadius: BorderRadius.circular(8),
          child: Tooltip(
            message: tooltip,
            child: Container(
              padding: const EdgeInsets.all(8),
              child: Icon(
                icon,
                size: 18,
                color: isActive ? noteColor : theme.textHint,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 添加块按钮
class _AddBlockButton extends StatelessWidget {
  final Function(BlockType) onBlockSelected;
  final Color noteColor;

  const _AddBlockButton({
    required this.onBlockSelected,
    required this.noteColor,
  });

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      onPressed: () => _showBlockTypeMenu(context),
      backgroundColor: noteColor,
      foregroundColor: Colors.white,
      elevation: 4,
      child: const Icon(Icons.add),
    );
  }

  void _showBlockTypeMenu(BuildContext outerContext) {
    final theme = QThemeProvider.of(outerContext);

    showModalBottomSheet(
      context: outerContext,
      backgroundColor: theme.cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '添加内容块',
                style: QTextStyles.titleMedium.copyWith(
                  color: theme.textPrimary,
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _buildBlockTypeChip(context, BlockType.heading1, theme),
                  _buildBlockTypeChip(context, BlockType.heading2, theme),
                  _buildBlockTypeChip(context, BlockType.paragraph, theme),
                  _buildBlockTypeChip(context, BlockType.list, theme),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBlockTypeChip(
    BuildContext context,
    BlockType type,
    QThemeData theme,
  ) {
    final block = ContentBlock.create(type);

    return ActionChip(
      avatar: Icon(block.icon, size: 18, color: noteColor),
      label: Text(block.displayName),
      labelStyle: QTextStyles.bodyMedium.copyWith(color: theme.textPrimary),
      backgroundColor: theme.surfaceColor,
      side: BorderSide(color: noteColor.withValues(alpha: 0.3)),
      onPressed: () {
        Navigator.pop(context);
        onBlockSelected(type);
      },
    );
  }
}
