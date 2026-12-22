import 'dart:io' show Platform;
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:design/design.dart';
import 'package:native/native.dart';
import '../models/quick_links.dart';

/// 快捷入口页面 - 控制中心 + 家族应用 + 外部快捷方式 + 系统设置
class ShortcutsScreen extends StatefulWidget {
  const ShortcutsScreen({super.key});
  @override
  State<ShortcutsScreen> createState() => _ShortcutsScreenState();
}

class _ShortcutsScreenState extends State<ShortcutsScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  /// 快捷开关状态
  final Map<String, bool> _toggleStates = {
    'wifi': true,
    'bluetooth': true,
    'flashlight': false,
    'airplane': false,
    'silent': false,
    'rotation': false,
    'power_saver': false,
    'settings': false,
  };

  /// 已安装包名集合
  Set<String> _installedPackages = {};

  /// 快捷开关定义
  static const _quickToggles = <_ToggleDef>[
    _ToggleDef(id: 'wifi', label: 'WiFi', icon: Icons.wifi),
    _ToggleDef(id: 'bluetooth', label: '蓝牙', icon: Icons.bluetooth),
    _ToggleDef(id: 'flashlight', label: '手电', icon: Icons.flashlight_on_outlined),
    _ToggleDef(id: 'airplane', label: '飞行', icon: Icons.flight_takeoff_outlined),
    _ToggleDef(id: 'silent', label: '静音', icon: Icons.volume_off_outlined),
    _ToggleDef(id: 'rotation', label: '旋转', icon: Icons.screen_rotation_outlined),
    _ToggleDef(id: 'power_saver', label: '省电', icon: Icons.battery_saver_outlined),
    _ToggleDef(id: 'settings', label: '设置', icon: Icons.settings_outlined),
  ];

  /// 清诚家族应用
  static const _familyApps = <_FamilyApp>[
    _FamilyApp(name: 'AI大脑', initial: 'AI', color: QColors.flameOrange, pkg: 'com.qingcheng.brain'),
    _FamilyApp(name: '健康', initial: '健', color: QColors.sproutGreenDark, pkg: 'com.qingcheng.health'),
    _FamilyApp(name: '笔记', initial: '记', color: QColors.deepForest, pkg: 'com.qingcheng.notes'),
    _FamilyApp(name: '碎银子', initial: '碎', color: QColors.warmBronzeDark, pkg: 'com.qingcheng.money'),
    _FamilyApp(name: '打工计时', initial: '计', color: QColors.warmBronzeDark, pkg: 'com.qingcheng.worktimer'),
    _FamilyApp(name: '翻译', initial: '译', color: QColors.flameOrange, pkg: 'com.qingcheng.translate'),
    _FamilyApp(name: '日历', initial: '历', color: QColors.deepForest, pkg: 'com.qingcheng.calendar'),
  ];

  /// 展示的快捷方式分类（外部 APP）
  static const _shortcutCategories = [
    LinkCategory.pay,
    LinkCategory.shopping,
    LinkCategory.social,
  ];

  /// 系统设置入口（精选）
  static const _systemSettings = <_SettingEntries>[
    _SettingEntries.wifi,
    _SettingEntries.display,
    _SettingEntries.sound,
    _SettingEntries.developer,
    _SettingEntries.permission,
    _SettingEntries.storage,
  ];

  @override
  void initState() {
    super.initState();
    _loadInstalledPackages();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadInstalledPackages() async {
    final apps = await PackageManager.getInstalledApps();
    if (apps.isNotEmpty) {
      setState(() => _installedPackages = apps.map((a) => a.packageName).toSet());
    } else if (Platform.isAndroid) {
      setState(() => _installedPackages = {});
    } else {
      // 桌面端：全部标记为已安装以便预览
      setState(() {
        _installedPackages = QuickLinksLibrary.links.map((l) => l.packageName).toSet();
      });
    }
  }

  List<QuickLink> get _filteredLinks {
    var links = _searchQuery.isEmpty
        ? QuickLinksLibrary.links
        : QuickLinksLibrary.search(_searchQuery);
    return links.where(_isInstalled).toList();
  }

  bool _isInstalled(QuickLink link) =>
      _installedPackages.isEmpty ||
      _installedPackages.contains(link.packageName);

  Future<void> _launchLink(QuickLink link) async {
    try {
      final uri = Uri.parse(link.scheme);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
        return;
      }
      final marketUri = Uri.parse('market://details?id=${link.packageName}');
      if (await canLaunchUrl(marketUri)) {
        await launchUrl(marketUri, mode: LaunchMode.externalApplication);
        return;
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('未安装 ${link.name}'), duration: const Duration(seconds: 1)),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('无法打开 ${link.name}'), duration: const Duration(seconds: 1)),
      );
    }
  }

  Future<void> _openFamilyApp(_FamilyApp app) async {
    // 家族应用通过包名启动（Android），桌面端提示
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('打开 ${app.name}'), duration: const Duration(seconds: 1)),
    );
  }

  Future<void> _openSystemSetting(_SettingEntries entry) async {
    final opened = await SystemActions.openSettingAction(entry.action);
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('打开 ${entry.label}'), duration: const Duration(seconds: 1)),
      );
    }
  }

  void _onToggle(String id) {
    setState(() => _toggleStates[id] = !(_toggleStates[id] ?? false));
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
            '快捷',
            style: QTextStyles.titleLarge.copyWith(
              color: theme.textPrimary,
              fontWeight: FontWeight.w800,
              fontSize: 17,
            ),
          ),
          const Spacer(),
          GestureDetector(
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('编辑快捷方式'),
                  duration: Duration(seconds: 1),
                ),
              );
            },
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: QColors.warmMuted,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.tune,
                size: 18,
                color: theme.textPrimary,
              ),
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
        // 搜索栏
        SliverToBoxAdapter(child: _buildSearchBar(theme)),
        // 快捷开关
        SliverToBoxAdapter(child: _buildToggleSection(theme)),
        // 清诚家族应用
        SliverToBoxAdapter(child: _buildFamilySection(theme)),
        // 常用快捷方式（按分类）
        ..._buildShortcutSections(theme),
        // 系统设置入口
        SliverToBoxAdapter(child: _buildSettingsSection(theme)),
        const SliverToBoxAdapter(child: SizedBox(height: 100)),
      ],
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
                controller: _searchController,
                onChanged: (v) => setState(() => _searchQuery = v),
                style: QTextStyles.bodyLarge.copyWith(color: theme.textPrimary),
                decoration: InputDecoration(
                  hintText: '搜索应用、快捷方式、设置...',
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
                  setState(() => _searchQuery = '');
                },
                child: Icon(Icons.close, size: 16, color: QColors.warmSubtleForeground),
              ),
          ],
        ),
      ),
    );
  }

  // ===================== 分类标题行 =====================
  Widget _buildCategoryRow(String label, {String? meta, Color? barColor}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 16,
            decoration: BoxDecoration(
              color: barColor ?? QThemeProvider.of(context).primaryColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: QTextStyles.titleMedium.copyWith(
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
          if (meta != null) ...[
            const Spacer(),
            Text(
              meta,
              style: QTextStyles.bodySmall.copyWith(
                color: QColors.warmMutedForeground,
                fontSize: 12.5,
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ===================== 快捷开关 =====================
  Widget _buildToggleSection(QThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildCategoryRow('快捷开关', meta: '控制中心'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.cardColor,
              border: Border.all(color: QColors.warmBorder),
              borderRadius: BorderRadius.circular(16),
            ),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 1.0,
              ),
              itemCount: _quickToggles.length,
              itemBuilder: (ctx, i) => _buildToggleTile(_quickToggles[i], theme),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildToggleTile(_ToggleDef toggle, QThemeData theme) {
    final isOn = _toggleStates[toggle.id] ?? false;
    return GestureDetector(
      onTap: () => _onToggle(toggle.id),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        decoration: BoxDecoration(
          color: isOn ? theme.primaryColor : QColors.warmMuted,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              toggle.icon,
              size: 22,
              color: isOn ? QColors.pureWhite : QColors.warmMutedForeground,
            ),
            const SizedBox(height: 6),
            Text(
              toggle.label,
              style: QTextStyles.labelSmall.copyWith(
                color: isOn ? QColors.pureWhite : QColors.warmMutedForeground,
                fontWeight: FontWeight.w600,
                fontSize: 11.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ===================== 清诚家族应用 =====================
  Widget _buildFamilySection(QThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildCategoryRow('清诚家族', meta: '${_familyApps.length} 个应用'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.cardColor,
              border: Border.all(color: QColors.warmBorder),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 0.82,
                  ),
                  itemCount: _familyApps.length,
                  itemBuilder: (ctx, i) => _buildFamilyTile(_familyApps[i], theme),
                ),
                const SizedBox(height: 12),
                GestureDetector(
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('查看全部家族应用'),
                        duration: Duration(seconds: 1),
                      ),
                    );
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: theme.primaryColor.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.grid_view, size: 16, color: theme.primaryColor),
                        const SizedBox(width: 4),
                        Text(
                          '查看全部家族应用',
                          style: QTextStyles.labelMedium.copyWith(
                            color: theme.primaryColor,
                            fontWeight: FontWeight.w700,
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFamilyTile(_FamilyApp app, QThemeData theme) {
    return GestureDetector(
      onTap: () => _openFamilyApp(app),
      child: Column(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: app.color,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                app.initial,
                style: const TextStyle(
                  color: QColors.pureWhite,
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            app.name,
            style: QTextStyles.labelSmall.copyWith(
              color: theme.textPrimary,
              fontWeight: FontWeight.w600,
              fontSize: 11,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  // ===================== 常用快捷方式（外部 APP） =====================
  List<Widget> _buildShortcutSections(QThemeData theme) {
    final sections = <Widget>[];
    for (final cat in _shortcutCategories) {
      final links = QuickLinksLibrary.getByCategory(cat);
      if (links.isEmpty) continue;
      final visibleLinks = links.where(_isInstalled).toList();
      if (visibleLinks.isEmpty) continue;

      sections.add(
        SliverToBoxAdapter(
          child: _buildCategoryRow(
            cat.label,
            meta: '一键直达',
            barColor: Color(cat.colorValue),
          ),
        ),
      );
      sections.add(
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 0.82,
            ),
            delegate: SliverChildBuilderDelegate(
              (ctx, i) => _buildShortcutTile(visibleLinks[i], theme),
              childCount: visibleLinks.length,
            ),
          ),
        ),
      );
    }
    return sections;
  }

  Widget _buildShortcutTile(QuickLink link, QThemeData theme) {
    final color = Color(int.parse(link.iconColor.replaceAll('#', '0xFF')));
    return GestureDetector(
      onTap: () => _launchLink(link),
      child: Container(
        decoration: BoxDecoration(
          color: theme.cardColor,
          border: Border.all(color: QColors.warmBorder),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(11),
              ),
              child: Center(
                child: Icon(
                  _getIcon(link.iconName),
                  color: QColors.pureWhite,
                  size: 20,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              link.name,
              style: QTextStyles.labelSmall.copyWith(
                color: theme.textPrimary,
                fontWeight: FontWeight.w600,
                fontSize: 11,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  // ===================== 系统设置入口 =====================
  Widget _buildSettingsSection(QThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildCategoryRow('系统设置', meta: '快速直达'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Container(
            decoration: BoxDecoration(
              color: theme.cardColor,
              border: Border.all(color: QColors.warmBorder),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: List.generate(_systemSettings.length, (i) {
                return Column(
                  children: [
                    _buildSettingItem(_systemSettings[i], theme),
                    if (i < _systemSettings.length - 1)
                      Divider(height: 1, color: QColors.warmDivider),
                  ],
                );
              }),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSettingItem(_SettingEntries entry, QThemeData theme) {
    return GestureDetector(
      onTap: () => _openSystemSetting(entry),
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
              child: Icon(entry.icon, size: 18, color: theme.primaryColor),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.label,
                    style: QTextStyles.bodyLarge.copyWith(
                      color: theme.textPrimary,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    entry.subtitle,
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

  // ===================== 搜索结果 =====================
  Widget _buildSearchResults(QThemeData theme) {
    final results = _filteredLinks;
    if (results.isEmpty) {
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
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: results.length,
      itemBuilder: (ctx, i) => _buildSearchListItem(results[i], theme),
    );
  }

  Widget _buildSearchListItem(QuickLink link, QThemeData theme) {
    final color = Color(int.parse(link.iconColor.replaceAll('#', '0xFF')));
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
          onTap: () => _launchLink(link),
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: Icon(_getIcon(link.iconName), color: QColors.pureWhite, size: 20),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        link.name,
                        style: QTextStyles.bodyLarge.copyWith(
                          color: theme.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${link.description} · ${link.category.label}',
                        style: QTextStyles.bodySmall.copyWith(
                          color: QColors.warmMutedForeground,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.open_in_new, size: 16, color: QColors.warmSubtleForeground),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ===================== 图标映射 =====================
  IconData _getIcon(String iconName) => switch (iconName) {
    'qr_code_scanner' => Icons.qr_code_scanner,
    'payments' => Icons.payments,
    'attach_money' => Icons.attach_money,
    'send' => Icons.send,
    'receipt_long' => Icons.receipt_long,
    'battery_charging_full' => Icons.battery_charging_full,
    'shopping_bag' => Icons.shopping_bag,
    'shopping_cart' => Icons.shopping_cart,
    'store_mall_directory' => Icons.store_mall_directory,
    'shopping_cart_checkout' => Icons.shopping_cart_checkout,
    'local_offer' => Icons.local_offer,
    'ramen_dining' => Icons.ramen_dining,
    'fastfood' => Icons.fastfood,
    'restaurant' => Icons.restaurant,
    'chat' => Icons.chat,
    'chat_bubble' => Icons.chat_bubble,
    'auto_stories' => Icons.auto_stories,
    'public' => Icons.public,
    'music_note' => Icons.music_note,
    'map' => Icons.map,
    'hotel' => Icons.hotel,
    'local_hospital' => Icons.local_hospital,
    'account_balance' => Icons.account_balance,
    _ => Icons.launch,
  };
}

// ===================== 数据模型 =====================

class _ToggleDef {
  final String id;
  final String label;
  final IconData icon;
  const _ToggleDef({required this.id, required this.label, required this.icon});
}

class _FamilyApp {
  final String name;
  final String initial;
  final Color color;
  final String pkg;
  const _FamilyApp({
    required this.name,
    required this.initial,
    required this.color,
    required this.pkg,
  });
}

/// 系统设置入口定义
class _SettingEntries {
  final String label;
  final String subtitle;
  final IconData icon;
  final String action;

  const _SettingEntries({
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.action,
  });

  static const wifi = _SettingEntries(
    label: 'WiFi 设置',
    subtitle: '无线网络连接',
    icon: Icons.wifi,
    action: 'ACTION_WIFI_SETTINGS',
  );
  static const display = _SettingEntries(
    label: '显示设置',
    subtitle: '亮度、暗色模式',
    icon: Icons.brightness_6_outlined,
    action: 'ACTION_DISPLAY_SETTINGS',
  );
  static const sound = _SettingEntries(
    label: '声音设置',
    subtitle: '音量、铃声',
    icon: Icons.volume_up_outlined,
    action: 'ACTION_SOUND_SETTINGS',
  );
  static const developer = _SettingEntries(
    label: '开发者选项',
    subtitle: 'USB 调试、高级设置',
    icon: Icons.code,
    action: 'ACTION_APPLICATION_DEVELOPMENT_SETTINGS',
  );
  static const permission = _SettingEntries(
    label: '权限管理',
    subtitle: '应用权限、通知',
    icon: Icons.shield_outlined,
    action: 'ACTION_APPLICATION_SETTINGS',
  );
  static const storage = _SettingEntries(
    label: '存储管理',
    subtitle: '空间清理',
    icon: Icons.storage_outlined,
    action: 'ACTION_INTERNAL_STORAGE_SETTINGS',
  );
}
