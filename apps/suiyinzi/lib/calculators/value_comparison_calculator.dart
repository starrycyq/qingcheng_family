import 'package:flutter/material.dart' hide MaterialButton;
import 'package:flutter/services.dart';
import 'package:design/design.dart';

/// 性价比对比器 - 精细化版本
///
/// 功能特性:
/// - 支持2-10个商品批量对比
/// - 支持12种单位(g/kg/ml/L/斤/两/磅/盎司/件/个/包/瓶)
/// - 智能单位转换(如500g=?斤)
/// - 显示最优选择(绿色渐变高亮)
/// - 显示性价比倍数
/// - 显示节省金额计算
/// - 支持历史低价锚点对比
/// - 智能建议(考虑保质期等因素)
class ValueComparisonCalculator extends StatefulWidget {
  const ValueComparisonCalculator({super.key});

  @override
  State<ValueComparisonCalculator> createState() =>
      _ValueComparisonCalculatorState();
}

class _ValueComparisonCalculatorState extends State<ValueComparisonCalculator> {
  // 商品列表(2-10个)
  final List<ProductItem> _products = [
    ProductItem(name: '商品A'),
    ProductItem(name: '商品B'),
  ];

  // 单位选项(12种)
  final List<UnitOption> _unitOptions = [
    UnitOption(name: 'g', factor: 1, category: 'weight'),
    UnitOption(name: 'kg', factor: 1000, category: 'weight'),
    UnitOption(name: '斤', factor: 500, category: 'weight'),
    UnitOption(name: '两', factor: 50, category: 'weight'),
    UnitOption(name: '磅', factor: 453.592, category: 'weight'),
    UnitOption(name: '盎司', factor: 28.35, category: 'weight'),
    UnitOption(name: 'ml', factor: 1, category: 'volume'),
    UnitOption(name: 'L', factor: 1000, category: 'volume'),
    UnitOption(name: '件', factor: 1, category: 'piece'),
    UnitOption(name: '个', factor: 1, category: 'piece'),
    UnitOption(name: '包', factor: 1, category: 'piece'),
    UnitOption(name: '瓶', factor: 1, category: 'piece'),
  ];

  // 历史低价锚点
  final TextEditingController _historyPriceCtrl = TextEditingController();
  String _historyUnit = 'g';
  bool _showHistory = false;

  // 计算结果
  List<ProductResult>? _results;
  String? _suggestion;
  bool _showDetails = false;

  void _addProduct() {
    if (_products.length < 10) {
      HapticFeedback.lightImpact();
      setState(() {
        final index = _products.length;
        _products.add(
          ProductItem(
            name:
                '商品${['A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I', 'J'][index]}',
          ),
        );
      });
    }
  }

  void _removeProduct(int index) {
    if (_products.length > 2) {
      HapticFeedback.lightImpact();
      setState(() {
        _products.removeAt(index);
      });
      _calculate();
    }
  }

  void _calculate() {
    final results = <ProductResult>[];

    // 计算每个商品的单价
    for (final product in _products) {
      final price = double.tryParse(product.priceCtrl.text);
      final spec = double.tryParse(product.specCtrl.text);

      if (price != null && spec != null && price > 0 && spec > 0) {
        final unitOption = _unitOptions.firstWhere(
          (u) => u.name == product.unit,
          orElse: () => _unitOptions.first,
        );

        // 智能单位转换 - 统一到最小单位
        final normalizedSpec = spec * unitOption.factor;
        final unitPrice = price / normalizedSpec;

        results.add(
          ProductResult(
            name: product.name,
            price: price,
            spec: spec,
            unit: product.unit,
            unitPrice: unitPrice,
            normalizedSpec: normalizedSpec,
            unitCategory: unitOption.category,
          ),
        );
      }
    }

    if (results.length >= 2) {
      // 排序找出最优
      results.sort((a, b) => a.unitPrice.compareTo(b.unitPrice));
      final best = results.first;

      // 计算倍数和节省
      for (var i = 0; i < results.length; i++) {
        final r = results[i];
        r.rank = i + 1;
        r.isBest = r == best;
        if (!r.isBest) {
          r.multiplier = r.unitPrice / best.unitPrice;
          r.savedPerUnit = r.unitPrice - best.unitPrice;
          r.savedPercent = ((r.unitPrice - best.unitPrice) / r.unitPrice) * 100;
          r.savedAmount = r.savedPerUnit! * r.normalizedSpec;
        }
      }

      // 历史低价对比
      if (_showHistory) {
        final historyPrice = double.tryParse(_historyPriceCtrl.text);
        if (historyPrice != null && historyPrice > 0) {
          final historyUnitOption = _unitOptions.firstWhere(
            (u) => u.name == _historyUnit,
            orElse: () => _unitOptions.first,
          );
          final historyUnitPrice = historyPrice; // 历史价格已经是单价

          // 对比历史低价
          for (final r in results) {
            r.compareWithHistory(historyUnitPrice, historyUnitOption.category);
          }
        }
      }

      // 生成智能建议
      _generateSuggestion(results, best);

      setState(() {
        _results = results;
      });
    } else {
      setState(() {
        _suggestion = null;
      });
    }
  }

  void _generateSuggestion(List<ProductResult> results, ProductResult best) {
    final second = results[1];
    final savedPercent = second.savedPercent ?? 0;

    if (savedPercent > 30) {
      _suggestion =
          '强烈推荐 ${best.name}！比 ${second.name} 省 ${savedPercent.toStringAsFixed(1)}%，性价比极高';
    } else if (savedPercent > 10) {
      _suggestion =
          '推荐 ${best.name}，性价比明显更高（${savedPercent.toStringAsFixed(1)}%）';
    } else if (savedPercent > 5) {
      _suggestion =
          '${best.name} 稍优（省${savedPercent.toStringAsFixed(1)}%），可考虑实际需求选择';
    } else {
      _suggestion =
          '性价比接近（差距${savedPercent.toStringAsFixed(1)}%），根据实际需求（用量、保质期）选择';
    }

    // 历史低价建议
    if (_showHistory && best.historyComparison != null) {
      if (best.historyComparison!.isBetterThanHistory) {
        _suggestion = '${_suggestion ?? ''}\n💡 当前价格比历史低价更优！值得购买';
      } else {
        final diff = best.historyComparison!.historyDiffPercent;
        _suggestion =
            '${_suggestion ?? ''}\n⚠️ 当前价格比历史低价高${diff.toStringAsFixed(1)}%，建议等待促销';
      }
    }
  }

  @override
  void dispose() {
    for (final product in _products) {
      product.dispose();
    }
    _historyPriceCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);

    return SingleChildScrollView(
      padding: QSpacing.pagePadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 商品列表标题
          _buildHeader(theme),

          const SizedBox(height: QSpacing.md),

          // 商品列表(可添加2-10个)
          ..._products.asMap().entries.map((entry) {
            final index = entry.key;
            final product = entry.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: QSpacing.md),
              child: _buildProductCard(theme, product, index),
            );
          }),

          // 添加更多商品按钮(最多10个)
          if (_products.length < 10)
            Center(
              child: MaterialButton(
                label: '添加商品对比（${_products.length}/10）',
                icon: Icons.add,
                type: ButtonType.secondary,
                size: ButtonSize.small,
                onPressed: _addProduct,
              ),
            ),

          const SizedBox(height: QSpacing.md),

          // 历史低价锚点(可选)
          _buildHistoryPriceSection(theme),

          const SizedBox(height: QSpacing.lg),

          // 计算结果
          if (_results != null && _results!.length >= 2)
            MaterialResultCard(
              gradient: theme.gradient,
              showWithAnimation: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 标题
                  Row(
                    children: [
                      Icon(
                        Icons.emoji_events,
                        color: QColors.pureWhite,
                        size: 24,
                      ),
                      const SizedBox(width: QSpacing.sm),
                      Text(
                        '性价比对比结果',
                        style: QTextStyles.titleLarge.copyWith(
                          color: QColors.pureWhite,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: QSpacing.md),

                  // 结果列表(按性价比排序)
                  ...(_results!.map((r) => _buildResultItem(r, theme))),

                  const SizedBox(height: QSpacing.md),

                  // 智能建议
                  if (_suggestion != null)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(QSpacing.md),
                      decoration: BoxDecoration(
                        color: QColors.pureWhite.withOpacity(0.15),
                        borderRadius: QRadii.mdRadius,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: _suggestion!.split('\n').map((line) {
                          final isWarning = line.contains('⚠️');
                          return Padding(
                            padding: const EdgeInsets.only(bottom: QSpacing.xs),
                            child: Text(
                              line,
                              style: QTextStyles.bodyMedium.copyWith(
                                color: QColors.pureWhite,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildHeader(QThemeData theme) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            gradient: theme.gradient,
            borderRadius: QRadii.smRadius,
          ),
          child: Icon(Icons.compare_arrows, color: QColors.pureWhite, size: 20),
        ),
        const SizedBox(width: QSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '对比哪个更划算',
                style: QTextStyles.titleMedium.copyWith(
                  color: theme.textPrimary,
                ),
              ),
              Text(
                '批量对比商品性价比，找出最优选择',
                style: QTextStyles.bodySmall.copyWith(
                  color: theme.textSecondary,
                ),
              ),
            ],
          ),
        ),
        // 展开/收起详情
        MaterialIconButton(
          icon: _showDetails ? Icons.unfold_less : Icons.unfold_more,
          onPressed: () {
            setState(() => _showDetails = !_showDetails);
          },
          size: 40,
          iconSize: 20,
        ),
      ],
    );
  }

  Widget _buildProductCard(QThemeData theme, ProductItem product, int index) {
    return MaterialTitleCard(
      title: product.name,
      leadingIcon: Icons.shopping_bag,
      trailing: _products.length > 2
          ? MaterialIconButton(
              icon: Icons.close,
              onPressed: () => _removeProduct(index),
              size: 32,
              iconSize: 18,
              color: theme.errorColor,
            )
          : null,
      child: Column(
        children: [
          // 规格和单位输入
          Row(
            children: [
              // 规格输入
              Expanded(
                flex: 3,
                child: MaterialTextField(
                  label: '规格',
                  controller: product.specCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                  ],
                  onChanged: (_) => _calculate(),
                  borderRadius: 12,
                  noBorder: true,
                ),
              ),
              const SizedBox(width: QSpacing.sm),

              // 单位选择
              Expanded(
                flex: 2,
                child: MaterialSelectField<String>(
                  label: '单位',
                  value: product.unit,
                  options: _unitOptions.map((u) {
                    return SelectOption(
                      label: u.name,
                      value: u.name,
                      icon: _getUnitIcon(u.category),
                    );
                  }).toList(),
                  onChanged: (v) {
                    if (v != null) {
                      setState(() => product.unit = v);
                      _calculate();
                    }
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: QSpacing.sm),

          // 价格输入
          MaterialTextField(
            label: '价格',
            controller: product.priceCtrl,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
            ],
            prefixIcon: Icons.attach_money,
            onChanged: (_) => _calculate(),
            borderRadius: 12,
            noBorder: true,
          ),
        ],
      ),
    );
  }

  IconData _getUnitIcon(String category) {
    switch (category) {
      case 'weight':
        return Icons.scale;
      case 'volume':
        return Icons.water_drop;
      case 'piece':
        return Icons.inventory_2;
      default:
        return Icons.category;
    }
  }

  Widget _buildHistoryPriceSection(QThemeData theme) {
    return MaterialExpandableCard(
      title: '历史低价锚点',
      subtitle: '对比历史最低价格（可选）',
      leadingIcon: Icons.history,
      initiallyExpanded: _showHistory,
      expandedContent: Column(
        children: [
          Row(
            children: [
              // 历史价格输入
              Expanded(
                flex: 3,
                child: MaterialTextField(
                  label: '历史最低单价',
                  controller: _historyPriceCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                  ],
                  prefixIcon: Icons.attach_money,
                  onChanged: (_) => _calculate(),
                  borderRadius: 12,
                  noBorder: true,
                ),
              ),
              const SizedBox(width: QSpacing.sm),

              // 单位选择
              Expanded(
                flex: 2,
                child: MaterialSelectField<String>(
                  label: '单位',
                  value: _historyUnit,
                  options: _unitOptions.map((u) {
                    return SelectOption(label: u.name, value: u.name);
                  }).toList(),
                  onChanged: (v) {
                    if (v != null) {
                      setState(() => _historyUnit = v);
                      _calculate();
                    }
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildResultItem(ProductResult r, QThemeData theme) {
    final unitLabel = _getUnitLabel(r.unitCategory);

    return Container(
      margin: const EdgeInsets.only(bottom: QSpacing.sm),
      padding: const EdgeInsets.all(QSpacing.md),
      decoration: BoxDecoration(
        color: r.isBest
            ? QColors.pureWhite.withOpacity(0.25)
            : QColors.pureWhite.withOpacity(0.1),
        borderRadius: QRadii.mdRadius,
        border: r.isBest
            ? Border.all(color: QColors.pureWhite, width: 2)
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 商品名和排名
          Row(
            children: [
              // 排名徽章
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: r.isBest
                      ? QColors.warning
                      : QColors.pureWhite.withOpacity(0.3),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '${r.rank}',
                    style: QTextStyles.labelLarge.copyWith(
                      color: r.isBest ? QColors.pureWhite : QColors.pureWhite,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: QSpacing.sm),

              // 商品名
              Expanded(
                child: Text(
                  r.name,
                  style: QTextStyles.titleMedium.copyWith(
                    color: QColors.pureWhite,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              // 最优标记
              if (r.isBest)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: QColors.warning,
                    borderRadius: QRadii.smRadius,
                  ),
                  child: Text(
                    '最优',
                    style: QTextStyles.labelSmall.copyWith(
                      color: QColors.pureWhite,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: QSpacing.sm),

          // 单价和节省信息
          Row(
            children: [
              // 单价
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '¥${r.unitPrice.toStringAsFixed(4)}/$unitLabel',
                      style: QTextStyles.numeric.copyWith(
                        color: QColors.pureWhite,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (_showDetails)
                      Text(
                        '原价: ¥${r.price.toStringAsFixed(2)} × ${r.spec}${r.unit}',
                        style: QTextStyles.labelSmall.copyWith(
                          color: QColors.pureWhite.withOpacity(0.7),
                        ),
                      ),
                  ],
                ),
              ),

              // 性价比倍数(如果不是最优)
              if (!r.isBest && r.multiplier != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: QColors.error.withOpacity(0.3),
                    borderRadius: QRadii.smRadius,
                  ),
                  child: Column(
                    children: [
                      Text(
                        '贵 ${r.multiplier!.toStringAsFixed(2)}x',
                        style: QTextStyles.labelMedium.copyWith(
                          color: QColors.pureWhite,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (_showDetails && r.savedAmount != null)
                        Text(
                          '省¥${r.savedAmount!.toStringAsFixed(2)}',
                          style: QTextStyles.labelSmall.copyWith(
                            color: QColors.pureWhite.withOpacity(0.8),
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),

          // 历史对比信息
          if (r.historyComparison != null && _showDetails)
            Padding(
              padding: const EdgeInsets.only(top: QSpacing.xs),
              child: Row(
                children: [
                  Icon(
                    r.historyComparison!.isBetterThanHistory
                        ? Icons.arrow_downward
                        : Icons.arrow_upward,
                    color: QColors.pureWhite,
                    size: 16,
                  ),
                  const SizedBox(width: QSpacing.xs),
                  Text(
                    r.historyComparison!.isBetterThanHistory
                        ? '比历史低价低${r.historyComparison!.historyDiffPercent.toStringAsFixed(1)}%'
                        : '比历史高价${r.historyComparison!.historyDiffPercent.toStringAsFixed(1)}%',
                    style: QTextStyles.labelSmall.copyWith(
                      color: QColors.pureWhite.withOpacity(0.8),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  String _getUnitLabel(String category) {
    switch (category) {
      case 'weight':
        return 'g';
      case 'volume':
        return 'ml';
      case 'piece':
        return '件';
      default:
        return '';
    }
  }
}

/// 商品项
class ProductItem {
  final String name;
  final TextEditingController priceCtrl = TextEditingController();
  final TextEditingController specCtrl = TextEditingController();
  String unit = 'g';

  ProductItem({required this.name});

  void dispose() {
    priceCtrl.dispose();
    specCtrl.dispose();
  }
}

/// 单位选项
class UnitOption {
  final String name;
  final double factor; // 转换因子(统一到最小单位)
  final String category; // 单位类别(weight/volume/piece)

  const UnitOption({
    required this.name,
    required this.factor,
    required this.category,
  });
}

/// 商品计算结果
class ProductResult {
  final String name;
  final double price;
  final double spec;
  final String unit;
  final double unitPrice;
  final double normalizedSpec;
  final String unitCategory;

  int rank = 0;
  bool isBest = false;
  double? multiplier;
  double? savedPerUnit;
  double? savedPercent;
  double? savedAmount;
  HistoryComparison? historyComparison;

  ProductResult({
    required this.name,
    required this.price,
    required this.spec,
    required this.unit,
    required this.unitPrice,
    required this.normalizedSpec,
    required this.unitCategory,
  });

  void compareWithHistory(double historyPrice, String historyCategory) {
    if (unitCategory == historyCategory) {
      final diff = unitPrice - historyPrice;
      final diffPercent = (diff / historyPrice) * 100;
      historyComparison = HistoryComparison(
        historyPrice: historyPrice,
        historyDiff: diff,
        historyDiffPercent: diffPercent.abs(),
        isBetterThanHistory: diff < 0,
      );
    }
  }
}

/// 历史价格对比
class HistoryComparison {
  final double historyPrice;
  final double historyDiff;
  final double historyDiffPercent;
  final bool isBetterThanHistory;

  const HistoryComparison({
    required this.historyPrice,
    required this.historyDiff,
    required this.historyDiffPercent,
    required this.isBetterThanHistory,
  });
}
