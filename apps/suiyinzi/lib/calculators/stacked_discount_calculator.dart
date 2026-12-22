import 'package:flutter/material.dart' hide MaterialButton;
import 'package:flutter/services.dart';
import 'package:design/design.dart';

/// 折上折计算器 - 精细化版本
///
/// 功能特性:
/// - 支持2-5重折扣叠加
/// - 支持折扣+优惠券+满减混合
/// - 计算过程可视化(步骤卡片)
/// - 与单一折扣对比
/// - 显示总折扣率和实付金额
class StackedDiscountCalculator extends StatefulWidget {
  const StackedDiscountCalculator({super.key});

  @override
  State<StackedDiscountCalculator> createState() =>
      _StackedDiscountCalculatorState();
}

class _StackedDiscountCalculatorState extends State<StackedDiscountCalculator> {
  final TextEditingController _originalPriceCtrl = TextEditingController();
  final List<DiscountLayer> _layers = [
    DiscountLayer(
      type: 'discount',
      valueCtrl: TextEditingController(text: '10'),
    ),
  ];

  double? _finalPrice;
  double? _totalDiscountRate;
  double? _savedAmount;
  double? _singleDiscountPrice;
  List<CalculationStep>? _steps;
  String? _explanation;

  void _addLayer() {
    if (_layers.length < 5) {
      setState(() {
        _layers.add(
          DiscountLayer(type: 'discount', valueCtrl: TextEditingController()),
        );
      });
    }
  }

  void _removeLayer(int index) {
    if (_layers.length > 1) {
      setState(() {
        _layers[index].dispose();
        _layers.removeAt(index);
      });
      _calculate();
    }
  }

  void _calculate() {
    final originalPrice = double.tryParse(_originalPriceCtrl.text);

    if (originalPrice == null || originalPrice <= 0) {
      setState(() {
        _finalPrice = null;
        _totalDiscountRate = null;
      });
      return;
    }

    _steps = [];
    double currentPrice = originalPrice;
    double totalDiscountMultiplier = 1;

    // 计算每一重折扣
    for (var i = 0; i < _layers.length; i++) {
      final layer = _layers[i];
      final value = double.tryParse(layer.valueCtrl.text);

      if (value == null || value <= 0) continue;

      double afterDiscount;
      double layerDiscountRate;
      String description;

      switch (layer.type) {
        case 'discount':
          // 折扣(如8折)
          afterDiscount = currentPrice * (value / 10);
          layerDiscountRate = (1 - value / 10) * 100;
          description =
              '${value}折：¥${currentPrice.toStringAsFixed(2)} → ¥${afterDiscount.toStringAsFixed(2)}';
          totalDiscountMultiplier *= (value / 10);
          break;
        case 'coupon':
          // 优惠券(减X元)
          afterDiscount = currentPrice - value;
          if (afterDiscount < 0) afterDiscount = 0;
          layerDiscountRate = (value / currentPrice) * 100;
          description =
              '优惠券¥$value：¥${currentPrice.toStringAsFixed(2)} → ¥${afterDiscount.toStringAsFixed(2)}';
          break;
        case 'reduce':
          // 满减(满X减Y)
          final threshold = double.tryParse(layer.thresholdCtrl.text);
          if (threshold != null && currentPrice >= threshold && threshold > 0) {
            afterDiscount = currentPrice - value;
            layerDiscountRate = (value / currentPrice) * 100;
            description =
                '满$threshold减$value：¥${currentPrice.toStringAsFixed(2)} → ¥${afterDiscount.toStringAsFixed(2)}';
          } else {
            afterDiscount = currentPrice;
            layerDiscountRate = 0;
            description =
                '满减未触发（差¥${(threshold! - currentPrice).toStringAsFixed(2)}）';
          }
          break;
        default:
          afterDiscount = currentPrice;
          layerDiscountRate = 0;
          description = '';
      }

      _steps!.add(
        CalculationStep(
          layerIndex: i + 1,
          layerType: layer.type,
          beforePrice: currentPrice,
          afterPrice: afterDiscount,
          discountRate: layerDiscountRate,
          description: description,
        ),
      );

      currentPrice = afterDiscount;
    }

    _finalPrice = currentPrice;
    _totalDiscountRate = (1 - currentPrice / originalPrice) * 100;
    _savedAmount = originalPrice - currentPrice;

    // 与单一折扣对比
    if (_layers.isNotEmpty && _layers.first.type == 'discount') {
      final firstDiscount = double.tryParse(_layers.first.valueCtrl.text);
      if (firstDiscount != null && firstDiscount > 0) {
        _singleDiscountPrice = originalPrice * (firstDiscount / 10);
      }
    }

    // 生成说明
    _explanation =
        '原价¥${originalPrice.toStringAsFixed(2)}'
        ' → 折上折¥${_finalPrice!.toStringAsFixed(2)}'
        ' = 总折扣${_totalDiscountRate!.toStringAsFixed(1)}%';

    setState(() {});
  }

  @override
  void dispose() {
    _originalPriceCtrl.dispose();
    for (final layer in _layers) {
      layer.dispose();
    }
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
          // 原价输入
          MaterialTitleCard(
            title: '商品原价',
            leadingIcon: Icons.attach_money,
            child: MaterialTextField(
              controller: _originalPriceCtrl,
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

          const SizedBox(height: QSpacing.md),

          // 折扣层级列表
          ..._layers.asMap().entries.map((entry) {
            final index = entry.key;
            final layer = entry.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: QSpacing.md),
              child: _buildDiscountLayerCard(theme, layer, index),
            );
          }),

          // 添加更多折扣
          if (_layers.length < 5)
            Center(
              child: MaterialButton(
                label: '添加折扣层级（${_layers.length}/5）',
                icon: Icons.add,
                type: ButtonType.secondary,
                size: ButtonSize.small,
                onPressed: _addLayer,
              ),
            ),

          const SizedBox(height: QSpacing.lg),

          // 结果显示
          if (_finalPrice != null)
            Column(
              children: [
                // 计算过程可视化
                if (_steps != null && _steps!.isNotEmpty)
                  MaterialTitleCard(
                    title: '计算过程',
                    leadingIcon: Icons.calculate,
                    child: Column(
                      children: _steps!.map((step) {
                        return _buildStepCard(step, theme);
                      }).toList(),
                    ),
                  ),

                const SizedBox(height: QSpacing.md),

                // 最终结果
                MaterialResultCard(
                  gradient: theme.gradient,
                  showWithAnimation: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 总折扣率
                      Row(
                        children: [
                          Expanded(
                            child: _buildResultColumn(
                              icon: Icons.percent,
                              label: '总折扣率',
                              value:
                                  '${_totalDiscountRate!.toStringAsFixed(1)}%',
                              color: QColors.warning,
                            ),
                          ),
                          const SizedBox(width: QSpacing.sm),
                          Expanded(
                            child: _buildResultColumn(
                              icon: Icons.attach_money,
                              label: '实付金额',
                              value: '¥${_finalPrice!.toStringAsFixed(2)}',
                              color: QColors.success,
                            ),
                          ),
                          const SizedBox(width: QSpacing.sm),
                          Expanded(
                            child: _buildResultColumn(
                              icon: Icons.savings,
                              label: '节省金额',
                              value: '¥${_savedAmount!.toStringAsFixed(2)}',
                              color: theme.primaryColor,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: QSpacing.md),

                      // 与单一折扣对比
                      if (_singleDiscountPrice != null &&
                          _singleDiscountPrice != _finalPrice)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(QSpacing.md),
                          decoration: BoxDecoration(
                            color: QColors.pureWhite.withOpacity(0.15),
                            borderRadius: QRadii.mdRadius,
                          ),
                          child: Text(
                            '💡 单一折扣：¥${_singleDiscountPrice!.toStringAsFixed(2)}'
                            ' → 折上折再省¥${(_singleDiscountPrice! - _finalPrice!).toStringAsFixed(2)}',
                            style: QTextStyles.bodyMedium.copyWith(
                              color: QColors.pureWhite,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildDiscountLayerCard(
    QThemeData theme,
    DiscountLayer layer,
    int index,
  ) {
    return MaterialTitleCard(
      title: '折扣层级 ${index + 1}',
      leadingIcon: Icons.layers,
      trailing: _layers.length > 1
          ? MaterialIconButton(
              icon: Icons.close,
              onPressed: () => _removeLayer(index),
              size: 32,
              iconSize: 18,
              color: theme.errorColor,
            )
          : null,
      child: Column(
        children: [
          // 折扣类型选择
          MaterialSelectField<String>(
            label: '折扣类型',
            value: layer.type,
            options: const [
              SelectOption(label: '折扣', value: 'discount', icon: Icons.percent),
              SelectOption(
                label: '优惠券',
                value: 'coupon',
                icon: Icons.confirmation_number,
              ),
              SelectOption(
                label: '满减',
                value: 'reduce',
                icon: Icons.local_offer,
              ),
            ],
            onChanged: (v) {
              if (v != null) {
                setState(() => layer.type = v);
                _calculate();
              }
            },
          ),
          const SizedBox(height: QSpacing.sm),

          // 折扣值输入
          if (layer.type == 'discount')
            MaterialTextField(
              label: '折扣',
              controller: layer.valueCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
              ],
              suffix: const Text('折'),
              onChanged: (_) => _calculate(),
              borderRadius: 12,
              noBorder: true,
            )
          else if (layer.type == 'coupon')
            MaterialTextField(
              label: '优惠券金额',
              controller: layer.valueCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
              ],
              prefixIcon: Icons.attach_money,
              onChanged: (_) => _calculate(),
              borderRadius: 12,
              noBorder: true,
            )
          else if (layer.type == 'reduce')
            Row(
              children: [
                Expanded(
                  child: MaterialTextField(
                    label: '满',
                    controller: layer.thresholdCtrl,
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
                Expanded(
                  child: MaterialTextField(
                    label: '减',
                    controller: layer.valueCtrl,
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
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildStepCard(CalculationStep step, QThemeData theme) {
    return Container(
      margin: const EdgeInsets.only(bottom: QSpacing.sm),
      padding: const EdgeInsets.all(QSpacing.md),
      decoration: BoxDecoration(
        color: theme.primaryColor.withOpacity(0.05),
        borderRadius: QRadii.mdRadius,
        border: Border.all(color: theme.primaryColor.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          // 层级标识
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              gradient: theme.gradient,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '${step.layerIndex}',
                style: QTextStyles.labelMedium.copyWith(
                  color: QColors.pureWhite,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(width: QSpacing.sm),

          // 计算过程
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _getLayerTypeName(step.layerType),
                  style: QTextStyles.labelMedium.copyWith(
                    color: theme.textSecondary,
                  ),
                ),
                Text(
                  step.description,
                  style: QTextStyles.bodyMedium.copyWith(
                    color: theme.textPrimary,
                  ),
                ),
              ],
            ),
          ),

          // 折扣率
          if (step.discountRate > 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: theme.successColor.withOpacity(0.1),
                borderRadius: QRadii.smRadius,
              ),
              child: Text(
                '-${step.discountRate.toStringAsFixed(1)}%',
                style: QTextStyles.labelSmall.copyWith(
                  color: theme.successColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _getLayerTypeName(String type) {
    switch (type) {
      case 'discount':
        return '折扣';
      case 'coupon':
        return '优惠券';
      case 'reduce':
        return '满减';
      default:
        return '';
    }
  }

  Widget _buildResultColumn({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(QSpacing.md),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: QRadii.mdRadius,
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: QSpacing.xs),
          Text(
            label,
            style: QTextStyles.labelSmall.copyWith(
              color: QColors.pureWhite.withOpacity(0.8),
            ),
          ),
          Text(
            value,
            style: QTextStyles.titleMedium.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// 折扣层级
class DiscountLayer {
  String type; // discount/coupon/reduce
  final TextEditingController valueCtrl;
  final TextEditingController thresholdCtrl = TextEditingController();

  DiscountLayer({required this.type, required this.valueCtrl});

  void dispose() {
    valueCtrl.dispose();
    thresholdCtrl.dispose();
  }
}

/// 计算步骤
class CalculationStep {
  final int layerIndex;
  final String layerType;
  final double beforePrice;
  final double afterPrice;
  final double discountRate;
  final String description;

  const CalculationStep({
    required this.layerIndex,
    required this.layerType,
    required this.beforePrice,
    required this.afterPrice,
    required this.discountRate,
    required this.description,
  });
}
