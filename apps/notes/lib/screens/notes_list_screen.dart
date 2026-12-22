import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import '../state/notes_state.dart';
import 'block_editor_screen.dart';
import 'notes_brain_page.dart';

/// 笔记列表页面 (分类 Tab)
///
/// 可搜索、可筛选、可排序的笔记列表，支持左滑归档/恢复、长按弹出操作菜单。
class NotesListScreen extends StatefulWidget {
  const NotesListScreen({super.key});

  @override
  State<NotesListScreen> createState() => _NotesListScreenState();
}

class _NotesListScreenState extends State<NotesListScreen> {
  bool _showBrainPage = false;
  final FocusNode _searchFocusNode = FocusNode();

  @override
  void dispose() {
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final state = context.watch<NotesState>();

    return Stack(
      children: [
        Scaffold(
          backgroundColor: theme.backgroundColor,
          appBar: _buildAppBar(state, theme),
          body: CustomScrollView(
            slivers: [
              // 搜索栏
              SliverToBoxAdapter(child: _buildSearchBar(state, theme)),

              // 标签筛选行 (归档视图下隐藏)
              if (!state.showArchived && state.allTags.isNotEmpty)
                SliverToBoxAdapter(child: _buildTagFilter(state, theme)),

              // 排序指示行
              SliverToBoxAdapter(child: _buildSortRow(state, theme)),

              // 笔记列表或空状态
              state.filteredNotes.isEmpty
                  ? SliverToBoxAdapter(child: _buildEmptyState(state))
                  : SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (ctx, i) {
                            final note = state.filteredNotes[i];
                            return QAnimations.slideIn(
                              delay: Duration(milliseconds: i * 30),
                              child: _buildNoteCard(
                                context,
                                note,
                                theme,
                                state,
                              ),
                            );
                          },
                          childCount: state.filteredNotes.length,
                        ),
                      ),
                    ),

              // 底部留白 (FAB + 底部导航栏空间)
              const SliverPadding(padding: EdgeInsets.only(bottom: 96)),
            ],
          ),
          floatingActionButton: _buildFloatingButtons(state, theme),
        ),
        if (_showBrainPage)
          NotesBrainPage(
            onClose: () => setState(() => _showBrainPage = false),
          ),
      ],
    );
  }

  // ==================== 顶部标题栏 ====================

  PreferredSizeWidget _buildAppBar(NotesState state, QThemeData theme) {
    return AppBar(
      backgroundColor: theme.cardColor,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleSpacing: 16,
      automaticallyImplyLeading: false,
      toolbarHeight: 56,
      title: Text(
        state.showArchived ? '归档笔记' : '清诚笔记',
        style: QTextStyles.headlineSmall.copyWith(
          color: theme.textPrimary,
          fontWeight: FontWeight.w700,
        ),
      ),
      actions: [
        _buildArchiveToggleButton(state, theme),
        _buildSortButton(state, theme),
        const SizedBox(width: 8),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(height: 1, color: QColors.warmDivider),
      ),
    );
  }

  /// 归档切换按钮
  Widget _buildArchiveToggleButton(NotesState state, QThemeData theme) {
    final isActive = state.showArchived;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => state.toggleShowArchived(),
        borderRadius: BorderRadius.circular(QRadii.md),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: isActive
                ? theme.primaryColor.withValues(alpha: 0.1)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(QRadii.md),
          ),
          child: Icon(
            isActive ? Icons.note_alt_outlined : Icons.archive_outlined,
            color: isActive ? theme.primaryColor : theme.textSecondary,
            size: 22,
          ),
        ),
      ),
    );
  }

  /// 排序按钮 (弹出菜单)
  Widget _buildSortButton(NotesState state, QThemeData theme) {
    return PopupMenuButton<SortMode>(
      color: theme.cardColor,
      surfaceTintColor: Colors.transparent,
      position: PopupMenuPosition.under,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(QRadii.md),
      ),
      icon: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(QRadii.md),
        ),
        child: Icon(Icons.sort, color: theme.textSecondary, size: 22),
      ),
      onSelected: (mode) => state.setSortMode(mode),
      itemBuilder: (context) => SortMode.values.map((mode) {
        final isSelected = state.sortMode == mode;
        return PopupMenuItem<SortMode>(
          value: mode,
          child: Row(
            children: [
              SizedBox(
                width: 20,
                child: isSelected
                    ? Icon(Icons.check, color: theme.primaryColor, size: 18)
                    : const SizedBox.shrink(),
              ),
              const SizedBox(width: 8),
              Text(
                mode.label,
                style: QTextStyles.bodyMedium.copyWith(
                  color: isSelected ? theme.primaryColor : theme.textPrimary,
                  fontWeight:
                      isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  // ==================== 搜索栏 ====================

  Widget _buildSearchBar(NotesState state, QThemeData theme) {
    return AnimatedBuilder(
      animation: _searchFocusNode,
      builder: (context, _) {
        final hasFocus = _searchFocusNode.hasFocus;
        return Container(
          margin: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          height: 44,
          decoration: BoxDecoration(
            color: hasFocus ? theme.cardColor : theme.surfaceColor,
            borderRadius: BorderRadius.circular(QRadii.md),
            border: Border.all(
              color: hasFocus ? theme.primaryColor : Colors.transparent,
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            children: [
              Icon(Icons.search, color: theme.textHint, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  focusNode: _searchFocusNode,
                  onChanged: (q) => state.setSearchQuery(q),
                  style: QTextStyles.bodyLarge.copyWith(
                    color: theme.textPrimary,
                  ),
                  decoration: InputDecoration(
                    hintText: '搜索笔记...',
                    hintStyle: QTextStyles.bodyLarge.copyWith(
                      color: theme.textHint,
                    ),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
              if (state.searchQuery.isNotEmpty)
                GestureDetector(
                  onTap: () {
                    state.setSearchQuery('');
                    _searchFocusNode.requestFocus();
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Icon(
                      Icons.close,
                      color: theme.textHint,
                      size: 18,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  // ==================== 标签筛选行 ====================

  Widget _buildTagFilter(NotesState state, QThemeData theme) {
    final tags = ['全部', ...state.allTags];
    return Container(
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: QColors.warmDivider, width: 1),
        ),
      ),
      child: SizedBox(
        height: 48,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          itemCount: tags.length,
          itemBuilder: (context, index) {
            final tag = tags[index];
            final isSelected = index == 0
                ? state.selectedTag == null
                : state.selectedTag == tag;
            return Padding(
              padding: EdgeInsets.only(
                right: index < tags.length - 1 ? 8 : 0,
              ),
              child: _buildTagChip(tag, isSelected, theme, () {
                state.selectTag(index == 0 ? null : tag);
              }),
            );
          },
        ),
      ),
    );
  }

  Widget _buildTagChip(
    String label,
    bool isSelected,
    QThemeData theme,
    VoidCallback onTap,
  ) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(QRadii.full),
        child: Container(
          height: 32,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? theme.primaryColor : theme.surfaceColor,
            borderRadius: BorderRadius.circular(QRadii.full),
          ),
          child: Text(
            label,
            style: QTextStyles.labelMedium.copyWith(
              fontSize: 13,
              color: isSelected ? QColors.pureWhite : theme.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  // ==================== 排序指示行 ====================

  Widget _buildSortRow(NotesState state, QThemeData theme) {
    final count = state.filteredNotes.length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 12, 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '共 $count 条笔记 · 按${_sortFieldLabel(state.sortMode)}排序',
              style: QTextStyles.bodySmall.copyWith(
                color: theme.textHint,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          PopupMenuButton<SortMode>(
            color: theme.cardColor,
            surfaceTintColor: Colors.transparent,
            position: PopupMenuPosition.under,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(QRadii.md),
            ),
            onSelected: (mode) => state.setSortMode(mode),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    state.sortMode.label,
                    style: QTextStyles.labelMedium.copyWith(
                      fontSize: 13,
                      color: theme.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.keyboard_arrow_down,
                    color: theme.textSecondary,
                    size: 16,
                  ),
                ],
              ),
            ),
            itemBuilder: (context) => SortMode.values.map((mode) {
              final isSelected = state.sortMode == mode;
              return PopupMenuItem<SortMode>(
                value: mode,
                child: Row(
                  children: [
                    SizedBox(
                      width: 20,
                      child: isSelected
                          ? Icon(
                              Icons.check,
                              color: theme.primaryColor,
                              size: 18,
                            )
                          : const SizedBox.shrink(),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      mode.label,
                      style: QTextStyles.bodyMedium.copyWith(
                        color:
                            isSelected ? theme.primaryColor : theme.textPrimary,
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  String _sortFieldLabel(SortMode mode) {
    switch (mode) {
      case SortMode.updateTime:
        return '时间';
      case SortMode.createTime:
        return '创建时间';
      case SortMode.title:
        return '标题';
    }
  }

  // ==================== 笔记卡片 ====================

  Widget _buildNoteCard(
    BuildContext context,
    Note note,
    QThemeData theme,
    NotesState state,
  ) {
    final hasColor = note.color != NoteColor.defaultColor;
    final category = note.tags.isNotEmpty ? note.tags.first : '未分类';

    return Dismissible(
      key: ValueKey(note.id),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: state.showArchived ? theme.successColor : theme.errorColor,
          borderRadius: BorderRadius.circular(theme.borderRadiusValue),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: Icon(
          state.showArchived ? Icons.unarchive : Icons.archive,
          color: QColors.pureWhite,
        ),
      ),
      onDismissed: (_) {
        if (state.showArchived) {
          state.unarchiveNote(note.id);
        } else {
          state.archiveNote(note.id);
        }
      },
      child: QAppCard(
        onTap: () => Navigator.push<void>(
          context,
          MaterialPageRoute<void>(
            builder: (_) => BlockEditorScreen(noteId: note.id),
          ),
        ),
        onLongPress: () => _showNoteOptions(context, note, state),
        backgroundColor: hasColor ? note.color.color : null,
        margin: const EdgeInsets.only(bottom: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 标题行 (含置顶标识)
            Row(
              children: [
                if (note.isPinned && !state.showArchived) ...[
                  Icon(
                    Icons.push_pin,
                    color: theme.primaryColor,
                    size: 16,
                  ),
                  const SizedBox(width: 6),
                ],
                Expanded(
                  child: Text(
                    note.displayTitle,
                    style: QTextStyles.titleMedium.copyWith(
                      color: theme.textPrimary,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            // 内容预览
            if (note.content.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                note.preview,
                style: QTextStyles.bodyMedium.copyWith(
                  color: theme.textSecondary,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            const SizedBox(height: 12),
            // 底栏: 时间 + 分类标签
            Row(
              children: [
                Icon(Icons.schedule, color: theme.textHint, size: 13),
                const SizedBox(width: 4),
                Text(
                  _formatCreatedDate(note.createdAt),
                  style: QTextStyles.labelSmall.copyWith(
                    color: theme.textHint,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Spacer(),
                Container(
                  height: 24,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: theme.primaryColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(QRadii.full),
                  ),
                  child: Text(
                    category,
                    style: QTextStyles.labelSmall.copyWith(
                      color: theme.primaryColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ==================== 空状态 ====================

  Widget _buildEmptyState(NotesState state) {
    if (state.searchQuery.isNotEmpty) {
      return const QEmptyState.search(
        title: '未找到匹配笔记',
        description: '尝试更换关键词或清除筛选条件',
      );
    }

    if (state.showArchived) {
      return const QEmptyState.data(
        title: '暂无归档笔记',
        description: '归档的笔记会显示在这里',
      );
    }

    return QEmptyState.data(
      title: '暂无笔记',
      description: '点击右下角按钮创建新笔记',
      actionLabel: '创建笔记',
      actionWidth: 320,
      onAction: () => _createNote(context),
    );
  }

  // ==================== 浮动按钮 ====================

  Widget? _buildFloatingButtons(NotesState state, QThemeData theme) {
    final brain = QBrainFloating(
      appId: 'com.qingcheng.notes',
      appName: '清诚笔记',
      onOpenBrainPage: () => setState(() => _showBrainPage = true),
    );

    if (state.showArchived) {
      return brain;
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        brain,
        const SizedBox(height: 8),
        FloatingActionButton(
          onPressed: () => _createNote(context),
          backgroundColor: theme.primaryColor,
          elevation: 4,
          child: const Icon(Icons.add, color: QColors.pureWhite),
        ),
      ],
    );
  }

  // ==================== 长按操作菜单 ====================

  void _showNoteOptions(
    BuildContext context,
    Note note,
    NotesState state,
  ) {
    final theme = QThemeProvider.of(context);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: theme.cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 置顶/取消置顶 (归档视图下隐藏)
              if (!state.showArchived)
                ListTile(
                  leading: Icon(
                    note.isPinned ? Icons.push_pin_outlined : Icons.push_pin,
                    color: theme.textPrimary,
                  ),
                  title: Text(
                    note.isPinned ? '取消置顶' : '置顶笔记',
                    style: QTextStyles.bodyLarge.copyWith(
                      color: theme.textPrimary,
                    ),
                  ),
                  onTap: () {
                    state.togglePin(note.id);
                    Navigator.pop(ctx);
                  },
                ),
              // 归档/恢复
              ListTile(
                leading: Icon(
                  state.showArchived
                      ? Icons.unarchive
                      : Icons.archive_outlined,
                  color: theme.textPrimary,
                ),
                title: Text(
                  state.showArchived ? '恢复笔记' : '归档笔记',
                  style: QTextStyles.bodyLarge.copyWith(
                    color: theme.textPrimary,
                  ),
                ),
                onTap: () {
                  if (state.showArchived) {
                    state.unarchiveNote(note.id);
                  } else {
                    state.archiveNote(note.id);
                  }
                  Navigator.pop(ctx);
                },
              ),
              // 删除
              ListTile(
                leading: Icon(
                  Icons.delete_outline,
                  color: theme.errorColor,
                ),
                title: Text(
                  '删除笔记',
                  style: QTextStyles.bodyLarge.copyWith(
                    color: theme.errorColor,
                  ),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  _showDeleteDialog(context, note.id, state);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==================== 删除确认弹窗 ====================

  void _showDeleteDialog(
    BuildContext context,
    String noteId,
    NotesState state,
  ) {
    final theme = QThemeProvider.of(context);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: theme.cardColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Text(
          '删除笔记',
          style: QTextStyles.titleLarge.copyWith(color: theme.textPrimary),
        ),
        content: Text(
          '确定要永久删除这条笔记吗？此操作无法撤销。',
          style: QTextStyles.bodyLarge.copyWith(color: theme.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              '取消',
              style: QTextStyles.bodyMedium.copyWith(
                color: theme.textHint,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              state.deleteNote(noteId);
              Navigator.pop(ctx);
            },
            child: Text(
              '删除',
              style: QTextStyles.bodyMedium.copyWith(
                color: theme.errorColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==================== 工具方法 ====================

  /// 格式化创建时间
  ///
  /// 格式规则:
  /// - 今天: "今天 HH:MM"
  /// - 昨天: "昨天 HH:MM"
  /// - 今年: "MM-DD"
  /// - 更早: "YYYY-MM-DD"
  String _formatCreatedDate(DateTime createdAt) {
    final now = DateTime.now();
    final hour = createdAt.hour.toString().padLeft(2, '0');
    final minute = createdAt.minute.toString().padLeft(2, '0');

    // 今天
    if (createdAt.year == now.year &&
        createdAt.month == now.month &&
        createdAt.day == now.day) {
      return '今天 $hour:$minute';
    }

    // 昨天
    final yesterday = now.subtract(const Duration(days: 1));
    if (createdAt.year == yesterday.year &&
        createdAt.month == yesterday.month &&
        createdAt.day == yesterday.day) {
      return '昨天 $hour:$minute';
    }

    // 今年
    if (createdAt.year == now.year) {
      return '${createdAt.month.toString().padLeft(2, '0')}-'
          '${createdAt.day.toString().padLeft(2, '0')}';
    }

    // 更早
    return '${createdAt.year}-'
        '${createdAt.month.toString().padLeft(2, '0')}-'
        '${createdAt.day.toString().padLeft(2, '0')}';
  }

  void _createNote(BuildContext context) {
    Navigator.push<void>(
      context,
      MaterialPageRoute<void>(builder: (_) => const BlockEditorScreen()),
    );
  }
}
