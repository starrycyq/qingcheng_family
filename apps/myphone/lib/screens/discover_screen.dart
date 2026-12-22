import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:design/design.dart';
import 'package:native/native.dart';
import '../models/recommended_apps.dart';

/// 发现页面 - 推荐实用但可能未安装的App
class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});
  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  /// 未安装的推荐App（实际项目通过MethodChannel检测）
  Set<String> _installedPackages = {};

  @override
  void initState() {
    super.initState();
    _loadInstalledPackages();
  }

  Future<void> _loadInstalledPackages() async {
    final apps = await PackageManager.getInstalledApps();
    if (apps.isNotEmpty) {
      setState(
        () => _installedPackages = apps.map((a) => a.packageName).toSet(),
      );
    } else {
      setState(() => _installedPackages = {});
    }
  }

  List<RecommendedApp> get _filteredApps {
    var apps = _searchQuery.isEmpty
        ? RecommendedApps.apps
        : RecommendedApps.search(_searchQuery);
    // 只显示未安装的
    return apps
        .where((a) => !_installedPackages.contains(a.packageName))
        .toList();
  }

  Future<void> _installApp(RecommendedApp app) async {
    try {
      final uri = Uri.parse(RecommendedApps.getMarketUrl(app.packageName));
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        final webUri = Uri.parse(RecommendedApps.getWebUrl(app.packageName));
        if (await canLaunchUrl(webUri)) {
          await launchUrl(webUri, mode: LaunchMode.externalApplication);
        }
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final filtered = _filteredApps;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _buildHeader(theme, filtered.length)),
          SliverToBoxAdapter(child: _buildSearchBar(theme)),
          if (_searchQuery.isEmpty)
            ..._buildCategorySections(filtered, theme)
          else
            _buildSearchResults(filtered, theme),
        ],
      ),
    );
  }

  Widget _buildHeader(QThemeData theme, int count) {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: theme.backgroundColor,
        border: Border(
          bottom: BorderSide(color: QColors.warmDivider, width: 1),
        ),
      ),
      alignment: Alignment.center,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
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
            '发现',
            style: QTextStyles.titleLarge.copyWith(
              color: theme.textPrimary,
              fontWeight: FontWeight.w800,
              fontSize: 17,
            ),
          ),
        ],
      ),
    );
  }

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
                  hintText: '搜索推荐应用...',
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

  List<Widget> _buildCategorySections(
    List<RecommendedApp> allApps,
    QThemeData theme,
  ) {
    final sections = <Widget>[];
    for (final cat in RecommendCategory.values) {
      final catApps = allApps.where((a) => a.category == cat).toList();
      if (catApps.isEmpty) continue;
      sections.add(
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 12),
            child: Row(
              children: [
                Container(
                  width: 6,
                  height: 22,
                  decoration: BoxDecoration(
                    color: Color(cat.colorValue),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  cat.label,
                  style: QTextStyles.titleMedium.copyWith(
                    color: theme.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Color(cat.colorValue).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${catApps.length}',
                    style: QTextStyles.labelSmall.copyWith(
                      color: Color(cat.colorValue),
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
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              childAspectRatio: 0.88,
            ),
            delegate: SliverChildBuilderDelegate(
              (ctx, i) => QAnimations.scaleIn(
                delay: Duration(milliseconds: i * 50),
                child: _buildAppCard(catApps[i], theme),
              ),
              childCount: catApps.length,
            ),
          ),
        ),
      );
    }
    return sections;
  }

  Widget _buildSearchResults(List<RecommendedApp> results, QThemeData theme) {
    return SliverPadding(
      padding: const EdgeInsets.all(20),
      sliver: results.isEmpty
          ? SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.app_blocking,
                      size: 56,
                      color: theme.textHint.withValues(alpha: 0.5),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '没有更多推荐',
                      style: QTextStyles.titleMedium.copyWith(
                        color: theme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : SliverList(
              delegate: SliverChildBuilderDelegate(
                (ctx, i) => QAnimations.slideIn(
                  delay: Duration(milliseconds: i * 30),
                  child: _buildAppListItem(results[i], theme),
                ),
                childCount: results.length,
              ),
            ),
    );
  }

  Widget _buildAppCard(RecommendedApp app, QThemeData theme) {
    final color = Color(int.parse(app.iconColor.replaceAll('#', '0xFF')));
    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(18),
        boxShadow: theme.shadows,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _installApp(app),
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        color.withValues(alpha: 0.9),
                        color.withValues(alpha: 0.6),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: color.withValues(alpha: 0.2),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Icon(
                      _getIcon(app.iconName),
                      color: Colors.white,
                      size: 26,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  app.name,
                  style: QTextStyles.labelLarge.copyWith(
                    color: theme.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  app.description,
                  style: QTextStyles.bodySmall.copyWith(
                    color: theme.textSecondary,
                    fontSize: 10,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '安装',
                    style: QTextStyles.labelSmall.copyWith(
                      color: color,
                      fontWeight: FontWeight.w700,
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

  Widget _buildAppListItem(RecommendedApp app, QThemeData theme) {
    final color = Color(int.parse(app.iconColor.replaceAll('#', '0xFF')));
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: theme.shadows,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _installApp(app),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        color.withValues(alpha: 0.9),
                        color.withValues(alpha: 0.65),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Icon(
                      _getIcon(app.iconName),
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        app.name,
                        style: QTextStyles.bodyLarge.copyWith(
                          color: theme.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${app.description} · ${app.category.label}',
                        style: QTextStyles.bodySmall.copyWith(
                          color: theme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                ElevatedButton(
                  onPressed: () => _installApp(app),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: color,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                  ),
                  child: const Text(
                    '安装',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData _getIcon(String name) => switch (name) {
    'train' => Icons.train,
    'directions_car' => Icons.directions_car,
    'map' => Icons.map,
    'local_hospital' => Icons.local_hospital,
    'account_balance' => Icons.account_balance,
    'medical_services' => Icons.medical_services,
    'shopping_bag' => Icons.shopping_bag,
    'store_mall_directory' => Icons.store_mall_directory,
    'local_offer' => Icons.local_offer,
    'restaurant' => Icons.restaurant,
    'fastfood' => Icons.fastfood,
    'rate_review' => Icons.rate_review,
    'chat' => Icons.chat,
    'chat_bubble' => Icons.chat_bubble,
    _ => Icons.launch,
  };
}
