import 'package:flutter/material.dart';
import 'package:design/design.dart';

/// 存储空间管理页面
class StorageScreen extends StatefulWidget {
  const StorageScreen({super.key});
  @override
  State<StorageScreen> createState() => _StorageScreenState();
}

class _StorageScreenState extends State<StorageScreen> {
  /// 存储数据（实际从MethodChannel获取）
  final double _totalGB = 128.0;
  final double _usedGB = 91.2;
  final double _systemGB = 18.5;
  final double _appsGB = 45.3;
  final double _mediaGB = 22.1;
  final double _otherGB = 5.3;

  double get usedPercent => (_usedGB / _totalGB) * 100;

  Color get storageColor {
    if (usedPercent >= 90) return const Color(0xFFEF4444);
    if (usedPercent >= 75) return const Color(0xFFF59E0B);
    return const Color(0xFF3B82F6);
  }

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _buildHeader(theme)),
          // 存储环图
          SliverToBoxAdapter(child: _buildStorageRing(theme)),
          // 分类详情
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 32, 20, 16),
              child: Text(
                '存储详情',
                style: QTextStyles.titleMedium.copyWith(
                  color: theme.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  _buildDetailRow(
                    theme,
                    icon: Icons.apps,
                    label: '应用',
                    value: '${_appsGB.toStringAsFixed(1)} GB',
                    percent: _appsGB / _usedGB * 100,
                    color: const Color(0xFF7C3AED),
                  ),
                  const SizedBox(height: 10),
                  _buildDetailRow(
                    theme,
                    icon: Icons.image,
                    label: '图片/视频',
                    value: '${_mediaGB.toStringAsFixed(1)} GB',
                    percent: _mediaGB / _usedGB * 100,
                    color: const Color(0xFFEC4899),
                  ),
                  const SizedBox(height: 10),
                  _buildDetailRow(
                    theme,
                    icon: Icons.android,
                    label: '系统',
                    value: '${_systemGB.toStringAsFixed(1)} GB',
                    percent: _systemGB / _usedGB * 100,
                    color: const Color(0xFF06B6D4),
                  ),
                  const SizedBox(height: 10),
                  _buildDetailRow(
                    theme,
                    icon: Icons.folder,
                    label: '其他文件',
                    value: '${_otherGB.toStringAsFixed(1)} GB',
                    percent: _otherGB / _usedGB * 100,
                    color: const Color(0xFF6B7280),
                  ),
                ],
              ),
            ),
          ),
          // 快捷操作
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 32, 20, 16),
              child: Text(
                '快捷操作',
                style: QTextStyles.titleMedium.copyWith(
                  color: theme.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Expanded(
                    child: _buildActionCard(
                      theme,
                      icon: Icons.cleaning_services,
                      label: '清理缓存',
                      color: const Color(0xFF10B981),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildActionCard(
                      theme,
                      icon: Icons.delete_sweep,
                      label: '卸载大应用',
                      color: const Color(0xFFEF4444),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildActionCard(
                      theme,
                      icon: Icons.folder_open,
                      label: '文件管理',
                      color: const Color(0xFF3B82F6),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }

  Widget _buildHeader(QThemeData theme) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [const Color(0xFF3B82F6), const Color(0xFF2563EB)],
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(20, 60, 20, 28),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.sd_storage, color: Colors.white, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '存储空间',
                  style: QTextStyles.headlineMedium.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '查看和管理存储使用情况',
                  style: QTextStyles.bodyMedium.copyWith(
                    color: Colors.white.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStorageRing(QThemeData theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(top: 30, bottom: 10),
        child: SizedBox(
          width: 220,
          height: 220,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // 背景圆环
              SizedBox(
                width: 200,
                height: 200,
                child: CircularProgressIndicator(
                  value: 1,
                  strokeWidth: 16,
                  backgroundColor: theme.cardColor,
                  color: theme.cardColor,
                ),
              ),
              // 进度圆环
              SizedBox(
                width: 200,
                height: 200,
                child: CircularProgressIndicator(
                  value: usedPercent / 100,
                  strokeWidth: 16,
                  backgroundColor: Colors.transparent,
                  color: storageColor,
                ),
              ),
              // 中心信息
              Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${usedPercent.toStringAsFixed(1)}%',
                    style: const TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF1F2937),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${_usedGB.toStringAsFixed(1)} / ${_totalGB.toStringAsFixed(0)} GB 已用',
                    style: QTextStyles.bodySmall.copyWith(
                      color: theme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${(_totalGB - _usedGB).toStringAsFixed(1)} GB 可用',
                    style: QTextStyles.labelSmall.copyWith(
                      color: storageColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(
    QThemeData theme, {
    required IconData icon,
    required String label,
    required String value,
    required double percent,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(14),
        boxShadow: theme.shadows,
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(child: Icon(icon, color: color, size: 20)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: QTextStyles.bodyLarge.copyWith(
                    color: theme.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: percent / 100,
                    backgroundColor: color.withValues(alpha: 0.08),
                    valueColor: AlwaysStoppedAnimation(color),
                    minHeight: 5,
                  ),
                ),
              ],
            ),
          ),
          Text(
            value,
            style: QTextStyles.titleMedium.copyWith(
              color: theme.textPrimary,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionCard(
    QThemeData theme, {
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: theme.shadows,
      ),
      child: Column(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(child: Icon(icon, color: color, size: 22)),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: QTextStyles.labelLarge.copyWith(
              color: theme.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
