import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import '../state/camera_state.dart';

/// 相册页面 - 增强版：批量操作 / 排序 / 强度调节
class GalleryScreen extends StatefulWidget {
  const GalleryScreen({super.key});
  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  bool _showFavorites = false;

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final state = context.watch<CameraState>();

    final displayPhotos = _showFavorites
        ? state.favoritePhotos
        : state.filteredPhotos;
    final isBatch = state.isBatchMode;

    return Scaffold(
      backgroundColor: theme.backgroundColor,
      body: CustomScrollView(
        slivers: [
          // 批量模式 AppBar
          if (isBatch)
            SliverAppBar(
              backgroundColor: theme.backgroundColor,
              pinned: true,
              leading: IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => state.clearSelection(),
              ),
              title: Text(
                '已选 ${state.selectedIds.length} 张',
                style: QTextStyles.titleMedium.copyWith(
                  fontWeight: FontWeight.w700,
                  color: theme.textPrimary,
                ),
              ),
              actions: [
                IconButton(
                  icon: Icon(Icons.favorite, color: theme.errorColor),
                  onPressed: () => state.batchFavorite(),
                  tooltip: '批量收藏',
                ),
                IconButton(
                  icon: Icon(Icons.delete_outline, color: theme.errorColor),
                  onPressed: () => _confirmBatchDelete(context, state),
                  tooltip: '批量删除',
                ),
              ],
            )
          else
            SliverToBoxAdapter(
              child: QAppHeader.gradient(
                icon: _showFavorites
                    ? Icons.favorite
                    : Icons.photo_library_outlined,
                title: _showFavorites ? '收藏' : '相册',
                subtitle:
                    '${state.totalPhotos} 张照片 · ${state.totalFavorites} 收藏',
                showBackButton: false,
                iconGradient: const [QColors.flameOrange, QColors.flameOrangeLight],
                backgroundGradient: [
                  QColors.flameOrange.withValues(alpha: 0.06),
                  theme.backgroundColor,
                ],
                actions: [
                  // 排序
                  PopupMenuButton<PhotoSortMode>(
                    icon: Icon(
                      PhotoSortMode.values
                          .firstWhere((m) => m == state.sortMode)
                          .icon,
                      size: 20,
                      color: theme.textSecondary,
                    ),
                    tooltip: '排序',
                    onSelected: (mode) => state.setSortMode(mode),
                    itemBuilder: (ctx) => PhotoSortMode.values
                        .map(
                          (mode) => PopupMenuItem(
                            value: mode,
                            child: Row(
                              children: [
                                Icon(mode.icon, size: 18),
                                const SizedBox(width: 8),
                                Text(mode.label),
                                if (mode == state.sortMode) ...[
                                  const Spacer(),
                                  Icon(
                                    Icons.check,
                                    size: 16,
                                    color: QColors.flameOrange,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        )
                        .toList(),
                  ),
                  // 收藏筛选
                  IconButton(
                    icon: Icon(
                      _showFavorites ? Icons.favorite : Icons.favorite_border,
                    ),
                    color: _showFavorites ? theme.errorColor : theme.textHint,
                    onPressed: () => setState(() {
                      _showFavorites = !_showFavorites;
                      state.clearSelection();
                    }),
                    tooltip: _showFavorites ? '全部照片' : '只看收藏',
                  ),
                ],
              ),
            ),

          // 搜索栏
          if (!isBatch)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: QTextField(
                  label: '',
                  hint: '搜索照片...',
                  onChanged: state.setSearchQuery,
                  prefixIcon: Icons.search,
                  suffix: state.searchQuery.isNotEmpty
                      ? IconButton(
                          icon: Icon(
                            Icons.clear,
                            size: 20,
                            color: theme.textHint,
                          ),
                          onPressed: () => state.setSearchQuery(''),
                        )
                      : null,
                ),
              ),
            ),

          // 照片网格
          if (displayPhotos.isEmpty)
            SliverFillRemaining(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      _showFavorites
                          ? Icons.favorite_border
                          : Icons.photo_library_outlined,
                      size: 64,
                      color: theme.textHint,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _showFavorites ? '暂无收藏' : '暂无照片',
                      style: QTextStyles.bodyMedium.copyWith(
                        color: theme.textHint,
                      ),
                    ),
                    if (!_showFavorites && state.photos.isEmpty)
                      Text(
                        '去魔镜页面拍照吧',
                        style: QTextStyles.bodySmall.copyWith(
                          color: theme.textHint,
                        ),
                      ),
                  ],
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.all(4),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 4,
                  crossAxisSpacing: 4,
                ),
                delegate: SliverChildBuilderDelegate(
                  (ctx, i) => _buildPhotoTile(displayPhotos[i], state, theme),
                  childCount: displayPhotos.length,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPhotoTile(PhotoItem photo, CameraState state, QThemeData theme) {
    final isSelected = state.selectedIds.contains(photo.id);
    final isBatch = state.isBatchMode;

    return GestureDetector(
      onTap: () {
        if (isBatch) {
          state.toggleSelectPhoto(photo.id);
        } else {
          _showPhotoDetail(context, photo, state, theme);
        }
      },
      onLongPress: () {
        if (!isBatch) state.toggleSelectPhoto(photo.id);
      },
      child: Container(
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(8),
          border: isSelected
              ? Border.all(color: QColors.flameOrange, width: 3)
              : null,
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // 照片预览
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.file(
                File(photo.path),
                fit: BoxFit.cover,
                errorBuilder: (ctx, error, child) => Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      photo.style?.icon ?? Icons.auto_awesome,
                      size: 36,
                      color: photo.style != null
                          ? QColors.flameOrange
                          : theme.textHint,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      photo.filterLabel,
                      style: QTextStyles.labelSmall.copyWith(
                        color: theme.textSecondary,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // 选中标记
            if (isBatch)
              Positioned(
                top: 4,
                left: 4,
                child: Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isSelected
                        ? QColors.flameOrange
                        : Colors.black38,
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                  child: isSelected
                      ? const Icon(Icons.check, size: 14, color: Colors.white)
                      : null,
                ),
              ),
            // 收藏标记
            if (photo.isFavorite && !isBatch)
              Positioned(
                top: 4,
                right: 4,
                child: Icon(Icons.favorite, size: 14, color: theme.errorColor),
              ),
            // 滤镜标签
            if (!isBatch)
              Positioned(
                bottom: 4,
                left: 4,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    photo.filterLabel,
                    style: TextStyle(
                      fontSize: 9,
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _showPhotoDetail(
    BuildContext context,
    PhotoItem photo,
    CameraState state,
    QThemeData theme,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            // 实时从 state 获取最新的照片数据
            final current = state.photos.firstWhere(
              (p) => p.id == photo.id,
              orElse: () => photo,
            );
            return Container(
              height: MediaQuery.of(context).size.height * 0.92,
              decoration: const BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Column(
                children: [
                  // 顶部栏：拖拽条 + 关闭按钮
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 8, 4),
                    child: Row(
                      children: [
                        const SizedBox(width: 28),
                        Expanded(
                          child: Center(
                            child: Container(
                              width: 40,
                              height: 4,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.3),
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          ),
                        ),
                        IconButton(
                          icon: Icon(
                            Icons.close,
                            color: Colors.white.withValues(alpha: 0.7),
                          ),
                          onPressed: () => Navigator.pop(ctx),
                        ),
                      ],
                    ),
                  ),
                  // 大图预览区
                  Expanded(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.03),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: QColors.flameOrange.withValues(alpha: 0.15),
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.file(
                          File(current.path),
                          fit: BoxFit.contain,
                          errorBuilder: (ctx, error, child) => Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  current.style?.icon ?? Icons.auto_awesome,
                                  size: 80,
                                  color: QColors.flameOrange,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  current.filterLabel,
                                  style: QTextStyles.titleLarge.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '强度 ${current.intensity}%',
                                  style: QTextStyles.bodySmall.copyWith(
                                    color: Colors.white.withValues(alpha: 0.4),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  // 底部操作栏
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 36),
                    child: Column(
                      children: [
                        // 拍摄时间
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.schedule,
                              size: 12,
                              color: Colors.white.withValues(alpha: 0.35),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${current.takenAt.month}/${current.takenAt.day} '
                              '${current.takenAt.hour}:'
                              '${current.takenAt.minute.toString().padLeft(2, '0')}',
                              style: QTextStyles.bodySmall.copyWith(
                                color: Colors.white.withValues(alpha: 0.35),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        // 操作按钮
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _buildDetailAction(
                              icon: current.isFavorite
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              label: current.isFavorite ? '已收藏' : '收藏',
                              color: current.isFavorite
                                  ? QColors.flameOrange
                                  : Colors.white,
                              onTap: () {
                                state.toggleFavorite(current.id);
                                setModalState(() {});
                              },
                            ),
                            _buildDetailAction(
                              icon: Icons.delete_outline,
                              label: '删除',
                              color: Colors.white,
                              onTap: () {
                                state.deletePhoto(current.id);
                                Navigator.pop(ctx);
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildDetailAction({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.08),
            ),
            child: Icon(icon, size: 22, color: color),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: color.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmBatchDelete(BuildContext context, CameraState state) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('确认删除'),
        content: Text('确定要删除选中的 ${state.selectedIds.length} 张照片吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              state.batchDelete();
              Navigator.pop(ctx);
            },
            child: const Text('删除', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
