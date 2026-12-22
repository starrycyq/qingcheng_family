import 'package:flutter/material.dart';
import 'package:design/design.dart';
import '../data/term_data.dart';

/// 术语翻译页面
class TermScreen extends StatefulWidget {
  const TermScreen({super.key});

  @override
  State<TermScreen> createState() => _TermScreenState();
}

class _TermScreenState extends State<TermScreen> {
  static const _accentColor = Color(0xFF00BCD4);

  bool _isShowingDetail = false;
  TermCategoryInfo? _selectedCategory;
  String _searchQuery = '';
  Term? _expandedTerm;

  void _openCategory(TermCategoryInfo category) {
    setState(() {
      _selectedCategory = category;
      _isShowingDetail = true;
      _searchQuery = '';
      _expandedTerm = null;
    });
  }

  void _backToCategories() {
    setState(() {
      _isShowingDetail = false;
      _selectedCategory = null;
      _searchQuery = '';
      _expandedTerm = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);

    return Scaffold(
      backgroundColor: theme.backgroundColor,
      body: _isShowingDetail
          ? _buildDetailView(theme)
          : _buildCategoryListView(theme),
    );
  }

  // ===== 分类列表视图 =====

  Widget _buildCategoryListView(QThemeData theme) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: QAppHeader.gradient(
            icon: Icons.school,
            title: '术语翻译',
            subtitle: '622条黑话→人话',
            showBackButton: true,
            iconGradient: const [_accentColor, Color(0xFF4DD0E1)],
            backgroundGradient: [
              _accentColor.withValues(alpha: 0.06),
              theme.backgroundColor,
            ],
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 8)),
        SliverToBoxAdapter(child: _buildCategoryCountHeader(theme)),
        SliverPadding(
          padding: QSpacing.pagePadding.copyWith(top: 12, bottom: 0),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) =>
                  _buildCategoryCard(termCategoryInfo[index], theme),
              childCount: termCategoryInfo.length,
            ),
          ),
        ),
        const SliverPadding(padding: EdgeInsets.only(bottom: 32)),
      ],
    );
  }

  Widget _buildCategoryCountHeader(QThemeData theme) {
    return Padding(
      padding: QSpacing.pagePadding.copyWith(top: 0, bottom: 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '选择领域，查看该领域的黑话翻译',
            style: QTextStyles.bodyMedium.copyWith(color: theme.textSecondary),
          ),
          const SizedBox(height: 4),
          Text(
            '共 622 条术语',
            style: QTextStyles.titleMedium.copyWith(
              color: theme.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryCard(TermCategoryInfo category, QThemeData theme) {
    final color = Color(category.color);

    return GestureDetector(
      onTap: () => _openCategory(category),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(category.icon, size: 28, color: Color(category.color)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category.name,
                    style: QTextStyles.titleMedium.copyWith(
                      color: color,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${category.count} 条术语',
                    style: QTextStyles.bodySmall.copyWith(
                      color: theme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: color, size: 24),
          ],
        ),
      ),
    );
  }

  // ===== 术语详情视图 =====

  Widget _buildDetailView(QThemeData theme) {
    final category = _selectedCategory!;
    final color = Color(category.color);

    // 根据分类名找到完整数据
    final categoryData = termCategoriesData.firstWhere(
      (d) => d.name == category.name,
    );

    final allTerms = categoryData.terms;

    // 过滤
    final filteredTerms = _searchQuery.isEmpty
        ? allTerms
        : allTerms.where((t) {
            final q = _searchQuery.toLowerCase();
            return t.abbr.toLowerCase().contains(q) ||
                t.full.toLowerCase().contains(q) ||
                t.desc.toLowerCase().contains(q);
          }).toList();

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: QAppHeader.gradient(
            icon: Icons.arrow_back_ios,
            title: category.name,
            subtitle: '${category.count} 条术语',
            iconGradient: [color, color],
            backgroundGradient: [
              color.withValues(alpha: 0.06),
              theme.backgroundColor,
            ],
            showBackButton: true,
            onBack: _backToCategories,
            iconColor: Colors.white,
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 8)),
        SliverToBoxAdapter(child: _buildSearchBar(theme)),
        SliverToBoxAdapter(
          child: _buildFilterCount(
            filteredTerms.length,
            allTerms.length,
            theme,
          ),
        ),
        SliverPadding(
          padding: QSpacing.pagePadding.copyWith(top: 8, bottom: 0),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) =>
                  _buildTermItem(filteredTerms[index], color, theme),
              childCount: filteredTerms.length,
            ),
          ),
        ),
        const SliverPadding(padding: EdgeInsets.only(bottom: 32)),
      ],
    );
  }

  Widget _buildSearchBar(QThemeData theme) {
    return Padding(
      padding: QSpacing.pagePadding.copyWith(top: 0, bottom: 0),
      child: QTextField(
        label: '',
        hint: '输入缩写、全称或关键词',
        onChanged: (v) => setState(() {
          _searchQuery = v;
          _expandedTerm = null;
        }),
        suffix: _searchQuery.isNotEmpty
            ? GestureDetector(
                onTap: () => setState(() {
                  _searchQuery = '';
                  _expandedTerm = null;
                }),
                child: const Icon(
                  Icons.clear_rounded,
                  size: 18,
                  color: QColors.mediumGray,
                ),
              )
            : null,
      ),
    );
  }

  Widget _buildFilterCount(int filtered, int total, QThemeData theme) {
    return Padding(
      padding: QSpacing.pagePadding.copyWith(top: 8, bottom: 0),
      child: Text(
        '当前显示 $filtered 条',
        style: QTextStyles.bodySmall.copyWith(color: theme.textSecondary),
      ),
    );
  }

  Widget _buildTermItem(Term term, Color color, QThemeData theme) {
    final isExpanded = _expandedTerm == term;

    return GestureDetector(
      onTap: () => setState(() {
        _expandedTerm = isExpanded ? null : term;
      }),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: theme.textHint.withValues(alpha: 0.08)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Text(
                        term.abbr,
                        style: QTextStyles.titleMedium.copyWith(
                          color: color,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Text(
                          '·',
                          style: QTextStyles.bodyMedium.copyWith(
                            color: theme.textSecondary,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          term.full,
                          style: QTextStyles.bodyMedium.copyWith(
                            color: theme.textPrimary,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                AnimatedRotation(
                  turns: isExpanded ? 0.5 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: Icon(
                    Icons.chevron_right,
                    size: 20,
                    color: theme.textHint,
                  ),
                ),
              ],
            ),
            if (isExpanded) ...[
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  term.desc,
                  style: QTextStyles.bodyMedium.copyWith(
                    color: theme.textPrimary,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
