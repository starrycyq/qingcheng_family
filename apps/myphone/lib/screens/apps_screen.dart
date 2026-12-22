import 'package:flutter/material.dart';
import 'package:design/design.dart';
import 'package:native/native.dart';

/// 应用管理页面 - 对齐设计稿 mp-apps.html
/// 统一使用 forest 主色，移除花哨的多色卡片
class AppsScreen extends StatefulWidget {
  const AppsScreen({super.key});
  @override
  State<AppsScreen> createState() => _AppsScreenState();
}

class _AppsScreenState extends State<AppsScreen> {
  String _searchQuery = '';
  String _filter = '全部'; // 全部 / 系统应用 / 用户应用

  /// 已安装应用列表
  List<_InstalledApp> _installedApps = [];
  int _systemAppCount = 0;
  int _userAppCount = 0;

  @override
  void initState() {
    super.initState();
    _loadApps();
  }

  Future<void> _loadApps() async {
    final apps = await PackageManager.getInstalledApps();
    if (!mounted) return;

    if (apps.isNotEmpty) {
      setState(() {
        _installedApps = apps
            .map((a) => _InstalledApp(
                  name: a.name,
                  packageName: a.packageName,
                  isSystemApp: a.isSystemApp,
                ))
            .toList();
        _systemAppCount = apps.where((a) => a.isSystemApp).length;
        _userAppCount = apps.where((a) => !a.isSystemApp).length;
      });
    } else {
      _loadFallbackApps();
    }
  }

  /// 桌面端 fallback
  void _loadFallbackApps() {
    final fallback = [
      const _InstalledApp(name: '打工计时', packageName: 'com.qingcheng.work_timer'),
      const _InstalledApp(name: '清诚快搜', packageName: 'com.qingcheng.quick_search'),
      const _InstalledApp(name: '师声', packageName: 'com.qingcheng.shisheng'),
      const _InstalledApp(name: '白雪魔镜', packageName: 'com.qingcheng.snow_white'),
      const _InstalledApp(name: '超级执行器', packageName: 'com.qingcheng.super_executor'),
      const _InstalledApp(name: '清诚笔记', packageName: 'com.qingcheng.notes'),
      const _InstalledApp(name: 'AI大脑', packageName: 'com.qingcheng.brain'),
      const _InstalledApp(name: '健康管理', packageName: 'com.qingcheng.health'),
      const _InstalledApp(name: '碎银子', packageName: 'com.qingcheng.suiyinzi'),
      const _InstalledApp(name: '翻译', packageName: 'com.qingcheng.translate'),
      const _InstalledApp(name: '日历', packageName: 'com.qingcheng.calendar'),
    ];
    setState(() {
      _installedApps = fallback;
      _systemAppCount = 0;
      _userAppCount = fallback.length;
    });
  }

  List<_InstalledApp> get _filteredApps {
    var apps = _installedApps;
    if (_filter == '系统应用') {
      apps = apps.where((a) => a.isSystemApp).toList();
    } else if (_filter == '用户应用') {
      apps = apps.where((a) => !a.isSystemApp).toList();
    }
    if (_searchQuery.isEmpty) return apps;
    final q = _searchQuery.toLowerCase();
    return apps.where((a) =>
        a.name.toLowerCase().contains(q) ||
        a.packageName.toLowerCase().contains(q)).toList();
  }

  /// 应用图标（首字）
  IconData _getAppIcon(String name) {
    // 家族应用使用对应图标
    if (name.contains('AI') || name.contains('大脑')) return Icons.psychology_outlined;
    if (name.contains('健康')) return Icons.favorite_outline;
    if (name.contains('旅游') || name.contains('旅行')) return Icons.flight_takeoff_outlined;
    if (name.contains('笔记') || name.contains('记')) return Icons.edit_note;
    if (name.contains('碎银') || name.contains('钱') || name.contains('财务')) return Icons.account_balance_wallet_outlined;
    if (name.contains('计时') || name.contains('打工')) return Icons.timer_outlined;
    if (name.contains('翻译')) return Icons.translate_outlined;
    if (name.contains('日历') || name.contains('历')) return Icons.calendar_today_outlined;
    if (name.contains('搜')) return Icons.search;
    if (name.contains('师') || name.contains('声')) return Icons.mic_outlined;
    if (name.contains('魔镜') || name.contains('白雪')) return Icons.camera_alt_outlined;
    if (name.contains('执行')) return Icons.bolt_outlined;
    return Icons.apps_outlined;
  }

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final filtered = _filteredApps;

    return Scaffold(
      backgroundColor: theme.backgroundColor,
      body: Column(
        children: [
          _buildHeader(theme),
          Expanded(
            child: CustomScrollView(
              slivers: [
                // 个人卡片
                SliverToBoxAdapter(child: _buildProfileCard(theme)),
                // 统计行
                SliverToBoxAdapter(child: _buildStatsRow(theme)),
                // 筛选标签
                SliverToBoxAdapter(child: _buildFilterTabs(theme)),
                // 搜索栏
                SliverToBoxAdapter(child: _buildSearchBar(theme)),
                // 应用列表标题
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Text(
                      '已安装应用 (${filtered.length})',
                      style: QTextStyles.titleMedium.copyWith(
                        color: theme.textPrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
                // 应用列表
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (ctx, i) => _buildAppItem(filtered[i], theme),
                      childCount: filtered.length,
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 100)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ===================== 头部 =====================
  Widget _buildHeader(QThemeData theme) {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: theme.backgroundColor,
        border: Border(
          bottom: BorderSide(color: QColors.warmDivider, width: 1),
        ),
      ),
      child: Row(
        children: [
          const SizedBox(width: 16),
          const Spacer(),
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: theme.primaryColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            '应用',
            style: QTextStyles.titleLarge.copyWith(
              color: theme.textPrimary,
              fontWeight: FontWeight.w800,
              fontSize: 17,
            ),
          ),
          const Spacer(),
          GestureDetector(
            onTap: () {
              // 搜索入口
            },
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: QColors.warmMuted,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.search, size: 18, color: theme.textPrimary),
            ),
          ),
          const SizedBox(width: 12),
        ],
      ),
    );
  }

  // ===================== 个人卡片 =====================
  Widget _buildProfileCard(QThemeData theme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.cardColor,
          border: Border.all(color: QColors.warmBorder),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: theme.primaryColor,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  'QC',
                  style: TextStyle(
                    color: QColors.pureWhite,
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '清诚用户',
                    style: QTextStyles.bodyLarge.copyWith(
                      color: theme.textPrimary,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Family ID: qc_2026',
                    style: QTextStyles.bodySmall.copyWith(
                      color: QColors.warmSubtleForeground,
                      fontSize: 11.5,
                    ),
                  ),
                ],
              ),
            ),
            GestureDetector(
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('编辑资料'), duration: Duration(seconds: 1)),
                );
              },
              child: Text(
                '编辑',
                style: QTextStyles.labelMedium.copyWith(
                  color: theme.primaryColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ===================== 统计行 =====================
  Widget _buildStatsRow(QThemeData theme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          color: theme.cardColor,
          border: Border.all(color: QColors.warmBorder),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Expanded(child: _buildStatItem(theme, '${_installedApps.length}', '总数')),
            Container(
              width: 1,
              height: 32,
              color: QColors.warmDivider,
            ),
            Expanded(child: _buildStatItem(theme, '$_systemAppCount', '系统')),
            Container(
              width: 1,
              height: 32,
              color: QColors.warmDivider,
            ),
            Expanded(child: _buildStatItem(theme, '$_userAppCount', '用户')),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(QThemeData theme, String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: QTextStyles.headlineSmall.copyWith(
            color: theme.primaryColor,
            fontWeight: FontWeight.w800,
            fontSize: 20,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: QTextStyles.bodySmall.copyWith(
            color: QColors.warmSubtleForeground,
            fontSize: 11.5,
          ),
        ),
      ],
    );
  }

  // ===================== 筛选标签 =====================
  Widget _buildFilterTabs(QThemeData theme) {
    final tabs = ['全部', '系统应用', '用户应用'];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Row(
        children: tabs.map((tab) {
          final isActive = _filter == tab;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => setState(() => _filter = tab),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: isActive
                      ? theme.primaryColor
                      : QColors.warmMuted,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  tab,
                  style: QTextStyles.labelSmall.copyWith(
                    color: isActive ? QColors.pureWhite : QColors.warmMutedForeground,
                    fontWeight: FontWeight.w600,
                    fontSize: 11.5,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // ===================== 搜索栏 =====================
  Widget _buildSearchBar(QThemeData theme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Container(
        decoration: BoxDecoration(
          color: QColors.warmMuted,
          borderRadius: BorderRadius.circular(999),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            Icon(Icons.search, size: 18, color: QColors.warmMutedForeground),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                onChanged: (v) => setState(() => _searchQuery = v.trim()),
                style: QTextStyles.bodyLarge.copyWith(color: theme.textPrimary),
                decoration: InputDecoration(
                  hintText: '搜索已安装应用...',
                  hintStyle: QTextStyles.bodyMedium.copyWith(
                    color: QColors.warmSubtleForeground,
                  ),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
            if (_searchQuery.isNotEmpty)
              GestureDetector(
                onTap: () => setState(() => _searchQuery = ''),
                child: Icon(Icons.close, size: 16, color: QColors.warmSubtleForeground),
              ),
          ],
        ),
      ),
    );
  }

  // ===================== 应用列表项 =====================
  Widget _buildAppItem(_InstalledApp app, QThemeData theme) {
    final isFamilyApp = app.packageName.startsWith('com.qingcheng.');
    final iconOpacity = isFamilyApp ? 0.16 : 0.10;

    return Container(
      margin: const EdgeInsets.only(bottom: 1),
      decoration: BoxDecoration(
        color: theme.cardColor,
        border: Border(
          bottom: BorderSide(color: QColors.warmDivider, width: 1),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('打开 ${app.name}'),
                duration: const Duration(seconds: 1),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                // 应用图标 - 统一使用主色
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: theme.primaryColor.withValues(alpha: iconOpacity),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    _getAppIcon(app.name),
                    size: 20,
                    color: theme.primaryColor,
                  ),
                ),
                const SizedBox(width: 12),
                // 应用名称 + 包名
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        app.name,
                        style: QTextStyles.bodyLarge.copyWith(
                          color: theme.textPrimary,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        app.packageName,
                        style: QTextStyles.bodySmall.copyWith(
                          color: QColors.warmSubtleForeground,
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ),
                ),
                // 打开按钮
                GestureDetector(
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('打开 ${app.name}'),
                        duration: const Duration(seconds: 1),
                      ),
                    );
                  },
                  child: Container(
                    height: 28,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      border: Border.all(color: theme.primaryColor, width: 1.5),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text(
                        '打开',
                        style: QTextStyles.labelSmall.copyWith(
                          color: theme.primaryColor,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 已安装应用数据
class _InstalledApp {
  final String name;
  final String packageName;
  final bool isSystemApp;

  const _InstalledApp({
    required this.name,
    required this.packageName,
    this.isSystemApp = false,
  });
}
