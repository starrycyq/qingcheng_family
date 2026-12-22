import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import '../models/content_block.dart';
import '../state/notes_state.dart';
import 'block_editor_screen.dart';
import 'note_preview_screen.dart';
import 'notes_list_screen.dart';
import 'search_screen.dart';
import 'notes_brain_page.dart';

/// 首页 - 笔记 Tab
///
/// 顶部问候 + 标题，标签筛选行，快速记录卡片，按日期分组的时间线笔记列表。
/// 底部导航由 QBaseAppMainScreen 提供，本页不包含底部导航栏。
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _quickInputCtrl = TextEditingController();
  bool _showBrainPage = false;

  /// 预设分类标签
  static const List<String> _presetTags = ['工作', '生活', '学习', '灵感', '读书'];

  /// 时间线分组顺序
  static const List<String> _sectionOrder = ['今天', '昨天', '本周', '更早'];

  @override
  void dispose() {
    _quickInputCtrl.dispose();
    super.dispose();
  }

  // ============ 问候语 ============

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return '早上好';
    if (hour < 18) return '下午好';
    return '晚上好';
  }

  // ============ 标签解析 ============

  List<String> _extractTags(String text) {
    final regex = RegExp(r'#([^\s#]+)');
    return regex.allMatches(text).map((m) => m.group(1)!).toList();
  }

  String _removeTags(String text) {
    return text.replaceAll(RegExp(r'#([^\s#]+)'), '').trim();
  }

  // ============ 快速保存 ============

  Future<void> _quickSave(NotesState state) async {
    final text = _quickInputCtrl.text.trim();
    if (text.isEmpty) return;

    final tags = _extractTags(text);
    final cleanText = _removeTags(text);
    final content = cleanText.isEmpty ? text : cleanText;

    final block = ContentBlock.create(BlockType.paragraph).copyWith(
      content: content,
    );
    final title = content.length > 20
        ? '${content.substring(0, 20)}...'
        : content;

    final note = await state.addNote(title, content, blocks: [block]);

    for (final tag in tags) {
      await state.addTagToNote(note.id, tag);
    }

    _quickInputCtrl.clear();
    setState(() {});
  }

  // ============ 导航 ============

  void _openEditor(Note note) {
    Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => BlockEditorScreen(noteId: note.id),
      ),
    );
  }

  void _openPreview(Note note) {
    Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => NotePreviewScreen(noteId: note.id),
      ),
    );
  }

  void _openSearch() {
    Navigator.push<void>(
      context,
      MaterialPageRoute<void>(builder: (_) => const SearchScreen()),
    );
  }

  void _openEditMode() {
    Navigator.push<void>(
      context,
      MaterialPageRoute<void>(builder: (_) => const NotesListScreen()),
    );
  }

  void _createNote() {
    Navigator.push<void>(
      context,
      MaterialPageRoute<void>(builder: (_) => const BlockEditorScreen()),
    );
  }

  // ============ 时间线分组 ============

  Map<String, List<Note>> _groupNotes(List<Note> notes) {
    final groups = <String, List<Note>>{
      '今天': <Note>[],
      '昨天': <Note>[],
      '本周': <Note>[],
      '更早': <Note>[],
    };
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    for (final note in notes) {
      final d = DateTime(
        note.createdAt.year,
        note.createdAt.month,
        note.createdAt.day,
      );
      final diff = today.difference(d).inDays;
      if (diff <= 0) {
        groups['今天']!.add(note);
      } else if (diff == 1) {
        groups['昨天']!.add(note);
      } else if (diff < 7) {
        groups['本周']!.add(note);
      } else {
        groups['更早']!.add(note);
      }
    }
    return groups;
  }

  // ============ Build ============

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final state = context.watch<NotesState>();

    return Stack(
      children: [
        Scaffold(
          backgroundColor: theme.backgroundColor,
          floatingActionButton: _buildFab(theme),
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHeader(theme),
                _buildTagFilter(theme, state),
                _buildQuickCapture(theme, state),
                Expanded(child: _buildTimeline(theme, state)),
              ],
            ),
          ),
        ),
        if (_showBrainPage)
          NotesBrainPage(onClose: () => setState(() => _showBrainPage = false)),
      ],
    );
  }

  // ============ Header ============

  Widget _buildHeader(QThemeData theme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 4, 4),
      child: Row(
        children: [
          Text(
            _getGreeting(),
            style: QTextStyles.bodyMedium.copyWith(color: theme.textSecondary),
          ),
          Expanded(
            child: Center(
              child: Text(
                '智能笔记',
                style: QTextStyles.headlineMedium.copyWith(
                  color: theme.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          IconButton(
            onPressed: _openSearch,
            icon: Icon(Icons.search, color: theme.textSecondary),
            tooltip: '搜索',
          ),
          IconButton(
            onPressed: _openEditMode,
            icon: Icon(Icons.edit_note, color: theme.primaryColor),
            tooltip: '编辑模式',
          ),
        ],
      ),
    );
  }

  // ============ 标签筛选 ============

  Widget _buildTagFilter(QThemeData theme, NotesState state) {
    final chips = <String>['全部', ..._presetTags];
    for (final t in state.allTags) {
      if (!chips.contains(t)) chips.add(t);
    }

    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: chips.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final chip = chips[index];
          final isSelected = chip == '全部'
              ? state.selectedTag == null
              : state.selectedTag == chip;
          return _buildTagChip(
            chip,
            isSelected,
            () => state.selectTag(chip == '全部' ? null : chip),
            theme,
          );
        },
      ),
    );
  }

  Widget _buildTagChip(
    String label,
    bool isSelected,
    VoidCallback onTap,
    QThemeData theme,
  ) {
    return Material(
      color: isSelected ? theme.primaryColor : theme.surfaceColor,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Center(
            child: Text(
              label,
              style: QTextStyles.labelMedium.copyWith(
                color: isSelected ? QColors.pureWhite : theme.textSecondary,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ============ 快速记录卡片 ============

  Widget _buildQuickCapture(QThemeData theme, NotesState state) {
    final hasText = _quickInputCtrl.text.trim().isNotEmpty;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: theme.shadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _quickInputCtrl,
            maxLines: null,
            minLines: 1,
            cursorHeight: 18,
            style: QTextStyles.bodyLarge.copyWith(color: theme.textPrimary),
            decoration: InputDecoration(
              hintText: '记录此刻的想法...',
              hintStyle: QTextStyles.bodyMedium.copyWith(color: theme.textHint),
              border: InputBorder.none,
              isDense: true,
              contentPadding: EdgeInsets.zero,
            ),
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) => _quickSave(state),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.mic_none_rounded, size: 14, color: theme.textHint),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '长按录音 · # 添加标签',
                  style: QTextStyles.labelSmall.copyWith(color: theme.textHint),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              _buildRecordButton(theme, state, hasText),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRecordButton(QThemeData theme, NotesState state, bool hasText) {
    return ElevatedButton(
      onPressed: hasText ? () => _quickSave(state) : null,
      style: ElevatedButton.styleFrom(
        backgroundColor: theme.primaryColor,
        foregroundColor: QColors.pureWhite,
        disabledBackgroundColor: theme.surfaceColor,
        disabledForegroundColor: theme.textHint,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        minimumSize: const Size(0, 32),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      child: Text(
        '记录',
        style: QTextStyles.labelLarge.copyWith(
          color: hasText ? QColors.pureWhite : theme.textHint,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  // ============ 时间线 ============

  Widget _buildTimeline(QThemeData theme, NotesState state) {
    final notes = state.filteredNotes;

    if (notes.isEmpty) {
      return QEmptyState(
        icon: Icons.edit_note,
        title: '还没有记录',
        description: '在上方输入框写下你的第一个想法吧',
      );
    }

    final groups = _groupNotes(notes);

    final children = <Widget>[];
    var index = 0;
    for (final section in _sectionOrder) {
      final list = groups[section];
      if (list == null || list.isEmpty) continue;

      children.add(_buildSectionHeader(section, theme));
      for (final note in list) {
        final delay = Duration(milliseconds: (index * 40).clamp(0, 320));
        children.add(
          QAnimations.slideIn(
            delay: delay,
            child: _buildNoteCard(note, theme, state),
          ),
        );
        index++;
      }
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
      children: children,
    );
  }

  Widget _buildSectionHeader(String title, QThemeData theme) {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 8),
      child: Text(
        title,
        style: QTextStyles.labelMedium.copyWith(
          color: theme.textSecondary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildNoteCard(Note note, QThemeData theme, NotesState state) {
    final hasColor = note.color != NoteColor.defaultColor;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: QAppCard(
        margin: EdgeInsets.zero,
        onTap: () => _openEditor(note),
        onLongPress: () => _showNoteOptions(note, state),
        backgroundColor:
            hasColor ? note.color.color.withValues(alpha: 0.12) : null,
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
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(Icons.schedule_rounded, size: 13, color: theme.textHint),
                const SizedBox(width: 4),
                Text(
                  note.formattedDate,
                  style: QTextStyles.labelSmall
                      .copyWith(color: theme.textHint),
                ),
                const Spacer(),
                if (note.tags.isNotEmpty)
                  _buildCategoryTag(note.tags.first, theme),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryTag(String tag, QThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: theme.primaryColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        tag,
        style: QTextStyles.labelSmall.copyWith(color: theme.primaryColor),
      ),
    );
  }

  // ============ FAB ============

  Widget _buildFab(QThemeData theme) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        QBrainFloating(
          appId: 'com.qingcheng.notes',
          appName: '清诚笔记',
          onOpenBrainPage: () => setState(() => _showBrainPage = true),
        ),
        const SizedBox(height: 12),
        FloatingActionButton(
          onPressed: _createNote,
          backgroundColor: theme.primaryColor,
          elevation: 2,
          child: const Icon(Icons.add, color: QColors.pureWhite),
        ),
      ],
    );
  }

  // ============ 笔记选项（长按） ============

  void _showNoteOptions(Note note, NotesState state) {
    final theme = QThemeProvider.of(context);

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.surfaceColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 12),
              ListTile(
                leading: Icon(Icons.edit_outlined, color: theme.primaryColor),
                title: Text(
                  '编辑',
                  style: QTextStyles.bodyLarge
                      .copyWith(color: theme.textPrimary),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  _openEditor(note);
                },
              ),
              ListTile(
                leading:
                    Icon(Icons.preview_outlined, color: theme.primaryColor),
                title: Text(
                  '预览',
                  style: QTextStyles.bodyLarge
                      .copyWith(color: theme.textPrimary),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  _openPreview(note);
                },
              ),
              ListTile(
                leading:
                    Icon(Icons.label_outline, color: theme.primaryColor),
                title: Text(
                  '分类',
                  style: QTextStyles.bodyLarge
                      .copyWith(color: theme.textPrimary),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  _showTagEditor(note, state);
                },
              ),
              ListTile(
                leading: Icon(
                  note.isPinned ? Icons.push_pin : Icons.push_pin_outlined,
                  color: theme.primaryColor,
                ),
                title: Text(
                  note.isPinned ? '取消置顶' : '置顶',
                  style: QTextStyles.bodyLarge
                      .copyWith(color: theme.textPrimary),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  state.togglePin(note.id);
                },
              ),
              ListTile(
                leading: Icon(
                  Icons.archive_outlined,
                  color: theme.textSecondary,
                ),
                title: Text(
                  '归档',
                  style: QTextStyles.bodyLarge
                      .copyWith(color: theme.textPrimary),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  state.archiveNote(note.id);
                },
              ),
              ListTile(
                leading: Icon(Icons.delete_outline, color: theme.errorColor),
                title: Text(
                  '删除',
                  style: QTextStyles.bodyLarge
                      .copyWith(color: theme.errorColor),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  _showDeleteDialog(note.id, state);
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  // ============ 标签编辑（分类） ============

  void _showTagEditor(Note note, NotesState state) {
    final theme = QThemeProvider.of(context);
    final inputCtrl = TextEditingController();
    var selectedTags = List<String>.from(note.tags);

    // 合并预设标签和已有标签
    final allTags = <String>{..._presetTags, ...state.allTags, ...note.tags};

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Container(
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
          ),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // 拖拽指示器
                Container(
                  margin: const EdgeInsets.only(top: 12),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: theme.surfaceColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  '选择分类',
                  style: QTextStyles.titleMedium.copyWith(
                    color: theme.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 16),
                // 标签 Chips
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: allTags.map((tag) {
                      final isSelected = selectedTags.contains(tag);
                      return GestureDetector(
                        onTap: () {
                          setModalState(() {
                            if (isSelected) {
                              selectedTags.remove(tag);
                            } else {
                              selectedTags.add(tag);
                            }
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? theme.primaryColor
                                : theme.surfaceColor,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            tag,
                            style: QTextStyles.labelMedium.copyWith(
                              color: isSelected
                                  ? QColors.pureWhite
                                  : theme.textSecondary,
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 16),
                // 自定义标签输入
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: inputCtrl,
                          cursorHeight: 18,
                          style: QTextStyles.bodyMedium
                              .copyWith(color: theme.textPrimary),
                          decoration: InputDecoration(
                            hintText: '输入自定义标签...',
                            hintStyle: QTextStyles.bodyMedium
                                .copyWith(color: theme.textHint),
                            filled: true,
                            fillColor: theme.surfaceColor,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            isDense: true,
                          ),
                          onSubmitted: (value) {
                            final tag = value.trim();
                            if (tag.isNotEmpty &&
                                !selectedTags.contains(tag)) {
                              setModalState(() {
                                selectedTags.add(tag);
                                allTags.add(tag);
                              });
                              inputCtrl.clear();
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        onPressed: () {
                          final tag = inputCtrl.text.trim();
                          if (tag.isNotEmpty &&
                              !selectedTags.contains(tag)) {
                            setModalState(() {
                              selectedTags.add(tag);
                              allTags.add(tag);
                            });
                            inputCtrl.clear();
                          }
                        },
                        icon: Icon(Icons.add_circle,
                            color: theme.primaryColor, size: 28),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                // 确认按钮
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        state.updateNote(note.id, tags: selectedTags);
                        Navigator.pop(ctx);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: theme.primaryColor,
                        foregroundColor: QColors.pureWhite,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        '完成',
                        style: QTextStyles.labelLarge.copyWith(
                          color: QColors.pureWhite,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
      ),
    ).then((_) => inputCtrl.dispose());
  }

  void _showDeleteDialog(String noteId, NotesState state) {
    final theme = QThemeProvider.of(context);

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: theme.cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          '删除笔记',
          style: QTextStyles.titleLarge.copyWith(color: theme.textPrimary),
        ),
        content: Text(
          '确定要删除这条笔记吗？此操作无法撤销。',
          style: QTextStyles.bodyMedium.copyWith(color: theme.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              '取消',
              style: QTextStyles.bodyMedium.copyWith(color: theme.textHint),
            ),
          ),
          TextButton(
            onPressed: () {
              state.deleteNote(noteId);
              Navigator.pop(ctx);
            },
            child: Text(
              '删除',
              style: QTextStyles.bodyMedium.copyWith(color: theme.errorColor),
            ),
          ),
        ],
      ),
    );
  }
}
