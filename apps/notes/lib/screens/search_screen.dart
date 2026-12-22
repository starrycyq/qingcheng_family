import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import '../state/notes_state.dart';
import 'block_editor_screen.dart';

/// 笔记搜索页面 - 按关键词搜索标题 / 正文 / 标签
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  String _query = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  List<Note> _search(NotesState state) {
    if (_query.isEmpty) return const <Note>[];
    final q = _query.toLowerCase();
    return state.notes.where((n) {
      return n.title.toLowerCase().contains(q) ||
          n.content.toLowerCase().contains(q) ||
          n.tags.any((t) => t.toLowerCase().contains(q));
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final state = context.watch<NotesState>();
    final results = _search(state);

    return Scaffold(
      backgroundColor: theme.backgroundColor,
      appBar: AppBar(
        backgroundColor: theme.backgroundColor,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(Icons.arrow_back_ios, color: theme.textPrimary),
        ),
        titleSpacing: 0,
        title: _buildSearchField(theme),
      ),
      body: _query.isEmpty
          ? _buildHint(theme)
          : results.isEmpty
              ? QEmptyState.search(
                  description: '没有找到包含「$_query」的笔记',
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: results.length,
                  itemBuilder: (context, index) {
                    final note = results[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: QAppCard(
                        margin: EdgeInsets.zero,
                        onTap: () {
                          Navigator.push<void>(
                            context,
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  BlockEditorScreen(noteId: note.id),
                            ),
                          );
                        },
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              note.displayTitle,
                              style: QTextStyles.titleMedium.copyWith(
                                color: theme.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (note.content.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                note.preview,
                                style: QTextStyles.bodyMedium
                                    .copyWith(color: theme.textSecondary),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                            const SizedBox(height: 8),
                            Text(
                              note.formattedDate,
                              style: QTextStyles.labelSmall
                                  .copyWith(color: theme.textHint),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }

  Widget _buildSearchField(QThemeData theme) {
    return Container(
      height: 40,
      margin: const EdgeInsets.only(right: 16),
      decoration: BoxDecoration(
        color: theme.surfaceColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          const SizedBox(width: 12),
          Icon(Icons.search, size: 18, color: theme.textHint),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _controller,
              focusNode: _focusNode,
              style:
                  QTextStyles.bodyMedium.copyWith(color: theme.textPrimary),
              decoration: InputDecoration(
                hintText: '搜索笔记...',
                hintStyle:
                    QTextStyles.bodyMedium.copyWith(color: theme.textHint),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
              onChanged: (v) => setState(() => _query = v),
              textInputAction: TextInputAction.search,
            ),
          ),
          if (_query.isNotEmpty)
            IconButton(
              icon: Icon(Icons.close_rounded, size: 16, color: theme.textHint),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              onPressed: () {
                _controller.clear();
                setState(() => _query = '');
              },
            ),
        ],
      ),
    );
  }

  Widget _buildHint(QThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search,
            size: 48,
            color: theme.textHint.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 12),
          Text(
            '输入关键词搜索笔记',
            style: QTextStyles.bodyMedium.copyWith(color: theme.textHint),
          ),
        ],
      ),
    );
  }
}
