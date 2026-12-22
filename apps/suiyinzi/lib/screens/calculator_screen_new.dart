import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:design/design.dart';
import '../calculators/value_comparison_calculator.dart';
import '../calculators/discount_trap_calculator.dart';
import '../calculators/buy_gift_calculator.dart';
import '../calculators/stacked_discount_calculator.dart';
import '../calculators/vat_calculator.dart';
import '../calculators/income_tax_calculator.dart';
import '../calculators/mortgage_calculator.dart';
import '../calculators/currency_converter.dart';
import '../calculators/investment_calculator.dart';
import '../calculators/unit_price_converter.dart';
import '../calculators/date_calculator.dart';
import '../calculators/bmi_calculator.dart';
import '../calculators/time_cost_calculator.dart';

/// 精美的计算器主页面 - Material Design风格（使用Flutter标准组件）
///
/// 设计特点:
/// 1. 居中对齐 - 所有内容居中显示
/// 2. 精美图标 - 使用高质量图标(Icons.book_rounded, Icons.calculate_rounded等)
/// 3. Flutter标准Material组件 - 所有卡片、按钮都有水波纹、阴影变化
/// 4. 渐变背景 - 使用主题渐变色
/// 5. 流畅动画 - PageView切换动画
class CalculatorScreenNew extends StatefulWidget {
  const CalculatorScreenNew({super.key});

  @override
  State<CalculatorScreenNew> createState() => _CalculatorScreenNewState();
}

class _CalculatorScreenNewState extends State<CalculatorScreenNew>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late PageController _pageController;

  // 计算器分类 - 精美图标和描述
  final List<CalculatorCategory> _categories = [
    CalculatorCategory(
      name: '购物决策',
      icon: Icons.shopping_bag_rounded,
      description: '看穿商家套路,精明购物',
      color: const Color(0xFFFF6B6B),
      calculators: [
        CalculatorItem(
          name: '性价比对比',
          icon: Icons.compare_arrows_rounded,
          subtitle: '批量对比商品性价比',
          description: '支持2-10个商品对比,12种单位换算',
          builder: (context) => const ValueComparisonCalculator(),
        ),
        CalculatorItem(
          name: '满减陷阱',
          icon: Icons.psychology_rounded,
          subtitle: '看穿满减套路',
          description: '真实折扣率计算,智能凑单建议',
          builder: (context) => const DiscountTrapCalculator(),
        ),
        CalculatorItem(
          name: '买赠优惠',
          icon: Icons.card_giftcard_rounded,
          subtitle: '解析买赠活动',
          description: '7种买赠类型,实际单价计算',
          builder: (context) => const BuyGiftCalculator(),
        ),
        CalculatorItem(
          name: '折上折',
          icon: Icons.layers_rounded,
          subtitle: '多重折扣叠加',
          description: '2-5重折扣叠加,过程可视化',
          builder: (context) => const StackedDiscountCalculator(),
        ),
      ],
    ),
    CalculatorCategory(
      name: '税费计算',
      icon: Icons.receipt_long_rounded,
      description: '精确税费计算,避免多缴',
      color: const Color(0xFF4ECDC4),
      calculators: [
        CalculatorItem(
          name: '增值税',
          icon: Icons.account_balance_rounded,
          subtitle: '含税价/不含税价',
          description: '13%/9%/6%/3%税率,双向换算',
          builder: (context) => const VatCalculator(),
        ),
        CalculatorItem(
          name: '个税计算',
          icon: Icons.person_rounded,
          subtitle: '工资+年终奖',
          description: '最新个税政策,五险一金计算',
          builder: (context) => const IncomeTaxCalculator(),
        ),
      ],
    ),
    CalculatorCategory(
      name: '金融计算',
      icon: Icons.monetization_on_rounded,
      description: '理财投资分析,财富增值',
      color: const Color(0xFFFFE66D),
      calculators: [
        CalculatorItem(
          name: '房贷计算',
          icon: Icons.home_rounded,
          subtitle: '月供+提前还款',
          description: '商贷/公积金/组合贷,对比分析',
          builder: (context) => const MortgageCalculator(),
        ),
        CalculatorItem(
          name: '汇率换算',
          icon: Icons.public_rounded,
          subtitle: '20+主流货币',
          description: '实时汇率换算,多货币对比',
          builder: (context) => const CurrencyConverter(),
        ),
        CalculatorItem(
          name: '投资收益',
          icon: Icons.trending_up_rounded,
          subtitle: '复利+定投',
          description: '复利计算,定投收益预测',
          builder: (context) => const InvestmentCalculator(),
        ),
      ],
    ),
    CalculatorCategory(
      name: '生活工具',
      icon: Icons.calculate_rounded,
      description: '日常生活助手,健康理财',
      color: const Color(0xFF95E1D3),
      calculators: [
        CalculatorItem(
          name: '单价换算',
          icon: Icons.scale_rounded,
          subtitle: '多单位换算',
          description: '多种单位换算,批量对比',
          builder: (context) => const UnitPriceConverter(),
        ),
        CalculatorItem(
          name: '日期计算',
          icon: Icons.calendar_today_rounded,
          subtitle: '间隔+工作日',
          description: '日期间隔计算,工作日统计',
          builder: (context) => const DateCalculator(),
        ),
        CalculatorItem(
          name: 'BMI健康',
          icon: Icons.favorite_rounded,
          subtitle: 'BMI+建议',
          description: 'BMI精确计算,健康建议',
          builder: (context) => const BmiCalculator(),
        ),
        CalculatorItem(
          name: '时间成本',
          icon: Icons.schedule_rounded,
          subtitle: '时间换金钱',
          description: '购物时间成本,理性决策',
          builder: (context) => const TimeCostCalculator(),
        ),
      ],
    ),
  ];

  int _selectedCategoryIndex = 0;
  int _selectedCalculatorIndex = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _categories.length, vsync: this);
    _tabController.addListener(_onTabChanged);
    _pageController = PageController();
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _onTabChanged() {
    if (_tabController.indexIsChanging) {
      HapticFeedback.selectionClick();
      setState(() {
        _selectedCategoryIndex = _tabController.index;
        _selectedCalculatorIndex = 0;
      });
      _pageController.jumpToPage(0);
    }
  }

  void _onCalculatorSelected(int index) {
    HapticFeedback.lightImpact();
    setState(() => _selectedCalculatorIndex = index);
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final category = _categories[_selectedCategoryIndex];

    return Scaffold(
      appBar: QAppBar(
        title: '精明计算器',
        showBack: false,
        actions: [
          MaterialIconButton(
            icon: Icons.info_outline_rounded,
            onPressed: () => _showAppInfo(context),
            size: 40,
            iconSize: 24,
          ),
        ],
      ),
      body: Column(
        children: [
          // 分类Tab导航 - 精美居中设计
          _buildCategoryTabs(theme),

          // 当前分类下的计算器列表 - 居中横向滚动
          _buildCalculatorList(theme, category),

          // 计算器内容 - PageView居中显示
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              onPageChanged: (index) {
                setState(() => _selectedCalculatorIndex = index);
              },
              itemCount: category.calculators.length,
              itemBuilder: (context, index) {
                return Center(
                  child: category.calculators[index].builder(context),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  /// 分类Tab导航 - 精美居中设计（Flutter标准Material组件）
  Widget _buildCategoryTabs(QThemeData theme) {
    return Container(
      height: 64,
      decoration: BoxDecoration(
        gradient: theme.gradient,
        boxShadow: [
          BoxShadow(
            color: theme.primaryColor.withOpacity(0.3),
            offset: const Offset(0, 4),
            blurRadius: 12,
          ),
        ],
      ),
      child: TabBar(
        controller: _tabController,
        indicatorColor: QColors.pureWhite,
        indicatorWeight: 3,
        indicatorSize: TabBarIndicatorSize.label,
        labelColor: QColors.pureWhite,
        unselectedLabelColor: QColors.pureWhite.withOpacity(0.7),
        labelStyle: QTextStyles.labelLarge.copyWith(
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelStyle: QTextStyles.labelLarge.copyWith(
          fontWeight: FontWeight.w500,
        ),
        tabs: _categories.map((cat) {
          return Tab(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(cat.icon, size: 20),
                const SizedBox(width: 8),
                Text(cat.name),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  /// 当前分类下的计算器列表 - 居中横向滚动精美卡片（Flutter标准Material组件）
  Widget _buildCalculatorList(QThemeData theme, CalculatorCategory category) {
    return Container(
      height: 100,
      padding: const EdgeInsets.symmetric(vertical: QSpacing.md),
      decoration: BoxDecoration(
        color: theme.backgroundColor,
        border: Border(
          bottom: BorderSide(color: theme.textHint.withOpacity(0.1), width: 1),
        ),
      ),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: QSpacing.lg),
        itemCount: category.calculators.length,
        itemBuilder: (context, index) {
          final calc = category.calculators[index];
          final isSelected = index == _selectedCalculatorIndex;

          return Padding(
            padding: const EdgeInsets.only(right: QSpacing.md),
            child: Material(
              elevation: isSelected ? 8.0 : 4.0,
              borderRadius: BorderRadius.circular(20),
              color: isSelected
                  ? theme.primaryColor.withOpacity(0.15)
                  : theme.cardColor,
              child: InkWell(
                splashColor: theme.primaryColor.withOpacity(0.3),
                borderRadius: BorderRadius.circular(20),
                onTap: () => _onCalculatorSelected(index),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 16,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          gradient: isSelected ? theme.gradient : null,
                          color: isSelected
                              ? null
                              : category.color.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          calc.icon,
                          size: 24,
                          color: isSelected
                              ? QColors.pureWhite
                              : category.color,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        calc.name,
                        style: QTextStyles.titleSmall.copyWith(
                          color: isSelected
                              ? theme.primaryColor
                              : theme.textPrimary,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _showAppInfo(BuildContext context) {
    final theme = QThemeProvider.of(context);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(QSpacing.lg),
          decoration: BoxDecoration(
            gradient: theme.gradient,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 标题
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.calculate_rounded,
                    color: QColors.pureWhite,
                    size: 32,
                  ),
                  const SizedBox(width: QSpacing.sm),
                  Text(
                    '精明计算器',
                    style: QTextStyles.titleLarge.copyWith(
                      color: QColors.pureWhite,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: QSpacing.md),

              // 描述
              Text(
                '13个精细化计算器,帮你看穿商家套路,精明购物理财',
                style: QTextStyles.bodyMedium.copyWith(
                  color: QColors.pureWhite.withOpacity(0.9),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: QSpacing.lg),

              // 功能列表
              ...(_categories.map(
                (cat) => Padding(
                  padding: const EdgeInsets.only(bottom: QSpacing.sm),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.check_circle_rounded,
                        color: QColors.pureWhite,
                        size: 20,
                      ),
                      const SizedBox(width: QSpacing.sm),
                      Text(
                        '${cat.name} (${cat.calculators.length}个)',
                        style: QTextStyles.bodyMedium.copyWith(
                          color: QColors.pureWhite,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              )),

              const SizedBox(height: QSpacing.lg),

              // Material Design标记
              Material(
                elevation: 4.0,
                borderRadius: BorderRadius.circular(12),
                color: QColors.pureWhite.withOpacity(0.2),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.design_services_rounded,
                        color: QColors.pureWhite,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Material Design 3.0',
                        style: QTextStyles.labelMedium.copyWith(
                          color: QColors.pureWhite,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// 计算器分类
class CalculatorCategory {
  final String name;
  final IconData icon;
  final String description;
  final Color color;
  final List<CalculatorItem> calculators;

  const CalculatorCategory({
    required this.name,
    required this.icon,
    required this.description,
    required this.color,
    required this.calculators,
  });
}

/// 计算器项
class CalculatorItem {
  final String name;
  final IconData icon;
  final String subtitle;
  final String description;
  final WidgetBuilder builder;

  const CalculatorItem({
    required this.name,
    required this.icon,
    required this.subtitle,
    required this.description,
    required this.builder,
  });
}
