import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import '../state/zipshare_state.dart';

/// 文件选择页面
class FilesScreen extends StatefulWidget {
  const FilesScreen({super.key});

  @override
  State<FilesScreen> createState() => _FilesScreenState();
}

class _FilesScreenState extends State<FilesScreen> {
  bool _showOptions = false;

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final state = context.watch<ZipshareState>();
    final accentColor = theme.primaryColor;
    final accentGradient = theme.gradientColors;

    final totalSize = state.selectedFiles.fold<int>(
      0,
      (sum, f) => sum + f.size,
    );

    final hasFiles = state.selectedFiles.isNotEmpty;

    return Scaffold(
      backgroundColor: theme.backgroundColor,
      body: Column(
        children: [
          // 可滚动主区域
          Expanded(
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: QAppHeader.gradient(
                    icon: Icons.folder_zip_rounded,
                    title: '清诚压缩',
                    subtitle: '快速压缩与分享',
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
                          icon: Icons.attach_file_rounded,
                          value: '${state.selectedFiles.length}',
                          label: '已选文件',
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
                          icon: Icons.folder_zip_rounded,
                          value: '${state.archives.length}',
                          label: '压缩包',
                          color: const Color(0xFFFF9800),
                          theme: theme,
                        ),
                      ],
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 16)),

                // 压缩进度
                if (state.isCompressing)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: QSpacing.pagePadding.copyWith(top: 0, bottom: 0),
                      child: _buildCompressProgress(theme, accentColor, state),
                    ),
                  ),

                if (state.isCompressing)
                  const SliverToBoxAdapter(child: SizedBox(height: 16)),

                // 文件列表标题
                if (hasFiles)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: QSpacing.pagePadding.copyWith(top: 0, bottom: 0),
                      child: Row(
                        children: [
                          Text(
                            '已选文件',
                            style: QTextStyles.titleMedium.copyWith(
                              color: theme.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: accentColor.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '${state.selectedFiles.length}',
                              style: QTextStyles.labelSmall.copyWith(
                                color: accentColor,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const Spacer(),
                          GestureDetector(
                            onTap: () => state.clearSelection(),
                            child: Text(
                              '清空',
                              style: QTextStyles.labelMedium.copyWith(
                                color: theme.errorColor.withValues(alpha: 0.7),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                if (hasFiles)
                  const SliverToBoxAdapter(child: SizedBox(height: 8)),

                // 文件列表 或 空状态
                if (!hasFiles)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: _buildEmptyState(theme, state),
                  )
                else
                  SliverPadding(
                    padding: QSpacing.pagePadding.copyWith(top: 0, bottom: 0),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (ctx, i) =>
                            _buildFileCard(state.selectedFiles[i], theme, state),
                        childCount: state.selectedFiles.length,
                      ),
                    ),
                  ),

                if (hasFiles)
                  const SliverToBoxAdapter(child: SizedBox(height: 12)),

                // 压缩配置面板（可展开）
                if (hasFiles && !state.isCompressing)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: QSpacing.pagePadding.copyWith(top: 0, bottom: 0),
                      child: _buildOptionsPanel(theme, accentColor, state),
                    ),
                  ),

                if (hasFiles)
                  const SliverToBoxAdapter(child: SizedBox(height: 16)),
              ],
            ),
          ),
          // 底部固定按钮栏 - 直接放在 Column 中，不用 bottomNavigationBar
          if (hasFiles) _buildBottomBar(theme, accentColor, accentGradient, state),
        ],
      ),
    );
  }

  /// 底部按钮栏 - 固定高度
  Widget _buildBottomBar(
    QThemeData theme,
    Color accentColor,
    List<Color> accentGradient,
    ZipshareState state,
  ) {
    return Container(
      padding: QSpacing.pagePadding.copyWith(top: 8, bottom: 8),
      decoration: BoxDecoration(
        color: theme.backgroundColor,
        border: Border(
          top: BorderSide(
            color: theme.textHint.withValues(alpha: 0.08),
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: state.isCompressing
                  ? null
                  : () => state.pickFiles(),
              child: Container(
                height: 48,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: accentColor.withValues(alpha: 0.3),
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.add_rounded,
                      color: accentColor,
                      size: 20,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '继续添加',
                      style: QTextStyles.titleSmall.copyWith(
                        color: accentColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: GestureDetector(
              onTap: state.selectedFiles.isEmpty || state.isCompressing
                  ? null
                  : () => state.compress(),
              child: Opacity(
                opacity:
                    state.selectedFiles.isEmpty || state.isCompressing
                    ? 0.4
                    : 1.0,
                child: Container(
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: accentGradient,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.compress_rounded,
                        color: QColors.pureWhite,
                        size: 20,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '开始压缩',
                        style: QTextStyles.titleSmall.copyWith(
                          color: QColors.pureWhite,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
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
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(fontSize: 10, color: QColors.mediumGray),
            ),
          ],
        ),
      ),
    );
  }

  /// 空状态 - 文件夹图标本身就是打开文件按钮
  Widget _buildEmptyState(QThemeData theme, ZipshareState state) {
    final accentColor = theme.primaryColor;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // 文件夹图标直接可点击
          GestureDetector(
            onTap: state.isCompressing ? null : () => state.pickFiles(),
            child: Container(
              width: 112,
              height: 112,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    accentColor.withValues(alpha: 0.08),
                    accentColor.withValues(alpha: 0.03),
                  ],
                ),
                borderRadius: BorderRadius.circular(56),
                border: Border.all(
                  color: accentColor.withValues(alpha: 0.12),
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.folder_open_rounded,
                    size: 44,
                    color: accentColor,
                  ),
                  const SizedBox(height: 4),
                  Icon(
                    Icons.add_circle_rounded,
                    size: 16,
                    color: accentColor.withValues(alpha: 0.6),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            '点击图标选择文件',
            style: QTextStyles.titleLarge.copyWith(
              color: theme.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '选择要压缩的文件，快速打包分享',
            style: QTextStyles.bodyMedium.copyWith(color: theme.textSecondary),
          ),
          const SizedBox(height: 6),
          // 小提示
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.04),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  size: 12,
                  color: accentColor.withValues(alpha: 0.5),
                ),
                const SizedBox(width: 4),
                Text(
                  '支持多选，ZIP / TAR.GZ / 7Z 格式',
                  style: QTextStyles.labelSmall.copyWith(
                    color: accentColor.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 压缩配置面板 - 可展开/收起
  Widget _buildOptionsPanel(
    QThemeData theme,
    Color accentColor,
    ZipshareState state,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.textHint.withValues(alpha: 0.06)),
      ),
      child: Column(
        children: [
          // 标题行（点击展开/收起）
          GestureDetector(
            onTap: () => setState(() => _showOptions = !_showOptions),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Icon(
                    Icons.tune_rounded,
                    size: 18,
                    color: accentColor,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '压缩设置',
                    style: QTextStyles.bodyMedium.copyWith(
                      color: theme.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 8),
                  // 当前格式标签
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: accentColor.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      state.format.label,
                      style: QTextStyles.labelSmall.copyWith(
                        color: accentColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (state.password.isNotEmpty) ...[
                    const SizedBox(width: 4),
                    Icon(
                      Icons.lock_rounded,
                      size: 12,
                      color: accentColor.withValues(alpha: 0.5),
                    ),
                  ],
                  const Spacer(),
                  Icon(
                    _showOptions
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    size: 20,
                    color: theme.textHint,
                  ),
                ],
              ),
            ),
          ),
          // 展开内容
          if (_showOptions) ...[
            Divider(
              height: 1,
              color: theme.textHint.withValues(alpha: 0.06),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  QTextField(
                    label: '压缩包名称(可选)',
                    hint: '输入自定义名称，留空则自动生成',
                    onChanged: state.setArchiveName,
                  ),
                  if (state.archiveName.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(
                          Icons.label_rounded,
                          size: 12,
                          color: accentColor.withValues(alpha: 0.5),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '最终文件名: ${state.archiveName}${state.format.ext}',
                          style: QTextStyles.labelSmall.copyWith(
                            color: accentColor.withValues(alpha: 0.6),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ] else ...[
                    const SizedBox(height: 12),
                  ],
                  Text(
                    '压缩格式',
                    style: QTextStyles.labelMedium.copyWith(
                      color: theme.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: CompressFormat.values.map((f) {
                      final selected = state.format == f;
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: GestureDetector(
                            onTap: () => state.setFormat(f),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: selected
                                    ? accentColor.withValues(alpha: 0.08)
                                    : theme.surfaceColor,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: selected
                                      ? accentColor.withValues(alpha: 0.3)
                                      : theme.textHint.withValues(alpha: 0.1),
                                ),
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    f.label,
                                    style: QTextStyles.labelMedium.copyWith(
                                      color: selected
                                          ? accentColor
                                          : theme.textSecondary,
                                      fontWeight: selected
                                          ? FontWeight.w700
                                          : FontWeight.w400,
                                    ),
                                  ),
                                  Text(
                                    f.description,
                                    style: const TextStyle(
                                      fontSize: 10,
                                      color: QColors.mediumGray,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  QTextField(
                    label: '设置密码(可选)',
                    hint: '输入密码保护压缩包',
                    obscureText: true,
                    onChanged: state.setPassword,
                  ),
                  if (state.password.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(
                          Icons.check_circle_rounded,
                          size: 14,
                          color: theme.successColor,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '已设置密码保护',
                          style: QTextStyles.labelSmall.copyWith(
                            color: theme.successColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCompressProgress(
    QThemeData theme,
    Color accentColor,
    ZipshareState state,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.textHint.withValues(alpha: 0.08)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.compress_rounded,
                  color: accentColor,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '正在压缩文件...',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${(state.compressProgress * 100).toStringAsFixed(0)}% 完成',
                      style: QTextStyles.bodySmall,
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: 44,
                height: 44,
                child: CircularProgressIndicator(
                  value: state.compressProgress,
                  strokeWidth: 4,
                  strokeCap: StrokeCap.round,
                  backgroundColor: theme.textHint.withValues(alpha: 0.1),
                  valueColor: AlwaysStoppedAnimation(accentColor),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: state.compressProgress,
              backgroundColor: theme.textHint.withValues(alpha: 0.08),
              valueColor: AlwaysStoppedAnimation(accentColor),
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFileCard(FileItem file, QThemeData theme, ZipshareState state) {
    final isImage = [
      '.jpg',
      '.jpeg',
      '.png',
      '.gif',
      '.webp',
      '.bmp',
    ].any((ext) => file.name.toLowerCase().endsWith(ext));
    final isDoc = [
      '.pdf',
      '.doc',
      '.docx',
      '.txt',
      '.xls',
      '.xlsx',
      '.ppt',
      '.pptx',
    ].any((ext) => file.name.toLowerCase().endsWith(ext));
    final isVideo = [
      '.mp4',
      '.avi',
      '.mov',
      '.mkv',
      '.wmv',
    ].any((ext) => file.name.toLowerCase().endsWith(ext));
    final isArchive = [
      '.zip',
      '.rar',
      '.7z',
      '.tar',
      '.gz',
    ].any((ext) => file.name.toLowerCase().endsWith(ext));

    IconData fileIcon;
    Color fileColor;
    if (isImage) {
      fileIcon = Icons.image_rounded;
      fileColor = const Color(0xFF4CAF50);
    } else if (isDoc) {
      fileIcon = Icons.description_rounded;
      fileColor = const Color(0xFF2196F3);
    } else if (isVideo) {
      fileIcon = Icons.video_file_rounded;
      fileColor = const Color(0xFFF44336);
    } else if (isArchive) {
      fileIcon = Icons.folder_zip_rounded;
      fileColor = const Color(0xFFFF9800);
    } else {
      fileIcon = Icons.insert_drive_file_rounded;
      fileColor = const Color(0xFF9E9E9E);
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: theme.textHint.withValues(alpha: 0.06)),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: fileColor.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(fileIcon, color: fileColor, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    file.name,
                    style: QTextStyles.bodyMedium.copyWith(
                      color: theme.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    file.displaySize,
                    style: QTextStyles.bodySmall.copyWith(
                      color: theme.textHint,
                    ),
                  ),
                ],
              ),
            ),
            GestureDetector(
              onTap: () => state.removeFile(file.path),
              child: Icon(
                Icons.close_rounded,
                size: 18,
                color: theme.errorColor.withValues(alpha: 0.5),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}
