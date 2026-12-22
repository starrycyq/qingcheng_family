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
import '../calculators/investment_calculator.dart';
import '../calculators/unit_price_converter.dart';
import '../calculators/currency_converter.dart';

/// 碎银子计算器 - 全新视觉设计
class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String _activeCategory = '购物决策';


  final List<CalculatorCategory> _categories = [
    CalculatorCategory(
      name: '购物决策',
      icon: Icons.shopping_bag_rounded,
      calculators: [
        CalculatorInfo(
          id: 'value_comparison',
          name: '对比划算',
          icon: Icons.compare_arrows_rounded,
          description: '性价比对比',
          color: const Color(0xFF34C759),
          widget: const ValueComparisonCalculator(),
        ),
        CalculatorInfo(
          id: 'discount_trap',
          name: '满减套路',
          icon: Icons.percent_rounded,
          description: '满减陷阱',
          color: const Color(0xFFFF9500),
          widget: const DiscountTrapCalculator(),
        ),
        CalculatorInfo(
          id: 'buy_gift',
          name: '买赠陷阱',
          icon: Icons.card_giftcard_rounded,
          description: '买赠优惠',
          color: const Color(0xFFFF375F),
          widget: const BuyGiftCalculator(),
        ),
        CalculatorInfo(
          id: 'stacked_discount',
          name: '折上折',
          icon: Icons.layers_rounded,
          description: '多重折扣',
          color: const Color(0xFFAF52DE),
          widget: const StackedDiscountCalculator(),
        ),
        CalculatorInfo(
          id: 'unit_price',
          name: '单价换算',
          icon: Icons.balance_rounded,
          description: '单位换算',
          color: const Color(0xFF5AC8FA),
          widget: const UnitPriceConverter(),
        ),
      ],
    ),
    CalculatorCategory(
      name: '税费计算',
      icon: Icons.receipt_long_rounded,
      calculators: [
        CalculatorInfo(
          id: 'vat',
          name: '增值税',
          icon: Icons.description_rounded,
          description: '含税价换算',
          color: const Color(0xFF8E8E93),
          widget: const VatCalculator(),
        ),
        CalculatorInfo(
          id: 'income_tax',
          name: '个税计算',
          icon: Icons.person_rounded,
          description: '税后工资',
          color: const Color(0xFFA2845E),
          widget: const IncomeTaxCalculator(),
        ),
      ],
    ),
    CalculatorCategory(
      name: '金融理财',
      icon: Icons.account_balance_rounded,
      calculators: [
        CalculatorInfo(
          id: 'mortgage',
          name: '房贷计算',
          icon: Icons.house_rounded,
          description: '月供利息',
          color: const Color(0xFF007AFF),
          widget: const MortgageCalculator(),
        ),
        CalculatorInfo(
          id: 'investment',
          name: '投资收益',
          icon: Icons.trending_up_rounded,
          description: '复利定投',
          color: const Color(0xFF34C759),
          widget: const InvestmentCalculator(),
        ),
        CalculatorInfo(
          id: 'currency',
          name: '汇率换算',
          icon: Icons.language_rounded,
          description: '货币转换',
          color: const Color(0xFF5856D6),
          widget: const CurrencyConverter(),
        ),
      ],
    ),
  ];

  CalculatorCategory get _currentCategory =>
      _categories.firstWhere((c) => c.name == _activeCategory);

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final category = _currentCategory;

    return Scaffold(
      backgroundColor: theme.backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // 顶部标题栏
            _buildHeader(theme),
            // 分类标签栏
            _buildCategoryTabs(theme),
            // 计算器网格
            Expanded(child: _buildCalculatorGrid(category, theme)),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(QThemeData theme) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            theme.primaryColor.withValues(alpha: 0.06),
            theme.backgroundColor,
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Row(
        children: [
          // 应用图标
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: theme.gradientColors,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: theme.primaryColor.withValues(alpha: 0.35),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Icon(
              Icons.calculate_rounded,
              color: QColors.pureWhite,
              size: 26,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '碎银子',
                  style: QTextStyles.headlineMedium.copyWith(
                    color: theme.textPrimary,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '10款实用计算工具，让消费更明智',
                  style: QTextStyles.bodySmall.copyWith(
                    color: theme.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryTabs(QThemeData theme) {
    return Container(
      height: 44,
      margin: const EdgeInsets.only(bottom: 4),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final cat = _categories[index];
          final isActive = cat.name == _activeCategory;
          return GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              setState(() => _activeCategory = cat.name);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 240),
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: isActive ? theme.primaryColor : theme.cardColor,
                borderRadius: BorderRadius.circular(22),
                boxShadow: isActive
                    ? [
                        BoxShadow(
                          color: theme.primaryColor.withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : QShadows.sm,
                border: isActive
                    ? null
                    : Border.all(color: theme.textHint.withValues(alpha: 0.12)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    cat.icon,
                    size: 16,
                    color: isActive ? QColors.pureWhite : theme.textSecondary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    cat.name,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isActive ? QColors.pureWhite : theme.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCalculatorGrid(CalculatorCategory category, QThemeData theme) {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 0.92,
      ),
      itemCount: category.calculators.length,
      itemBuilder: (context, index) {
        final calc = category.calculators[index];
        return _buildCalculatorCard(calc, theme);
      },
    );
  }

  Widget _buildCalculatorCard(CalculatorInfo calc, QThemeData theme) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.mediumImpact();
        _openCalculator(calc, theme);
      },
      child: Container(
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: calc.color.withValues(alpha: 0.08),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
          border: Border.all(color: theme.textHint.withValues(alpha: 0.08)),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            onTap: () {
              HapticFeedback.mediumImpact();
              _openCalculator(calc, theme);
            },
            borderRadius: BorderRadius.circular(16),
            splashColor: calc.color.withValues(alpha: 0.1),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // 图标
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          calc.color,
                          calc.color.withValues(alpha: 0.75),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: calc.color.withValues(alpha: 0.25),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Icon(calc.icon, color: QColors.pureWhite, size: 24),
                  ),
                  const SizedBox(height: 10),
                  // 名称
                  Text(
                    calc.name,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: QColors.nearBlack,
                      letterSpacing: -0.3,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  // 描述
                  Text(
                    calc.description,
                    style: TextStyle(
                      fontSize: 11,
                      color: theme.textHint,
                      letterSpacing: -0.2,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _openCalculator(CalculatorInfo calc, QThemeData theme) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: QColors.nearBlack.withValues(alpha: 0.4),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.88,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (ctx, scrollController) {
          return Container(
            decoration: BoxDecoration(
              color: theme.backgroundColor,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(24),
              ),
              boxShadow: [
                BoxShadow(
                  color: QColors.nearBlack.withValues(alpha: 0.15),
                  blurRadius: 20,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: Column(
              children: [
                // 拖拽指示器
                const SizedBox(height: 12),
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: theme.textHint.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                // 标题栏
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              calc.color,
                              calc.color.withValues(alpha: 0.75),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          calc.icon,
                          color: QColors.pureWhite,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              calc.name,
                              style: QTextStyles.titleMedium.copyWith(
                                color: theme.textPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              calc.description,
                              style: QTextStyles.bodySmall.copyWith(
                                color: theme.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      MaterialIconButton(
                        icon: Icons.close_rounded,
                        onPressed: () => Navigator.pop(ctx),
                        size: 36,
                        iconSize: 20,
                        color: theme.textSecondary,
                      ),
                    ],
                  ),
                ),
                Divider(
                  height: 1,
                  color: theme.textHint.withValues(alpha: 0.1),
                ),
                // 计算器内容
                Expanded(
                  child: Theme(
                    data: Theme.of(context).copyWith(
                      primaryColor: calc.color,
                      colorScheme: Theme.of(
                        context,
                      ).colorScheme.copyWith(primary: calc.color),
                    ),
                    child: calc.widget,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class CalculatorCategory {
  final String name;
  final IconData icon;
  final List<CalculatorInfo> calculators;

  const CalculatorCategory({
    required this.name,
    required this.icon,
    required this.calculators,
  });
}

class CalculatorInfo {
  final String id;
  final String name;
  final IconData icon;
  final String description;
  final Color color;
  final Widget widget;

  const CalculatorInfo({
    required this.id,
    required this.name,
    required this.icon,
    required this.description,
    required this.color,
    required this.widget,
  });
}
