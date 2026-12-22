import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import '../state/zipshare_state.dart';

/// 压缩包列表页面
class ArchiveScreen extends StatelessWidget {
  const ArchiveScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final state = context.watch<ZipshareState>();
    final accentColor = theme.primaryColor;
    final accentGradient = theme.gradientColors;

    final totalSize = state.archives.fold<int>(0, (sum, a) => sum + a.size);
    final todayCount = state.archives.where((a) {
      final now = DateTime.now();
      return a.created.year == now.year && a.created.month == now.month && a.created.day == now.day;
    }).length;

    return Scaffold(
      backgroundColor: theme.backgroundColor,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: QAppHeader.gradient(
              icon: Icons.folder_zip_rounded,
              title: '压缩包',
              subtitle: '管理已创建的压缩文件',
              iconGradient: accentGradient,
              backgroundGradient: [
                accentColor.withValues(alpha: 0.06),
                theme.backgroundColor,
              ],
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 8)),

          // 统计卡片
          SliverToBoxAdapter(
            child: Padding(
              padding: QSpacing.pagePadding.copyWith(top: 0, bottom: 0),
              child: Row(
                children: [
                  _buildStatCard(
                    icon: Icons.folder_zip_rounded,
                    value: '${state.archives.length}',
                    label: '压缩包',
                    color: accentColor,
                    theme: theme,
                  ),
                  const SizedBox(width: 8),
                  _buildStatCard(
                    icon: Icons.storage_rounded,
                    value: _formatSize(totalSize),
                    label: '总大小',
                    color: const Color(0xFF4CAF50),
                    theme: theme,
                  ),
                  const SizedBox(width: 8),
                  _buildStatCard(
                    icon: Icons.today_rounded,
                    value: '$todayCount',
                    label: '今日创建',
                    color: const Color(0xFFFF9800),
                    theme: theme,
                  ),
                ],
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 16)),

          // 固定目录信息卡片
          SliverToBoxAdapter(
            child: Padding(
              padding: QSpacing.pagePadding.copyWith(top: 0, bottom: 0),
              child: _buildDirInfoCard(theme, accentColor, state),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 12)),

          // 搜索
          SliverToBoxAdapter(
            child: Padding(
              padding: QSpacing.pagePadding.copyWith(top: 0, bottom: 0),
              child: QTextField(
                label: '',
                hint: '搜索压缩包...',
                onChanged: state.setSearchQuery,
                suffix: state.searchQuery.isNotEmpty
                    ? GestureDetector(
                        onTap: () => state.setSearchQuery(''),
                        child: const Icon(Icons.clear_rounded, size: 18, color: QColors.mediumGray),
                      )
                    : null,
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 12)),

          // 列表
          if (state.filteredArchives.isEmpty)
            SliverFillRemaining(child: _buildEmptyState(theme, state))
          else
            SliverPadding(
              padding: QSpacing.pagePadding.copyWith(top: 0, bottom: 0),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (ctx, i) => _buildArchiveCard(ctx, state.filteredArchives[i], theme, state),
                  childCount: state.filteredArchives.length,
                ),
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 16)),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
    required QThemeData theme,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.08)),
        ),
        child: Column(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, size: 16, color: color),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: color),
            ),
            const SizedBox(height: 2),
            Text(label, style: const TextStyle(fontSize: 10, color: QColors.mediumGray)),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(QThemeData theme, ZipshareState state) {
    final accentColor = theme.primaryColor;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(48),
            ),
            child: Icon(
              state.searchQuery.isNotEmpty ? Icons.search_off_rounded : Icons.folder_zip_rounded,
              size: 44,
              color: accentColor,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            state.searchQuery.isNotEmpty ? '未找到匹配的压缩包' : '还没有压缩包',
            style: QTextStyles.titleLarge.copyWith(color: theme.textPrimary, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            state.searchQuery.isNotEmpty ? '试试其他关键词' : '选择文件后开始压缩',
            style: QTextStyles.bodyMedium.copyWith(color: theme.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildArchiveCard(BuildContext context, ArchiveItem archive, QThemeData theme, ZipshareState state) {
    final accentColor = theme.primaryColor;
    return Dismissible(
      key: Key(archive.path),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => state.removeArchive(archive.path),
      background: Container(
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: theme.errorColor,
          borderRadius: BorderRadius.circular(14),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete_rounded, color: QColors.pureWhite, size: 22),
      ),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: GestureDetector(
          onTap: () => _showArchiveDetail(context, archive, theme, state),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: theme.textHint.withValues(alpha: 0.06)),
            ),
            child: Row(
              children: [
                Stack(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: accentColor.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(Icons.folder_zip_rounded, color: accentColor, size: 24),
                    ),
                    if (archive.isEncrypted)
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          width: 16,
                          height: 16,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF5A623),
                            shape: BoxShape.circle,
                            border: Border.all(color: QColors.pureWhite, width: 1.5),
                          ),
                          child: const Icon(Icons.lock_rounded, size: 9, color: QColors.pureWhite),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        archive.name,
                        style: QTextStyles.bodyMedium.copyWith(
                          color: theme.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${archive.fileCount} 个文件 · ${archive.displaySize}',
                        style: QTextStyles.bodySmall.copyWith(color: theme.textHint),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: accentColor.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        archive.format.label,
                        style: QTextStyles.labelSmall.copyWith(
                          color: accentColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _formatDate(archive.created),
                      style: QTextStyles.labelSmall.copyWith(color: theme.textHint),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showArchiveDetail(BuildContext context, ArchiveItem archive, QThemeData theme, ZipshareState state) {
    final accentGradient = theme.gradientColors;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: theme.textHint.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: accentGradient),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.folder_zip_rounded, color: QColors.pureWhite, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      archive.name,
                      style: QTextStyles.titleLarge.copyWith(
                        color: theme.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 2,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _detailChip(Icons.storage_rounded, archive.displaySize, theme),
                  _detailChip(Icons.attach_file_rounded, '${archive.fileCount} 个文件', theme),
                  _detailChip(Icons.folder_zip_rounded, archive.format.label, theme),
                  _detailChip(Icons.calendar_today_rounded, _formatFullDate(archive.created), theme),
                  if (archive.isEncrypted)
                    _detailChip(Icons.lock_rounded, '已加密', theme),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        state.decompress(archive);
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: const Text('解压完成'),
                            backgroundColor: theme.successColor,
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            duration: const Duration(seconds: 1),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: accentGradient),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        alignment: Alignment.center,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.unarchive_rounded, color: QColors.pureWhite, size: 20),
                            const SizedBox(width: 4),
                            Text('解压', style: QTextStyles.titleSmall.copyWith(color: QColors.pureWhite)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        state.shareArchive(archive);
                        Navigator.pop(ctx);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [theme.secondaryColor, theme.primaryColor],
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        alignment: Alignment.center,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.share_rounded, color: QColors.pureWhite, size: 20),
                            const SizedBox(width: 4),
                            Text('分享', style: QTextStyles.titleSmall.copyWith(color: QColors.pureWhite)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: () {
                  state.removeArchive(archive.path);
                  Navigator.pop(ctx);
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    border: Border.all(color: theme.errorColor.withValues(alpha: 0.2)),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '删除',
                    style: QTextStyles.titleSmall.copyWith(color: theme.errorColor),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _detailChip(IconData icon, String label, QThemeData theme) {
    final accentColor = theme.primaryColor;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: accentColor.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: accentColor),
          const SizedBox(width: 4),
          Text(label, style: QTextStyles.labelSmall.copyWith(color: accentColor)),
        ],
      ),
    );
  }

  String _formatSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    if (date.year == now.year && date.month == now.month && date.day == now.day) {
      return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    }
    return '${date.month}/${date.day}';
  }

  String _formatFullDate(DateTime date) {
    return '${date.year}/${date.month}/${date.day} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  /// 固定目录信息卡片 - 展示 zipshare 专属文件夹路径，可一键打开
  Widget _buildDirInfoCard(QThemeData theme, Color accentColor, ZipshareState state) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accentColor.withValues(alpha: 0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.folder_special_rounded, size: 16, color: accentColor),
              ),
              const SizedBox(width: 8),
              Text(
                'ZipShare 专属文件夹',
                style: QTextStyles.bodyMedium.copyWith(
                  color: theme.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Icon(
                Icons.info_outline_rounded,
                size: 12,
                color: theme.textHint,
              ),
              const SizedBox(width: 2),
              Text(
                '点击打开',
                style: QTextStyles.labelSmall.copyWith(color: theme.textHint),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // 压缩包存放目录 - 可点击打开
          _buildDirActionCard(
            icon: Icons.archive_rounded,
            label: '压缩包存放',
            path: state.archivesDirPath,
            theme: theme,
            accentColor: accentColor,
            onTap: () => state.openArchivesDir(),
          ),
          const SizedBox(height: 8),
          // 解压输出目录 - 可点击打开
          _buildDirActionCard(
            icon: Icons.unarchive_rounded,
            label: '解压输出目录',
            path: state.extractDir,
            theme: theme,
            accentColor: accentColor,
            onTap: () => state.openExtractDir(),
          ),
        ],
      ),
    );
  }

  /// 单个目录行 - 可点击打开文件夹
  Widget _buildDirActionCard({
    required IconData icon,
    required String label,
    required String path,
    required QThemeData theme,
    required Color accentColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: path.isEmpty ? null : onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: accentColor.withValues(alpha: 0.03),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: accentColor.withValues(alpha: 0.08)),
        ),
        child: Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Icon(icon, size: 14, color: accentColor),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: QTextStyles.labelMedium.copyWith(
                      color: theme.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    path.isEmpty ? '未初始化' : path,
                    style: QTextStyles.labelSmall.copyWith(
                      color: path.isEmpty ? theme.textHint : theme.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Icon(
                Icons.open_in_new_rounded,
                size: 14,
                color: accentColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}