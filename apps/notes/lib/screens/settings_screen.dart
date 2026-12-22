import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import 'package:storage/storage.dart';
import '../state/notes_state.dart';
import 'archive_screen.dart';

/// 设置页面 - 清诚笔记「设置」Tab
///
/// 包含显示、笔记、数据、关于四个分区，以及顶部 Hero 区。
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  /// 自动保存开关状态（默认开启）
  bool _autoSave = true;

  /// 字体缩放选项
  static const _fontScales = <double>[0.85, 1.0, 1.15];
  static const _fontScaleLabels = <String>['小', '标准', '大'];

  String get _currentFontLabel {
    final idx = _fontScales.indexOf(
      context.read<NotesState>().fontScale,
    );
    return idx >= 0 ? _fontScaleLabels[idx] : '标准';
  }

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final state = context.watch<NotesState>();
    final themeProvider = context.watch<QThemeProvider>();

    return Scaffold(
      backgroundColor: theme.backgroundColor,
      body: Column(
        children: [
          _buildHeader(theme),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                _buildHero(theme),
                const SizedBox(height: 12),

                // 显示
                _buildSection(
                  theme,
                  label: '显示',
                  children: [
                    _buildRow(
                      theme: theme,
                      icon: Icons.palette_outlined,
                      title: '主题',
                      value: themeProvider.currentTheme.name,
                      onTap: () => _showThemePicker(theme, themeProvider),
                    ),
                    _buildRow(
                      theme: theme,
                      icon: Icons.text_fields,
                      title: '字体大小',
                      value: _currentFontLabel,
                      onTap: () => _showFontSizePicker(theme, state),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // 笔记
                _buildSection(
                  theme,
                  label: '笔记',
                  children: [
                    _buildRow(
                      theme: theme,
                      icon: Icons.sort,
                      title: '默认排序',
                      value: state.sortMode.label,
                      onTap: () => _showSortPicker(theme, state),
                    ),
                    _buildRow(
                      theme: theme,
                      icon: Icons.color_lens_outlined,
                      title: '默认笔记颜色',
                      value: state.defaultColor.label,
                      onTap: () => _showColorPicker(theme, state),
                    ),
                    _buildRow(
                      theme: theme,
                      icon: Icons.save_outlined,
                      title: '自动保存',
                      trailing: _buildToggle(theme, _autoSave),
                      onTap: () => setState(() => _autoSave = !_autoSave),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // 数据
                _buildSection(
                  theme,
                  label: '数据',
                  children: [
                    _buildRow(
                      theme: theme,
                      icon: Icons.description,
                      title: '笔记总数',
                      value: '${state.notes.length} 条',
                    ),
                    _buildRow(
                      theme: theme,
                      icon: Icons.archive_outlined,
                      title: '归档笔记',
                      value: '${state.archivedCount} 条',
                      onTap: () => Navigator.push<void>(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => const ArchiveScreen(),
                        ),
                      ),
                    ),
                    _buildRow(
                      theme: theme,
                      icon: Icons.download,
                      title: '导出数据',
                      description: '导出为 JSON 复制到剪贴板',
                      onTap: () => _exportData(state),
                    ),
                    _buildRow(
                      theme: theme,
                      icon: Icons.delete_outline,
                      title: '清空数据',
                      description: '删除所有笔记（不可恢复）',
                      isError: true,
                      onTap: () => _showClearDataDialog(context),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // 关于
                _buildSection(
                  theme,
                  label: '关于',
                  children: [
                    _buildRow(
                      theme: theme,
                      icon: Icons.info_outline,
                      title: '关于清诚笔记',
                      onTap: () => _showAbout(theme),
                    ),
                    _buildRow(
                      theme: theme,
                      icon: Icons.shield_outlined,
                      title: '隐私政策',
                      onTap: () => _showPrivacy(theme),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==================== 顶部标题栏 ====================

  Widget _buildHeader(QThemeData theme) {
    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        border: Border(
          bottom: BorderSide(
            color: theme.textHint.withValues(alpha: 0.1),
          ),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 56,
          child: Row(
            children: [
              const SizedBox(width: 44),
              Expanded(
                child: Center(
                  child: Text(
                    '设置',
                    style: QTextStyles.headlineSmall.copyWith(
                      color: theme.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 44),
            ],
          ),
        ),
      ),
    );
  }

  // ==================== Hero 区 ====================

  Widget _buildHero(QThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: theme.primaryColor,
              borderRadius: BorderRadius.circular(QRadii.lg),
              boxShadow: theme.shadows,
            ),
            child: Icon(Icons.note_alt, color: QColors.pureWhite, size: 32),
          ),
          const SizedBox(height: 12),
          Text(
            '清诚笔记',
            style: QTextStyles.titleLarge.copyWith(
              color: theme.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'v2.4.0',
            style: QTextStyles.bodySmall.copyWith(
              color: theme.textHint,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // ==================== 设置分区 ====================

  Widget _buildSection(
    QThemeData theme, {
    required String label,
    required List<Widget> children,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(QRadii.lg),
        border: Border.all(
          color: theme.textHint.withValues(alpha: 0.18),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
            child: Text(
              label,
              style: QTextStyles.labelMedium.copyWith(
                color: theme.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          for (int i = 0; i < children.length; i++) ...[
            if (i > 0)
              Container(
                height: 1,
                color: theme.textHint.withValues(alpha: 0.1),
              ),
            children[i],
          ],
        ],
      ),
    );
  }

  // ==================== 单行设置项 ====================

  Widget _buildRow({
    required QThemeData theme,
    required IconData icon,
    required String title,
    String? value,
    String? description,
    bool isError = false,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    final iconColor = isError ? theme.errorColor : theme.primaryColor;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 32),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: iconColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(QRadii.md),
                  ),
                  child: Icon(icon, color: iconColor, size: 18),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        style: QTextStyles.titleMedium.copyWith(
                          color: theme.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (description != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          description,
                          style: QTextStyles.bodySmall.copyWith(
                            color: theme.textSecondary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (value != null) ...[
                  const SizedBox(width: 8),
                  Text(
                    value,
                    style: QTextStyles.bodyMedium.copyWith(
                      color: theme.textSecondary,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
                if (trailing != null) ...[
                  const SizedBox(width: 8),
                  trailing,
                ] else if (onTap != null) ...[
                  const SizedBox(width: 8),
                  Icon(
                    Icons.chevron_right,
                    color: theme.textHint,
                    size: 20,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ==================== 自定义开关 ====================

  Widget _buildToggle(QThemeData theme, bool value) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 44,
      height: 26,
      decoration: BoxDecoration(
        color: value
            ? theme.primaryColor
            : theme.textHint.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(13),
      ),
      child: AnimatedAlign(
        duration: const Duration(milliseconds: 200),
        alignment: value ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          width: 20,
          height: 20,
          margin: const EdgeInsets.symmetric(horizontal: 3),
          decoration: const BoxDecoration(
            color: QColors.pureWhite,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }

  // ==================== 通用 Bottom Sheet 头部 ====================

  Widget _buildSheetHeader(QThemeData theme, String title) {
    return Column(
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
        Text(
          title,
          style: QTextStyles.titleMedium.copyWith(
            color: theme.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  // ==================== 主题选择 ====================

  void _showThemePicker(QThemeData theme, QThemeProvider provider) {
    final themes = QThemes.brandThemes;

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
              _buildSheetHeader(theme, '选择主题'),
              ...themes.map((t) {
                final isSelected = provider.themeId == t.id;
                return ListTile(
                  leading: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: t.primaryColor,
                      borderRadius: BorderRadius.circular(QRadii.md),
                      border: isSelected
                          ? Border.all(color: theme.primaryColor, width: 2)
                          : null,
                    ),
                  ),
                  title: Text(
                    t.name,
                    style: QTextStyles.bodyLarge.copyWith(
                      color: theme.textPrimary,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                  subtitle: Text(
                    t.description,
                    style: QTextStyles.bodySmall.copyWith(
                      color: theme.textHint,
                    ),
                  ),
                  trailing: isSelected
                      ? Icon(Icons.check_circle, color: theme.primaryColor)
                      : null,
                  onTap: () {
                    provider.setTheme(t.id);
                    QingChengStorage.instance
                        .setFamilyData('notes_theme_id', t.id);
                    Navigator.pop(ctx);
                    _showSnack('已切换到「${t.name}」主题');
                  },
                );
              }),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  // ==================== 字体大小选择 ====================

  void _showFontSizePicker(QThemeData theme, NotesState state) {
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
              _buildSheetHeader(theme, '字体大小'),
              ...List.generate(_fontScales.length, (i) {
                final isSelected = state.fontScale == _fontScales[i];
                return ListTile(
                  leading: Text(
                    'A',
                    style: TextStyle(
                      fontSize: 14 + i * 4,
                      color: isSelected
                          ? theme.primaryColor
                          : theme.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  title: Text(
                    _fontScaleLabels[i],
                    style: QTextStyles.bodyLarge.copyWith(
                      color: theme.textPrimary,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                  trailing: isSelected
                      ? Icon(Icons.check_circle, color: theme.primaryColor)
                      : null,
                  onTap: () {
                    state.setFontScale(_fontScales[i]);
                    Navigator.pop(ctx);
                  },
                );
              }),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  // ==================== 默认排序选择 ====================

  void _showSortPicker(QThemeData theme, NotesState state) {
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
              _buildSheetHeader(theme, '默认排序'),
              ...SortMode.values.map((mode) {
                final isSelected = state.sortMode == mode;
                return ListTile(
                  leading: Icon(
                    mode == SortMode.updateTime
                        ? Icons.update
                        : mode == SortMode.createTime
                            ? Icons.access_time
                            : Icons.sort_by_alpha,
                    color: isSelected
                        ? theme.primaryColor
                        : theme.textHint,
                  ),
                  title: Text(
                    mode.label,
                    style: QTextStyles.bodyLarge.copyWith(
                      color: theme.textPrimary,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                  trailing: isSelected
                      ? Icon(Icons.check_circle, color: theme.primaryColor)
                      : null,
                  onTap: () {
                    state.setSortMode(mode);
                    Navigator.pop(ctx);
                  },
                );
              }),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  // ==================== 默认颜色选择 ====================

  void _showColorPicker(QThemeData theme, NotesState state) {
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
              _buildSheetHeader(theme, '默认笔记颜色'),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: NoteColor.values.map((color) {
                    final isSelected = state.defaultColor == color;
                    final isDefault = color == NoteColor.defaultColor;
                    return GestureDetector(
                      onTap: () {
                        state.setDefaultColor(color);
                        Navigator.pop(ctx);
                      },
                      child: Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: isDefault ? theme.surfaceColor : color.color,
                          borderRadius: BorderRadius.circular(QRadii.md),
                          border: isSelected
                              ? Border.all(color: theme.primaryColor, width: 3)
                              : Border.all(
                                  color: theme.textHint.withValues(alpha: 0.2),
                                ),
                        ),
                        child: isDefault
                            ? Center(
                                child: Text(
                                  '默认',
                                  style: QTextStyles.labelSmall.copyWith(
                                    color: theme.textSecondary,
                                  ),
                                ),
                              )
                            : isSelected
                                ? Icon(
                                    Icons.check,
                                    color: theme.primaryColor,
                                    size: 20,
                                  )
                                : null,
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  // ==================== 导出数据 ====================

  void _exportData(NotesState state) async {
    if (state.notes.isEmpty) {
      _showSnack('暂无笔记可导出');
      return;
    }
    final data = jsonEncode(state.notes.map((n) => n.toJson()).toList());
    await Clipboard.setData(ClipboardData(text: data));
    _showSnack('已导出 ${state.notes.length} 条笔记到剪贴板');
  }

  // ==================== 关于 ====================

  void _showAbout(QThemeData theme) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: theme.cardColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(QRadii.lg),
        ),
        title: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: theme.primaryColor,
                borderRadius: BorderRadius.circular(QRadii.md),
              ),
              child:
                  Icon(Icons.note_alt, color: QColors.pureWhite, size: 22),
            ),
            const SizedBox(width: 12),
            Text(
              '清诚笔记',
              style: QTextStyles.titleLarge.copyWith(
                color: theme.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '版本 v2.4.0',
              style: QTextStyles.bodyMedium.copyWith(
                color: theme.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              '轻量级智能笔记应用，支持块级编辑、标签分类、AI 美化与全库搜索。',
              style: QTextStyles.bodyMedium.copyWith(
                color: theme.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '清诚家族生态成员，与计算器、健康提醒、归档管理等应用深度协作。',
              style: QTextStyles.bodySmall.copyWith(
                color: theme.textHint,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              '关闭',
              style: QTextStyles.bodyMedium.copyWith(
                color: theme.primaryColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==================== 隐私政策 ====================

  void _showPrivacy(QThemeData theme) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: theme.cardColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(QRadii.lg),
        ),
        title: Text(
          '隐私政策',
          style: QTextStyles.titleLarge.copyWith(
            color: theme.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildPrivacySection(
                  theme,
                  title: '数据存储',
                  content: '所有笔记数据均存储在本地设备中，不会上传至任何服务器。'
                      '通过清诚家族统一存储系统进行本地持久化管理。',
                ),
                const SizedBox(height: 12),
                _buildPrivacySection(
                  theme,
                  title: '数据访问',
                  content: '清诚笔记仅在家族生态内（如清诚大脑）'
                      '通过 IPC 机制共享笔记创建与搜索能力，不会向第三方应用泄露任何数据。',
                ),
                const SizedBox(height: 12),
                _buildPrivacySection(
                  theme,
                  title: '数据删除',
                  content: '你可以随时在设置中删除单条笔记或清空全部数据。'
                      '删除操作不可恢复，数据将从本地永久移除。',
                ),
                const SizedBox(height: 12),
                _buildPrivacySection(
                  theme,
                  title: '导出权限',
                  content: '导出功能仅将数据复制到设备剪贴板，'
                      '由你自行决定如何保存或分享，应用本身不会主动外传。',
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              '我知道了',
              style: QTextStyles.bodyMedium.copyWith(
                color: theme.primaryColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrivacySection(
    QThemeData theme, {
    required String title,
    required String content,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: QTextStyles.titleMedium.copyWith(
            color: theme.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          content,
          style: QTextStyles.bodySmall.copyWith(
            color: theme.textSecondary,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  // ==================== 清空数据确认弹窗 ====================

  void _showClearDataDialog(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final state = context.read<NotesState>();
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: theme.cardColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(QRadii.lg),
        ),
        title: Text(
          '清空数据',
          style: QTextStyles.titleLarge.copyWith(
            color: theme.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          '确定要删除所有笔记吗？此操作不可恢复，所有笔记将被永久删除。',
          style: QTextStyles.bodyMedium.copyWith(
            color: theme.textSecondary,
          ),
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
            onPressed: () async {
              Navigator.pop(ctx);
              final ids = state.notes.map((n) => n.id).toList();
              for (final id in ids) {
                await state.deleteNote(id);
              }
              if (context.mounted) {
                _showSnack('已清空所有笔记');
              }
            },
            child: Text(
              '清空',
              style: QTextStyles.bodyMedium.copyWith(
                color: theme.errorColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==================== 通用反馈 ====================

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
