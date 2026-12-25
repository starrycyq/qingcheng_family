import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:storage/storage.dart';
import '../models/content_block.dart';

/// 笔记颜色选项
enum NoteColor {
  defaultColor(Colors.transparent, '默认'),
  red(Color(0xFFFFE4E1), '红色'),
  orange(Color(0xFFFFE4B5), '橙色'),
  yellow(Color(0xFFFFFFE0), '黄色'),
  green(Color(0xFFE8F5E9), '绿色'),
  blue(Color(0xFFE3F2FD), '蓝色'),
  purple(Color(0xFFF3E5F5), '紫色'),
  pink(Color(0xFFFCE4EC), '粉色');

  final Color color;
  final String label;
  const NoteColor(this.color, this.label);

  static NoteColor fromValue(int? value) {
    if (value == null) return NoteColor.defaultColor;
    return NoteColor.values.firstWhere(
      (c) => c.color.toARGB32() == value,
      orElse: () => NoteColor.defaultColor,
    );
  }
}

/// 排序方式
enum SortMode {
  updateTime('更新时间'),
  createTime('创建时间'),
  title('标题');

  final String label;
  const SortMode(this.label);
}

class Note {
  final String id;
  final String title;
  final String content;
  final List<ContentBlock> blocks; // 内容块
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<String> tags;
  final bool isPinned;
  final NoteColor color;
  final bool isArchived;

  const Note({
    required this.id,
    required this.title,
    required this.content,
    this.blocks = const [],
    required this.createdAt,
    required this.updatedAt,
    this.tags = const [],
    this.isPinned = false,
    this.color = NoteColor.defaultColor,
    this.isArchived = false,
  });

  factory Note.fromJson(Map<String, dynamic> json) => Note(
    id: json['id'] as String,
    title: json['title'] as String,
    content: json['content'] as String,
    blocks:
        (json['blocks'] as List<dynamic>?)
            ?.map((b) => ContentBlock.fromJson(b as Map<String, dynamic>))
            .toList() ??
        [],
    createdAt: DateTime.parse(json['createdAt'] as String),
    updatedAt: DateTime.parse(json['updatedAt'] as String),
    tags: (json['tags'] as List<dynamic>?)?.cast<String>() ?? [],
    isPinned: json['isPinned'] as bool? ?? false,
    color: NoteColor.fromValue(json['color'] as int?),
    isArchived: json['isArchived'] as bool? ?? false,
  );

  Note copyWith({
    String? title,
    String? content,
    List<ContentBlock>? blocks,
    List<String>? tags,
    bool? isPinned,
    NoteColor? color,
    bool? isArchived,
  }) => Note(
    id: id,
    title: title ?? this.title,
    content: content ?? this.content,
    blocks: blocks ?? this.blocks,
    createdAt: createdAt,
    updatedAt: DateTime.now(),
    tags: tags ?? this.tags,
    isPinned: isPinned ?? this.isPinned,
    color: color ?? this.color,
    isArchived: isArchived ?? this.isArchived,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'content': content,
    'blocks': blocks.map((b) => b.toJson()).toList(),
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
    'tags': tags,
    'isPinned': isPinned,
    'color': color.color.toARGB32(),
    'isArchived': isArchived,
  };

  String get preview =>
      content.length > 80 ? '${content.substring(0, 80)}...' : content;

  String get displayTitle {
    if (title.isNotEmpty) return title;
    if (content.isNotEmpty) {
      final firstLine = content.split('\n').first.trim();
      if (firstLine.isNotEmpty) {
        return firstLine.length > 20
            ? '${firstLine.substring(0, 20)}...'
            : firstLine;
      }
    }
    return '无标题笔记';
  }

  String get formattedDate {
    final now = DateTime.now();
    final diff = now.difference(updatedAt);

    if (diff.inMinutes < 1) return '刚刚';
    if (diff.inHours < 1) return '${diff.inMinutes}分钟前';
    if (diff.inDays < 1) return '${diff.inHours}小时前';
    if (diff.inDays < 7) return '${diff.inDays}天前';
    if (updatedAt.year == now.year) {
      return '${updatedAt.month}月${updatedAt.day}日';
    }
    return '${updatedAt.year}年${updatedAt.month}月${updatedAt.day}日';
  }
}

class NotesState extends ChangeNotifier {
  static NotesState? _instance;
  static NotesState get instance => _instance ??
      (throw StateError('NotesState 未初始化，请先调用 init()'));

  static const _storageKey = 'notes_list';
  static const _sortModeKey = 'notes_sort_mode';
  static const _showArchivedKey = 'notes_show_archived';
  static const _fontScaleKey = 'notes_font_scale';
  static const _defaultColorKey = 'notes_default_color';

  NotesState() {
    _instance = this;
  }

  List<Note> _notes = [];
  List<Note> get notes => List.unmodifiable(_notes);

  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  SortMode _sortMode = SortMode.updateTime;
  SortMode get sortMode => _sortMode;

  bool _showArchived = false;
  bool get showArchived => _showArchived;

  String? _selectedTag;
  String? get selectedTag => _selectedTag;

  /// 字体缩放因子（0.85 小 / 1.0 标准 / 1.15 大）
  double _fontScale = 1.0;
  double get fontScale => _fontScale;

  /// 默认笔记颜色
  NoteColor _defaultColor = NoteColor.defaultColor;
  NoteColor get defaultColor => _defaultColor;

  /// 获取所有标签
  List<String> get allTags {
    final tags = <String>{};
    for (final note in _notes) {
      tags.addAll(note.tags);
    }
    return tags.toList()..sort();
  }

  /// 过滤后的笔记列表
  List<Note> get filteredNotes {
    var result = _notes;

    // 归档筛选
    result = result.where((n) => n.isArchived == _showArchived).toList();

    // 标签筛选
    if (_selectedTag != null) {
      result = result.where((n) => n.tags.contains(_selectedTag)).toList();
    }

    // 搜索筛选
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      result = result.where((n) {
        final tagMatch = n.tags.any((t) => t.toLowerCase().contains(q));
        return n.title.toLowerCase().contains(q) ||
            n.content.toLowerCase().contains(q) ||
            tagMatch;
      }).toList();
    }

    // 排序：置顶优先，然后按选择的方式排序
    result.sort((a, b) {
      if (a.isPinned != b.isPinned) {
        return a.isPinned ? -1 : 1;
      }
      switch (_sortMode) {
        case SortMode.updateTime:
          return b.updatedAt.compareTo(a.updatedAt);
        case SortMode.createTime:
          return b.createdAt.compareTo(a.createdAt);
        case SortMode.title:
          return a.displayTitle.compareTo(b.displayTitle);
      }
    });

    return result;
  }

  /// 获取置顶笔记数量
  int get pinnedCount =>
      _notes.where((n) => n.isPinned && !n.isArchived).length;

  /// 获取归档笔记数量
  int get archivedCount => _notes.where((n) => n.isArchived).length;

  Future<void> init() async {
    final data = QingChengStorage.instance.getFamilyData<String>(_storageKey);
    if (data != null) {
      final list = jsonDecode(data) as List;
      _notes = list
          .map((e) => Note.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    // 读取排序设置
    final sortModeIndex = QingChengStorage.instance.getFamilyData<int>(
      _sortModeKey,
    );
    if (sortModeIndex != null && sortModeIndex < SortMode.values.length) {
      _sortMode = SortMode.values[sortModeIndex];
    }

    // 读取归档显示设置
    _showArchived =
        QingChengStorage.instance.getFamilyData<bool>(_showArchivedKey) ??
        false;

    // 读取字体缩放
    _fontScale =
        QingChengStorage.instance.getFamilyData<double>(_fontScaleKey) ?? 1.0;

    // 读取默认颜色
    final colorValue =
        QingChengStorage.instance.getFamilyData<int>(_defaultColorKey);
    if (colorValue != null) {
      _defaultColor = NoteColor.fromValue(colorValue);
    }

    notifyListeners();
  }

  Future<void> _save() async {
    await QingChengStorage.instance.setFamilyData(
      _storageKey,
      jsonEncode(_notes.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> _saveSettings() async {
    await QingChengStorage.instance.setFamilyData(
      _sortModeKey,
      _sortMode.index,
    );
    await QingChengStorage.instance.setFamilyData(
      _showArchivedKey,
      _showArchived,
    );
  }

  Future<Note> addNote(
    String title,
    String content, {
    List<String>? tags,
    NoteColor? color,
    List<ContentBlock>? blocks,
  }) async {
    final now = DateTime.now();
    final note = Note(
      id: now.millisecondsSinceEpoch.toString(),
      title: title,
      content: content,
      blocks: blocks ?? [],
      createdAt: now,
      updatedAt: now,
      tags: tags ?? [],
      color: color ?? NoteColor.defaultColor,
    );
    _notes.insert(0, note);
    await _save();
    notifyListeners();
    return note;
  }

  Future<void> updateNote(
    String id, {
    String? title,
    String? content,
    List<ContentBlock>? blocks,
    List<String>? tags,
    bool? isPinned,
    NoteColor? color,
  }) async {
    final idx = _notes.indexWhere((n) => n.id == id);
    if (idx < 0) return;
    _notes[idx] = _notes[idx].copyWith(
      title: title,
      content: content,
      blocks: blocks,
      tags: tags,
      isPinned: isPinned,
      color: color,
    );
    await _save();
    notifyListeners();
  }

  /// 更新笔记内容块
  Future<void> updateNoteBlocks(String id, List<ContentBlock> blocks) async {
    final idx = _notes.indexWhere((n) => n.id == id);
    if (idx < 0) return;

    if (blocks.isEmpty) return;

    // 从块生成纯文本内容（用于预览和搜索）
    final content = blocks.map((b) => b.content).join('\n');
    // 从第一个标题块获取标题
    final titleBlock = blocks.firstWhere(
      (b) => b.type == BlockType.heading1,
      orElse: () => blocks.first,
    );

    _notes[idx] = _notes[idx].copyWith(
      title: titleBlock.content.isEmpty ? '无标题' : titleBlock.content,
      content: content,
      blocks: blocks,
    );
    await _save();
    notifyListeners();
  }

  /// 更新笔记内容块和颜色（用于美化功能）
  Future<void> updateNoteBlocksAndColor(
    String id, {
    required List<ContentBlock> blocks,
    required NoteColor color,
    required String content,
  }) async {
    final idx = _notes.indexWhere((n) => n.id == id);
    if (idx < 0) return;

    if (blocks.isEmpty) return;

    // 从第一个标题块获取标题
    final titleBlock = blocks.firstWhere(
      (b) => b.type == BlockType.heading1,
      orElse: () => blocks.first,
    );

    _notes[idx] = _notes[idx].copyWith(
      title: titleBlock.content.isEmpty ? '无标题' : titleBlock.content,
      content: content,
      blocks: blocks,
      color: color,
    );
    await _save();
    notifyListeners();
  }

  Future<void> deleteNote(String id) async {
    _notes.removeWhere((n) => n.id == id);
    await _save();
    notifyListeners();
  }

  Future<void> togglePin(String id) async {
    final idx = _notes.indexWhere((n) => n.id == id);
    if (idx < 0) return;
    _notes[idx] = _notes[idx].copyWith(isPinned: !_notes[idx].isPinned);
    await _save();
    notifyListeners();
  }

  Future<void> archiveNote(String id) async {
    final idx = _notes.indexWhere((n) => n.id == id);
    if (idx < 0) return;
    _notes[idx] = _notes[idx].copyWith(
      isArchived: true,
      isPinned: false, // 归档时自动取消置顶
    );
    await _save();
    notifyListeners();
  }

  Future<void> unarchiveNote(String id) async {
    final idx = _notes.indexWhere((n) => n.id == id);
    if (idx < 0) return;
    _notes[idx] = _notes[idx].copyWith(isArchived: false);
    await _save();
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setSortMode(SortMode mode) {
    _sortMode = mode;
    _saveSettings();
    notifyListeners();
  }

  void toggleShowArchived() {
    _showArchived = !_showArchived;
    _selectedTag = null; // 切换归档视图时清除标签筛选
    _saveSettings();
    notifyListeners();
  }

  void selectTag(String? tag) {
    _selectedTag = tag;
    notifyListeners();
  }

  Future<void> addTagToNote(String noteId, String tag) async {
    final idx = _notes.indexWhere((n) => n.id == noteId);
    if (idx < 0) return;
    final currentTags = List<String>.from(_notes[idx].tags);
    if (!currentTags.contains(tag)) {
      currentTags.add(tag);
      _notes[idx] = _notes[idx].copyWith(tags: currentTags);
      await _save();
      notifyListeners();
    }
  }

  void clearFilter() {
    _selectedTag = null;
    _searchQuery = '';
    notifyListeners();
  }

  /// 设置字体缩放
  Future<void> setFontScale(double scale) async {
    _fontScale = scale;
    await QingChengStorage.instance.setFamilyData(_fontScaleKey, scale);
    notifyListeners();
  }

  /// 设置默认笔记颜色
  Future<void> setDefaultColor(NoteColor color) async {
    _defaultColor = color;
    await QingChengStorage.instance.setFamilyData(
      _defaultColorKey,
      color.color.toARGB32(),
    );
    notifyListeners();
  }
}
