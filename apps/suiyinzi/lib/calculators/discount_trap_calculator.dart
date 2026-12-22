import 'package:flutter/material.dart' hide MaterialButton;
import 'package:flutter/services.dart';
import 'package:design/design.dart';

/// 满减陷阱解析器 - 精细化版本
///
/// 功能特性:
/// - 支持多种满减类型(满X减Y/满X折/阶梯满减)
/// - 支持多重满减叠加
/// - 智能凑单建议(显示临界点距离)
/// - 显示浪费金额(超出临界点浪费多少)
/// - 与直接打折对比
/// - 与优惠券叠加对比
class DiscountTrapCalculator extends StatefulWidget {
  const DiscountTrapCalculator({super.key});

  @override
  State<DiscountTrapCalculator> createState() => _DiscountTrapCalculatorState();
}

class _DiscountTrapCalculatorState extends State<DiscountTrapCalculator> {
  // 满减类型
  String _discountType = 'reduce'; // reduce/discount/staircase

  // 基础参数
  final TextEditingController _thresholdCtrl = TextEditingController();
  final TextEditingController _discountValueCtrl = TextEditingController();

  // 阶梯满减
  final List<StaircaseDiscount> _staircaseDiscounts = [
    StaircaseDiscount(
      thresholdCtrl: TextEditingController(),
      discountCtrl: TextEditingController(),
    ),
    StaircaseDiscount(
      thresholdCtrl: TextEditingController(),
      discountCtrl: TextEditingController(),
    ),
  ];

  // 当前金额
  final TextEditingController _currentAmountCtrl = TextEditingController();

  // 优惠券叠加
  final TextEditingController _couponCtrl = TextEditingController();
  bool _hasCoupon = false;

  // 结果
  double? _realDiscountRate;
  double? _equivalentDirectDiscount;
  double? _optimalAmount;
  double? _currentDiscountRate;
  double? _wastedAmount;
  double? _gapToThreshold;
  String? _suggestion;
  List<DiscountStep>? _steps;

  void _calculate() {
    final threshold = double.tryParse(_thresholdCtrl.text);
    final discountValue = double.tryParse(_discountValueCtrl.text);
    final currentAmount = double.tryParse(_currentAmountCtrl.text);
    final coupon = double.tryParse(_couponCtrl.text);

    if (threshold == null ||
        discountValue == null ||
        threshold <= 0 ||
        discountValue <= 0) {
      setState(() {
        _realDiscountRate = null;
      });
      return;
    }

    // 计算真实折扣率
    _calculateRealDiscountRate(threshold, discountValue);

    // 计算当前金额的情况
    if (currentAmount != null && currentAmount > 0) {
      _calculateCurrentAmount(currentAmount, threshold, discountValue, coupon);
    }

    // 生成建议
    _generateSuggestion();

    setState(() {});
  }

  void _calculateRealDiscountRate(double threshold, double discountValue) {
    if (_discountType == 'reduce') {
      // 满X减Y
      _realDiscountRate = (discountValue / threshold) * 100;
      _equivalentDirectDiscount = (1 - discountValue / threshold) * 10;
      _optimalAmount = threshold;
    } else if (_discountType == 'discount') {
      // 满X折
      _realDiscountRate = (1 - (threshold / 10)) * 100;
      _equivalentDirectDiscount = threshold;
      _optimalAmount = discountValue; // 这里discountValue是触发门槛
    } else if (_discountType == 'staircase') {
      // 阶梯满减
      _steps = [];
      for (final staircase in _staircaseDiscounts) {
        final sThreshold = double.tryParse(staircase.thresholdCtrl.text);
        final sDiscount = double.tryParse(staircase.discountCtrl.text);
        if (sThreshold != null &&
            sDiscount != null &&
            sThreshold > 0 &&
            sDiscount > 0) {
          final rate = (sDiscount / sThreshold) * 100;
          final equiv = (1 - sDiscount / sThreshold) * 10;
          _steps!.add(
            DiscountStep(
              threshold: sThreshold,
              discount: sDiscount,
              realRate: rate,
              equivDiscount: equiv,
            ),
          );
        }
      }
      if (_steps!.isNotEmpty) {
        // 使用第一个阶梯作为基础
        final firstStep = _steps!.first;
        _realDiscountRate = firstStep.realRate;
        _equivalentDirectDiscount = firstStep.equivDiscount;
        _optimalAmount = firstStep.threshold;
      }
    }
  }

  void _calculateCurrentAmount(
    double currentAmount,
    double threshold,
    double discountValue,
    double? coupon,
  ) {
    if (_discountType == 'staircase' && _steps != null) {
      // 阶梯满减的特殊计算
      DiscountStep? applicableStep;
      for (final step in _steps!) {
        if (currentAmount >= step.threshold) {
          applicableStep = step;
        }
      }
      if (applicableStep != null) {
        final afterDiscount = currentAmount - applicableStep.discount;
        final afterCoupon = coupon != null && coupon > 0
            ? afterDiscount - coupon
            : afterDiscount;
        _currentDiscountRate = (applicableStep.discount / currentAmount) * 100;
        _wastedAmount = currentAmount - applicableStep.threshold;
        _gapToThreshold = applicableStep.threshold - currentAmount;
      } else {
        // 未达到任何门槛
        final nextStep = _steps!.firstWhere(
          (s) => s.threshold > currentAmount,
          orElse: () => _steps!.last,
        );
        _currentDiscountRate = 0;
        _gapToThreshold = nextStep.threshold - currentAmount;
        _wastedAmount = 0;
      }
    } else {
      // 单一满减
      if (currentAmount >= threshold) {
        final afterDiscount = currentAmount - discountValue;
        final afterCoupon = coupon != null && coupon > 0
            ? afterDiscount - coupon
            : afterDiscount;
        _currentDiscountRate = (discountValue / currentAmount) * 100;
        _wastedAmount = currentAmount - threshold;
        _gapToThreshold = 0;
      } else {
        _currentDiscountRate = 0;
        _gapToThreshold = threshold - currentAmount;
        _wastedAmount = 0;
      }
    }
  }

  void _generateSuggestion() {
    if (_currentDiscountRate == null) return;

    if (_currentDiscountRate! > 0) {
      if (_wastedAmount != null && _wastedAmount! > 0) {
        final wastedPercent =
            (_wastedAmount! / double.parse(_thresholdCtrl.text)) * 100;
        if (wastedPercent > 30) {
          _suggestion =
              '⚠️ 已超门槛${wastedPercent.toStringAsFixed(0)}%，浪费¥${_wastedAmount!.toStringAsFixed(2)}！考虑拆单';
        } else if (wastedPercent > 10) {
          _suggestion =
              '💡 已超门槛${wastedPercent.toStringAsFixed(0)}%，浪费¥${_wastedAmount!.toStringAsFixed(2)}，可接受';
        } else {
          _suggestion = '✓ 刚好或接近门槛，享受最优折扣率';
        }
      } else {
        _suggestion = '✓ 刚好达到门槛，享受最优折扣率';
      }
    } else {
      if (_gapToThreshold != null && _gapToThreshold! > 0) {
        final current = double.parse(_currentAmountCtrl.text);
        final gapRatio = (_gapToThreshold! / current);
        if (gapRatio > 0.5) {
          _suggestion =
              '⚠️ 需凑单¥${_gapToThreshold!.toStringAsFixed(2)}（超${(gapRatio * 100).toStringAsFixed(0)}%），不值得强行凑单';
        } else if (gapRatio > 0.2) {
          _suggestion =
              '💡 需凑单¥${_gapToThreshold!.toStringAsFixed(2)}（${(gapRatio * 100).toStringAsFixed(0)}%），考虑是否凑单';
        } else {
          _suggestion =
              '✓ 只需凑¥${_gapToThreshold!.toStringAsFixed(2)}（${(gapRatio * 100).toStringAsFixed(0)}%），值得凑单';
        }
      }
    }
  }

  void _addStaircase() {
    if (_staircaseDiscounts.length < 5) {
      setState(() {
        _staircaseDiscounts.add(
          StaircaseDiscount(
            thresholdCtrl: TextEditingController(),
            discountCtrl: TextEditingController(),
          ),
        );
      });
    }
  }

  void _removeStaircase(int index) {
    if (_staircaseDiscounts.length > 2) {
      setState(() {
        _staircaseDiscounts[index].dispose();
        _staircaseDiscounts.removeAt(index);
      });
      _calculate();
    }
  }

  @override
  void dispose() {
    _thresholdCtrl.dispose();
    _discountValueCtrl.dispose();
    _currentAmountCtrl.dispose();
    _couponCtrl.dispose();
    for (final staircase in _staircaseDiscounts) {
      staircase.dispose();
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
          // 满减类型选择
          MaterialTitleCard(
            title: '满减类型',
            leadingIcon: Icons.psychology,
            child: MaterialSegmentedButton(
              options: const [
                SegmentOption(label: '满X减Y'),
                SegmentOption(label: '满X折'),
                SegmentOption(label: '阶梯满减'),
              ],
              selectedIndex: _discountType == 'reduce'
                  ? 0
                  : _discountType == 'discount'
                  ? 1
                  : 2,
              onSelectionChanged: (index) {
                setState(() {
                  _discountType = index == 0
                      ? 'reduce'
                      : index == 1
                      ? 'discount'
                      : 'staircase';
                });
                _calculate();
              },
            ),
          ),

          const SizedBox(height: QSpacing.md),

          // 参数输入(根据类型)
          if (_discountType != 'staircase')
            MaterialTitleCard(
              title: '满减规则',
              leadingIcon: Icons.rule,
              child: Row(
                children: [
                  Expanded(
                    child: MaterialTextField(
                      label: _discountType == 'reduce' ? '满' : '折扣',
                      controller: _thresholdCtrl,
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
                      label: _discountType == 'reduce' ? '减' : '门槛',
                      controller: _discountValueCtrl,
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
            )
          else
            // 阶梯满减输入
            MaterialTitleCard(
              title: '阶梯满减规则',
              leadingIcon: Icons.stairs,
              child: Column(
                children: [
                  ..._staircaseDiscounts.asMap().entries.map((entry) {
                    final index = entry.key;
                    final staircase = entry.value;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: QSpacing.sm),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: MaterialTextField(
                              label: '满',
                              controller: staircase.thresholdCtrl,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                  RegExp(r'[0-9.]'),
                                ),
                              ],
                              onChanged: (_) => _calculate(),
                              borderRadius: 12,
                              noBorder: true,
                            ),
                          ),
                          const SizedBox(width: QSpacing.sm),
                          Expanded(
                            flex: 2,
                            child: MaterialTextField(
                              label: '减',
                              controller: staircase.discountCtrl,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                  RegExp(r'[0-9.]'),
                                ),
                              ],
                              onChanged: (_) => _calculate(),
                              borderRadius: 12,
                              noBorder: true,
                            ),
                          ),
                          if (_staircaseDiscounts.length > 2)
                            MaterialIconButton(
                              icon: Icons.close,
                              onPressed: () => _removeStaircase(index),
                              size: 32,
                              iconSize: 18,
                              color: theme.errorColor,
                            ),
                        ],
                      ),
                    );
                  }),
                  if (_staircaseDiscounts.length < 5)
                    MaterialButton(
                      label: '添加阶梯（${_staircaseDiscounts.length}/5）',
                      icon: Icons.add,
                      type: ButtonType.secondary,
                      size: ButtonSize.small,
                      onPressed: _addStaircase,
                    ),
                ],
              ),
            ),

          const SizedBox(height: QSpacing.md),

          // 当前金额
          MaterialTitleCard(
            title: '当前消费金额',
            leadingIcon: Icons.shopping_cart,
            child: MaterialTextField(
              controller: _currentAmountCtrl,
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

          // 优惠券叠加
          MaterialExpandableCard(
            title: '优惠券叠加',
            subtitle: '与优惠券叠加使用（可选）',
            leadingIcon: Icons.confirmation_number,
            expandedContent: MaterialTextField(
              label: '优惠券金额',
              controller: _couponCtrl,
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

          const SizedBox(height: QSpacing.lg),

          // 结果显示
          if (_realDiscountRate != null)
            MaterialResultCard(
              gradient: theme.gradient,
              showWithAnimation: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 真实折扣率
                  _buildResultRow(
                    icon: Icons.warning_amber,
                    label: '真实折扣率',
                    value: '${_realDiscountRate!.toStringAsFixed(1)}%',
                    subValue:
                        '约 ${_equivalentDirectDiscount!.toStringAsFixed(1)} 折',
                    color: QColors.warning,
                  ),
                  const SizedBox(height: QSpacing.sm),

                  // 最优凑单金额
                  if (_optimalAmount != null)
                    _buildResultRow(
                      icon: Icons.check_circle,
                      label: '最优凑单金额',
                      value: '¥${_optimalAmount!.toStringAsFixed(2)}',
                      subValue: '刚好达到门槛',
                      color: QColors.success,
                    ),

                  // 当前金额分析
                  if (_currentDiscountRate != null)
                    Padding(
                      padding: const EdgeInsets.only(top: QSpacing.sm),
                      child: _buildResultRow(
                        icon: Icons.analytics,
                        label: '当前折扣率',
                        value: _currentDiscountRate == 0
                            ? '未达门槛，无折扣'
                            : '${_currentDiscountRate!.toStringAsFixed(1)}%',
                        subValue: _wastedAmount != null && _wastedAmount! > 0
                            ? '浪费¥${_wastedAmount!.toStringAsFixed(2)}'
                            : _gapToThreshold != null && _gapToThreshold! > 0
                            ? '差¥${_gapToThreshold!.toStringAsFixed(2)}'
                            : '最优',
                        color: _currentDiscountRate! > 0
                            ? (_wastedAmount != null && _wastedAmount! > 0
                                  ? QColors.warning
                                  : QColors.success)
                            : QColors.error,
                      ),
                    ),

                  // 建议
                  if (_suggestion != null)
                    Padding(
                      padding: const EdgeInsets.only(top: QSpacing.md),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(QSpacing.md),
                        decoration: BoxDecoration(
                          color: QColors.pureWhite.withOpacity(0.15),
                          borderRadius: QRadii.mdRadius,
                        ),
                        child: Text(
                          _suggestion!,
                          style: QTextStyles.bodyMedium.copyWith(
                            color: QColors.pureWhite,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildResultRow({
    required IconData icon,
    required String label,
    required String value,
    required String subValue,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(QSpacing.md),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: QRadii.mdRadius,
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: QSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: QTextStyles.labelMedium.copyWith(
                    color: QColors.pureWhite.withOpacity(0.9),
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
          ),
          Text(
            subValue,
            style: QTextStyles.labelSmall.copyWith(
              color: QColors.pureWhite.withOpacity(0.8),
            ),
          ),
        ],
      ),
    );
  }
}

/// 阶梯满减项
class StaircaseDiscount {
  final TextEditingController thresholdCtrl;
  final TextEditingController discountCtrl;

  StaircaseDiscount({required this.thresholdCtrl, required this.discountCtrl});

  void dispose() {
    thresholdCtrl.dispose();
    discountCtrl.dispose();
  }
}

/// 折扣步骤
class DiscountStep {
  final double threshold;
  final double discount;
  final double realRate;
  final double equivDiscount;

  const DiscountStep({
    required this.threshold,
    required this.discount,
    required this.realRate,
    required this.equivDiscount,
  });
}
