import 'package:flutter/material.dart';
import 'package:design/design.dart';
import '../core/business_core.dart';
import '../config/templates.dart';
import '../models/template.dart';

/// 文案模板库页面
class TemplateLibraryScreen extends StatefulWidget {
  final Function(CopywritingTemplate)? onTemplateSelected;

  const TemplateLibraryScreen({super.key, this.onTemplateSelected});

  @override
  State<TemplateLibraryScreen> createState() => _TemplateLibraryScreenState();
}

class _TemplateLibraryScreenState extends State<TemplateLibraryScreen> {
  TemplateCategory _selectedCategory = TemplateCategory.moments;
  String _searchQuery = '';
  List<CopywritingTemplate> _templates = [];
  bool _isLoading = true;
  int _totalCount = 0;

  @override
  void initState() {
    super.initState();
    _loadTemplates();
  }

  Future<void> _loadTemplates() async {
    setState(() => _isLoading = true);

    // 加载总数
    _totalCount = await TemplateLibrary.getTemplateCount();

    // 加载当前类别
    final templates = await TemplateLibrary.getTemplatesByCategory(
      _selectedCategory,
    );

    setState(() {
      _templates = templates;
      _isLoading = false;
    });
  }

  List<CopywritingTemplate> get _filteredTemplates {
    if (_searchQuery.isEmpty) return _templates;

    return _templates.where((t) {
      final query = _searchQuery.toLowerCase();
      return t.title.toLowerCase().contains(query) ||
          t.description.toLowerCase().contains(query) ||
          t.tags.any((tag) => tag.toLowerCase().contains(query));
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('文案模板库'),
        backgroundColor: BusinessColors.surface,
        elevation: 0,
        actions: [
          // 质量说明按钮
          IconButton(
            icon: const Icon(
              Icons.info_outline_rounded,
              color: BusinessColors.primary,
            ),
            onPressed: _showQualityInfo,
            tooltip: '质量说明',
          ),
        ],
      ),
      backgroundColor: BusinessColors.background,
      body: Column(
        children: [
          // 质量标签
          _buildQualityBadge(),
          // 搜索框
          _buildSearchBar(),
          // 分类选择
          _buildCategorySelector(),
          // 模板列表
          Expanded(child: _buildTemplateList()),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          TextField(
            onChanged: (value) => setState(() => _searchQuery = value),
            decoration: InputDecoration(
              hintText: '搜索模板...',
              prefixIcon: const Icon(
                Icons.search_rounded,
                color: BusinessColors.textTertiary,
              ),
              filled: true,
              fillColor: BusinessColors.inputBackground,
              border: OutlineInputBorder(
                borderRadius: QRadii.inputRadius(),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '共 $_totalCount 个模板',
                style: TextStyle(
                  fontSize: 12,
                  color: BusinessColors.textTertiary,
                ),
              ),
              if (_isLoading)
                const Text(
                  '加载中...',
                  style: TextStyle(
                    fontSize: 12,
                    color: BusinessColors.textTertiary,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  /// 质量标签
  Widget _buildQualityBadge() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            BusinessColors.primary.withValues(alpha: 0.15),
            BusinessColors.primary.withValues(alpha: 0.05),
          ],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: BusinessColors.primary.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.workspace_premium_rounded,
            color: BusinessColors.primary,
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: const TextStyle(fontSize: 12, height: 1.4),
                children: [
                  const TextSpan(
                    text: 'AI 精修 · 1000 万+ Token · 1800 个模板 · 重复率<5%\n',
                    style: TextStyle(
                      color: BusinessColors.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  TextSpan(
                    text: '每个场景 20+ 种表达，拒绝套话！',
                    style: TextStyle(
                      color: BusinessColors.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategorySelector() {
    return SizedBox(
      height: 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: TemplateCategory.values.length,
        itemBuilder: (context, index) {
          final category = TemplateCategory.values[index];
          final isSelected = _selectedCategory == category;

          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilterChip(
              label: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    category.icon,
                    size: 16,
                    color: isSelected
                        ? BusinessColors.primary
                        : BusinessColors.textSecondary,
                  ),
                  const SizedBox(width: 6),
                  Text(category.name),
                ],
              ),
              selected: isSelected,
              onSelected: (selected) {
                setState(() => _selectedCategory = category);
                _loadTemplates();
              },
              selectedColor: BusinessColors.primary.withValues(alpha: 0.2),
              checkmarkColor: BusinessColors.primary,
              labelStyle: TextStyle(
                color: isSelected
                    ? BusinessColors.primary
                    : BusinessColors.textSecondary,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(
                  color: isSelected
                      ? BusinessColors.primary
                      : BusinessColors.border,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTemplateList() {
    final templates = _filteredTemplates;

    if (templates.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off_rounded,
              size: 64,
              color: BusinessColors.textTertiary,
            ),
            const SizedBox(height: 16),
            Text(
              '暂无模板',
              style: TextStyle(
                fontSize: 16,
                color: BusinessColors.textSecondary,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: templates.length,
      itemBuilder: (context, index) {
        final template = templates[index];
        return _buildTemplateCard(template);
      },
    );
  }

  Widget _buildTemplateCard(CopywritingTemplate template) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: BusinessColors.surface,
        borderRadius: QRadii.cardRadius(),
        border: Border.all(color: BusinessColors.border, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 卡片头部
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            template.title,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: BusinessColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        template.description,
                        style: TextStyle(
                          fontSize: 13,
                          color: BusinessColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                ElevatedButton(
                  onPressed: () => _showTemplateDetail(template),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: BusinessColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: QRadii.buttonRadius(),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                  child: const Text('使用'),
                ),
              ],
            ),
          ),
          // 标签
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: template.tags.map((tag) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: BusinessColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '#$tag',
                    style: const TextStyle(
                      fontSize: 12,
                      color: BusinessColors.primary,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  /// 显示质量说明弹窗
  void _showQualityInfo() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: BoxDecoration(
          color: BusinessColors.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            // 顶部拖动手柄
            Container(
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: BusinessColors.textTertiary,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            // 标题
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  const Icon(
                    Icons.workspace_premium_rounded,
                    color: BusinessColors.primary,
                    size: 28,
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    '模板质量说明',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: BusinessColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            // 内容区
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 核心卖点 - 醒目
                    _buildHighlightCard(),
                    const SizedBox(height: 20),
                    // 分类统计
                    _buildStatsCard(),
                    const SizedBox(height: 20),
                    // 质量保证
                    _buildQualityCard(),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
            // 底部按钮
            Padding(
              padding: const EdgeInsets.all(20),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: BusinessColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: QRadii.buttonRadius(),
                    ),
                  ),
                  child: const Text('知道了', style: TextStyle(fontSize: 16)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 高亮卡片 - 核心卖点
  Widget _buildHighlightCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            BusinessColors.primary.withValues(alpha: 0.2),
            BusinessColors.primary.withValues(alpha: 0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: QRadii.cardRadius(),
        border: Border.all(
          color: BusinessColors.primary.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.flash_on_rounded,
                color: BusinessColors.primary,
                size: 20,
              ),
              SizedBox(width: 8),
              Text(
                'AI 精修品质',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: BusinessColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildStatRow('消耗 Token', '1000 万+'),
          const SizedBox(height: 8),
          _buildStatRow('模板总数', '1800 个'),
          const SizedBox(height: 8),
          _buildStatRow('重复率', '< 5%'),
          const SizedBox(height: 8),
          _buildStatRow('场景表达', '20+ 种/场景'),
        ],
      ),
    );
  }

  /// 统计卡片
  Widget _buildStatsCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: BusinessColors.inputBackground,
        borderRadius: QRadii.cardRadius(),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '模板分类统计',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: BusinessColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildChip(Icons.camera_alt_rounded, '朋友圈', '200'),
              _buildChip(Icons.book_rounded, '小红书', '300'),
              _buildChip(Icons.music_note_rounded, '抖音', '300'),
              _buildChip(Icons.favorite_rounded, '情感', '150'),
              _buildChip(Icons.sentiment_very_satisfied_rounded, '搞笑', '200'),
              _buildChip(Icons.work_rounded, '职场', '150'),
              _buildChip(Icons.celebration_rounded, '祝福', '150'),
              _buildChip(Icons.shopping_cart_rounded, '电商', '200'),
              _buildChip(Icons.campaign_rounded, '营销', '150'),
            ],
          ),
        ],
      ),
    );
  }

  /// 质量保证卡片
  Widget _buildQualityCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: BusinessColors.success.withValues(alpha: 0.05),
        borderRadius: QRadii.cardRadius(),
        border: Border.all(
          color: BusinessColors.success.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.check_circle_rounded,
                color: BusinessColors.success,
                size: 20,
              ),
              SizedBox(width: 8),
              Text(
                '质量保证',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: BusinessColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildQualityItem('无大量重复 - 重复率 < 5%'),
          const SizedBox(height: 6),
          _buildQualityItem('场景化定制 - 不再混用'),
          const SizedBox(height: 6),
          _buildQualityItem('套话过滤 - 拒绝网络烂梗'),
          const SizedBox(height: 6),
          _buildQualityItem('风格多样 - 每场景 20+ 表达'),
        ],
      ),
    );
  }

  Widget _buildStatRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(color: BusinessColors.textSecondary, fontSize: 14),
        ),
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
            color: BusinessColors.primary,
          ),
        ),
      ],
    );
  }

  Widget _buildChip(IconData icon, String label, String count) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: BusinessColors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: BusinessColors.primary.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: BusinessColors.primary),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(fontSize: 13)),
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: BusinessColors.primary,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              count,
              style: const TextStyle(fontSize: 12, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQualityItem(String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          Icons.check_circle_rounded,
          size: 16,
          color: BusinessColors.success,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 13,
              color: BusinessColors.textSecondary,
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }

  void _showTemplateDetail(CopywritingTemplate template) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.85,
        decoration: BoxDecoration(
          color: BusinessColors.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            // 顶部拖动手柄
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: BusinessColors.textTertiary,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            // 内容区
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 标题
                    Text(
                      template.title,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: BusinessColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      template.description,
                      style: TextStyle(
                        fontSize: 14,
                        color: BusinessColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 24),
                    // 示例输出
                    const Text(
                      '示例输出',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: BusinessColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: BusinessColors.inputBackground,
                        borderRadius: QRadii.cardRadius(),
                      ),
                      child: Text(
                        template.example,
                        style: const TextStyle(
                          fontSize: 15,
                          height: 1.8,
                          color: BusinessColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    // 提示词预览
                    const Text(
                      'AI 提示词预览',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: BusinessColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: BusinessColors.primary.withValues(alpha: 0.05),
                        borderRadius: QRadii.cardRadius(),
                        border: Border.all(
                          color: BusinessColors.primary.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Text(
                        template.prompt,
                        style: TextStyle(
                          fontSize: 14,
                          height: 1.8,
                          color: BusinessColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // 底部按钮
            Padding(
              padding: const EdgeInsets.all(20),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton.icon(
                  onPressed: () {
                    if (widget.onTemplateSelected != null) {
                      widget.onTemplateSelected!(template);
                      Navigator.pop(context);
                    }
                  },
                  icon: const Icon(Icons.check_circle_outline_rounded),
                  label: const Text(
                    '使用此模板',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: BusinessColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: QRadii.buttonRadius(),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
