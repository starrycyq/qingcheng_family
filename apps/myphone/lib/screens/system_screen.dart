import 'dart:io' show Platform;
import 'package:flutter/material.dart';
import 'package:design/design.dart';
import 'package:native/native.dart';
import '../models/system_entries.dart';
import '../models/rule_engine.dart';

/// 系统页面 - 当前设备 + 系统状态 + 系统设置 + 隐藏入口搜索
/// 对齐设计稿 mp-system.html，统一使用 forest 主色
class SystemScreen extends StatefulWidget {
  const SystemScreen({super.key});
  @override
  State<SystemScreen> createState() => _SystemScreenState();
}

class _SystemScreenState extends State<SystemScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  List<MatchResult>? _matchResults;

  /// 系统信息
  double _memoryPercent = 0;
  double _storagePercent = 0;
  int _batteryLevel = 0;
  bool _isCharging = false;
  String _deviceName = '';
  String _osVersion = '';
  String _resolution = '';

  @override
  void initState() {
    super.initState();
    _loadSystemInfo();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadSystemInfo() async {
    final sysInfo = await SystemInfo.get();
    if (!mounted) return;

    setState(() {
      _memoryPercent = sysInfo.memoryPercent;
      _storagePercent = sysInfo.storagePercent;
      _batteryLevel = sysInfo.batteryLevel;
      _isCharging = sysInfo.isCharging;

      if (sysInfo.deviceModel.isNotEmpty) {
        _deviceName = sysInfo.deviceModel;
        _osVersion = sysInfo.androidVersion;
      } else {
        // 桌面端 fallback
        _deviceName = Platform.isWindows
            ? 'Windows Desktop'
            : Platform.isMacOS
                ? 'Mac Desktop'
                : 'Linux Desktop';
        _osVersion = '${Platform.operatingSystem} ${Platform.operatingSystemVersion}';
      }

      // 屏幕分辨率
      final view = WidgetsBinding.instance.platformDispatcher.views.firstOrNull;
      if (view != null) {
        final size = view.physicalSize;
        _resolution = '${(size.width / view.devicePixelRatio).round()} × ${(size.height / view.devicePixelRatio).round()}';
      } else {
        _resolution = '未知';
      }
    });
  }

  void _onSearch(String query) {
    setState(() {
      _searchQuery = query.trim();
      if (_searchQuery.isNotEmpty) {
        _matchResults = RuleEngine.match(query);
      } else {
        _matchResults = null;
      }
    });
  }

  Future<void> _openEntry(SystemEntry entry) async {
    final action = entry.settingsAction;
    if (action.isNotEmpty) {
      final opened = await SystemActions.openSettingAction(action);
      if (opened) return;
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('打开: ${entry.name}'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  Future<void> _openSettingAction(String action) async {
    final opened = await SystemActions.openSettingAction(action);
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('无法打开此设置'), duration: const Duration(seconds: 1)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);

    return Scaffold(
      backgroundColor: theme.backgroundColor,
      body: Column(
        children: [
          _buildHeader(theme),
          Expanded(
            child: _searchQuery.isEmpty
                ? _buildMainContent(theme)
                : _buildSearchResults(theme),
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
            '系统',
            style: QTextStyles.titleLarge.copyWith(
              color: theme.textPrimary,
              fontWeight: FontWeight.w800,
              fontSize: 17,
            ),
          ),
          const Spacer(),
          GestureDetector(
            onTap: () => _openSettingAction('ACTION_SETTINGS'),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: QColors.warmMuted,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.settings_outlined, size: 18, color: theme.textPrimary),
            ),
          ),
          const SizedBox(width: 12),
        ],
      ),
    );
  }

  // ===================== 主内容 =====================
  Widget _buildMainContent(QThemeData theme) {
    return CustomScrollView(
      slivers: [
        // 当前设备卡片
        SliverToBoxAdapter(child: _buildDeviceCard(theme)),
        // 系统状态 2×2 网格
        SliverToBoxAdapter(child: _buildSystemStatus(theme)),
        // 系统设置列表
        SliverToBoxAdapter(child: _buildSettingsSection(theme)),
        // 更多入口搜索
        SliverToBoxAdapter(child: _buildSearchBar(theme)),
        ..._buildCategorySections(theme),
        const SliverToBoxAdapter(child: SizedBox(height: 100)),
      ],
    );
  }

  // ===================== 当前设备 =====================
  Widget _buildDeviceCard(QThemeData theme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.cardColor,
          border: Border.all(color: QColors.warmBorder),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 标题行
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: theme.primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.monitor_outlined, size: 20, color: theme.primaryColor),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '当前设备',
                        style: QTextStyles.bodyLarge.copyWith(
                          color: theme.textPrimary,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        '已连接 · 同步中',
                        style: QTextStyles.bodySmall.copyWith(
                          color: QColors.warmMutedForeground,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: theme.primaryColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '在线',
                    style: QTextStyles.labelSmall.copyWith(
                      color: theme.primaryColor,
                      fontWeight: FontWeight.w700,
                      fontSize: 11.5,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // 信息行
            _buildInfoRow(theme, '设备名称', _deviceName.isEmpty ? '未知设备' : _deviceName),
            Divider(height: 1, color: QColors.warmDivider),
            _buildInfoRow(theme, '操作系统', _osVersion.isEmpty ? '未知' : _osVersion),
            Divider(height: 1, color: QColors.warmDivider),
            _buildInfoRow(theme, '屏幕分辨率', _resolution.isEmpty ? '获取中...' : _resolution),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(QThemeData theme, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: QTextStyles.bodySmall.copyWith(
              color: QColors.warmSubtleForeground,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            value,
            style: QTextStyles.bodyLarge.copyWith(
              color: theme.textPrimary,
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  // ===================== 系统状态 =====================
  Widget _buildSystemStatus(QThemeData theme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 标题行
          Padding(
            padding: const EdgeInsets.only(left: 4, right: 4, bottom: 8),
            child: Row(
              children: [
                Text(
                  '系统状态',
                  style: QTextStyles.titleLarge.copyWith(
                    color: theme.textPrimary,
                    fontWeight: FontWeight.w800,
                    fontSize: 17,
                  ),
                ),
                const Spacer(),
                Text(
                  '实时监测',
                  style: QTextStyles.bodySmall.copyWith(
                    color: QColors.warmMutedForeground,
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
          ),
          // 2×2 网格
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.1,
            children: [
              _buildStatCard(
                theme,
                icon: Icons.memory_outlined,
                label: 'CPU使用率',
                value: '0',
                unit: '%',
                progress: 0,
              ),
              _buildStatCard(
                theme,
                icon: Icons.memory,
                label: '内存占用',
                value: _memoryPercent.toStringAsFixed(1),
                unit: '%',
                progress: _memoryPercent,
              ),
              _buildStatCard(
                theme,
                icon: Icons.storage_outlined,
                label: '存储空间',
                value: _storagePercent.toStringAsFixed(1),
                unit: '%',
                progress: _storagePercent,
              ),
              _buildStatCard(
                theme,
                icon: _isCharging ? Icons.battery_charging_full : Icons.battery_full,
                label: '电池状态',
                value: '$_batteryLevel',
                unit: '%',
                progress: _batteryLevel.toDouble(),
                badge: _isCharging ? '充电中' : null,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
    QThemeData theme, {
    required IconData icon,
    required String label,
    required String value,
    required String unit,
    required double progress,
    String? badge,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.cardColor,
        border: Border.all(color: QColors.warmBorder),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 图标 + 标签
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: theme.primaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 18, color: theme.primaryColor),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  style: QTextStyles.labelMedium.copyWith(
                    color: theme.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 12.5,
                  ),
                ),
              ),
            ],
          ),
          const Spacer(),
          // 数值
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: QTextStyles.headlineSmall.copyWith(
                  color: theme.textPrimary,
                  fontWeight: FontWeight.w800,
                  fontSize: 22,
                ),
              ),
              const SizedBox(width: 2),
              Text(
                unit,
                style: QTextStyles.bodySmall.copyWith(
                  color: QColors.warmMutedForeground,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          // 进度条
          if (badge != null)
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: (progress / 100).clamp(0.0, 1.0),
                      backgroundColor: QColors.warmMuted,
                      valueColor: AlwaysStoppedAnimation<Color>(theme.primaryColor),
                      minHeight: 6,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                  decoration: BoxDecoration(
                    color: theme.primaryColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    badge,
                    style: TextStyle(
                      fontSize: 10,
                      color: theme.primaryColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            )
          else
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: (progress / 100).clamp(0.0, 1.0),
                backgroundColor: QColors.warmMuted,
                valueColor: AlwaysStoppedAnimation<Color>(theme.primaryColor),
                minHeight: 6,
              ),
            ),
        ],
      ),
    );
  }

  // ===================== 系统设置列表 =====================
  Widget _buildSettingsSection(QThemeData theme) {
    const settings = [
      _SettingItem(label: '显示设置', subtitle: '亮度、分辨率', icon: Icons.brightness_6_outlined, action: 'ACTION_DISPLAY_SETTINGS'),
      _SettingItem(label: '网络设置', subtitle: 'WiFi、蓝牙、VPN', icon: Icons.wifi, action: 'ACTION_WIFI_SETTINGS'),
      _SettingItem(label: '开发者选项', subtitle: 'USB调试、模拟位置', icon: Icons.code, action: 'ACTION_APPLICATION_DEVELOPMENT_SETTINGS'),
      _SettingItem(label: '无障碍', subtitle: '字体大小、对比度', icon: Icons.accessibility_new_outlined, action: 'ACTION_ACCESSIBILITY_SETTINGS'),
      _SettingItem(label: '应用管理', subtitle: '已安装应用', icon: Icons.apps_outlined, action: 'ACTION_APPLICATION_SETTINGS'),
      _SettingItem(label: '存储管理', subtitle: '空间清理', icon: Icons.storage_outlined, action: 'ACTION_INTERNAL_STORAGE_SETTINGS'),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, right: 4, bottom: 8),
            child: Row(
              children: [
                Text(
                  '系统设置',
                  style: QTextStyles.titleLarge.copyWith(
                    color: theme.textPrimary,
                    fontWeight: FontWeight.w800,
                    fontSize: 17,
                  ),
                ),
                const Spacer(),
                Text(
                  '${settings.length} 项',
                  style: QTextStyles.bodySmall.copyWith(
                    color: QColors.warmMutedForeground,
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: theme.cardColor,
              border: Border.all(color: QColors.warmBorder),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: List.generate(settings.length, (i) {
                return Column(
                  children: [
                    _buildSettingItem(settings[i], theme),
                    if (i < settings.length - 1)
                      Divider(height: 1, color: QColors.warmDivider),
                  ],
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingItem(_SettingItem item, QThemeData theme) {
    return GestureDetector(
      onTap: () => _openSettingAction(item.action),
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: theme.primaryColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(item.icon, size: 18, color: theme.primaryColor),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.label,
                    style: QTextStyles.bodyLarge.copyWith(
                      color: theme.textPrimary,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    item.subtitle,
                    style: QTextStyles.bodySmall.copyWith(
                      color: QColors.warmMutedForeground,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, size: 18, color: QColors.warmSubtleForeground),
          ],
        ),
      ),
    );
  }

  // ===================== 搜索栏（更多入口） =====================
  Widget _buildSearchBar(QThemeData theme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, right: 4, bottom: 8),
            child: Row(
              children: [
                Text(
                  '更多系统入口',
                  style: QTextStyles.titleLarge.copyWith(
                    color: theme.textPrimary,
                    fontWeight: FontWeight.w800,
                    fontSize: 17,
                  ),
                ),
                const Spacer(),
                Text(
                  '支持拼音搜索',
                  style: QTextStyles.bodySmall.copyWith(
                    color: QColors.warmMutedForeground,
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
          ),
          Container(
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
                    controller: _searchController,
                    onChanged: _onSearch,
                    style: QTextStyles.bodyLarge.copyWith(color: theme.textPrimary),
                    decoration: InputDecoration(
                      hintText: '搜索系统设置（关键词、拼音）...',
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
                    onTap: () {
                      _searchController.clear();
                      _onSearch('');
                    },
                    child: Icon(Icons.close, size: 16, color: QColors.warmSubtleForeground),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ===================== 搜索结果 =====================
  Widget _buildSearchResults(QThemeData theme) {
    final results = _matchResults;
    if (results == null || results.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 56, color: QColors.warmSubtleForeground),
            const SizedBox(height: 12),
            Text(
              '无匹配结果',
              style: QTextStyles.titleMedium.copyWith(color: theme.textSecondary),
            ),
            const SizedBox(height: 8),
            Text(
              '试试拼音或关键词搜索',
              style: QTextStyles.bodySmall.copyWith(color: theme.textHint),
            ),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: results.length,
      itemBuilder: (ctx, i) {
        final mr = results[i];
        final isHigh = RuleEngine.isHighConfidence(mr);
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: BorderRadius.circular(12),
            border: isHigh
                ? Border.all(color: theme.primaryColor.withValues(alpha: 0.5), width: 1.5)
                : Border.all(color: QColors.warmBorder),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => _openEntry(mr.entry),
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: theme.primaryColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        _getCategoryIcon(mr.entry.category),
                        size: 20,
                        color: theme.primaryColor,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            mr.entry.name,
                            style: QTextStyles.bodyLarge.copyWith(
                              color: theme.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            mr.entry.description,
                            style: QTextStyles.bodySmall.copyWith(
                              color: QColors.warmMutedForeground,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right, size: 18, color: QColors.warmSubtleForeground),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // ===================== 分类入口（默认展示） =====================
  IconData _getCategoryIcon(EntryCategory cat) => switch (cat) {
    EntryCategory.developer => Icons.code,
    EntryCategory.permission => Icons.shield_outlined,
    EntryCategory.battery => Icons.battery_full_outlined,
    EntryCategory.storage => Icons.storage_outlined,
    EntryCategory.network => Icons.wifi,
    EntryCategory.system => Icons.settings_outlined,
    EntryCategory.security => Icons.lock_outline,
    EntryCategory.accessibility => Icons.accessibility_new_outlined,
    EntryCategory.appManage => Icons.apps_outlined,
    EntryCategory.hidden => Icons.visibility_off_outlined,
  };

  List<Widget> _buildCategorySections(QThemeData theme) {
    final sections = <Widget>[];
    for (final cat in EntryCategory.values) {
      final entries = HiddenEntriesLibrary.getByCategory(cat);
      if (entries.isEmpty) continue;

      sections.add(
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                Container(
                  width: 4,
                  height: 16,
                  decoration: BoxDecoration(
                    color: theme.primaryColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  cat.label,
                  style: QTextStyles.titleMedium.copyWith(
                    color: theme.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: theme.primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${entries.length}',
                    style: QTextStyles.labelSmall.copyWith(
                      color: theme.primaryColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      sections.add(
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (ctx, i) => _buildEntryCard(entries[i], theme),
              childCount: entries.length,
            ),
          ),
        ),
      );
    }
    return sections;
  }

  Widget _buildEntryCard(SystemEntry entry, QThemeData theme) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: theme.cardColor,
        border: Border.all(color: QColors.warmBorder),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _openEntry(entry),
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: theme.primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    _getCategoryIcon(entry.category),
                    size: 20,
                    color: theme.primaryColor,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry.name,
                        style: QTextStyles.bodyLarge.copyWith(
                          color: theme.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        entry.description,
                        style: QTextStyles.bodySmall.copyWith(
                          color: QColors.warmMutedForeground,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, size: 18, color: QColors.warmSubtleForeground),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 系统设置项数据
class _SettingItem {
  final String label;
  final String subtitle;
  final IconData icon;
  final String action;

  const _SettingItem({
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.action,
  });
}
