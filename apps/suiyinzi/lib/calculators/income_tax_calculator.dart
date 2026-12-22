import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:design/design.dart';

/// 个税计算器
///
/// 功能特性:
/// - 支持最新个税政策(2024)
/// - 五险一金计算
/// - 年终奖单独计算
/// - 税后收入明细
/// - 税率阶梯可视化
class IncomeTaxCalculator extends StatefulWidget {
  const IncomeTaxCalculator({super.key});

  @override
  State<IncomeTaxCalculator> createState() => _IncomeTaxCalculatorState();
}

class _IncomeTaxCalculatorState extends State<IncomeTaxCalculator> {
  final TextEditingController _salaryCtrl = TextEditingController();
  final TextEditingController _socialInsuranceCtrl = TextEditingController();
  final TextEditingController _housingFundCtrl = TextEditingController();
  final TextEditingController _bonusCtrl = TextEditingController();
  bool _calculateBonus = false;

  double? _taxableIncome;
  double? _taxAmount;
  double? _afterTaxIncome;
  double? _bonusTax;
  double? _bonusAfterTax;
  double? _totalTax;
  double? _totalAfterTax;
  int? _taxBracket;

  // 个税税率表(2024)
  final List<TaxBracket> _taxBrackets = [
    TaxBracket(min: 0, max: 3000, rate: 3, deduction: 0),
    TaxBracket(min: 3000, max: 12000, rate: 10, deduction: 210),
    TaxBracket(min: 12000, max: 25000, rate: 20, deduction: 1410),
    TaxBracket(min: 25000, max: 35000, rate: 25, deduction: 2660),
    TaxBracket(min: 35000, max: 55000, rate: 30, deduction: 4410),
    TaxBracket(min: 55000, max: 80000, rate: 35, deduction: 7160),
    TaxBracket(min: 80000, max: double.infinity, rate: 45, deduction: 15160),
  ];

  void _calculate() {
    final salary = double.tryParse(_salaryCtrl.text);
    if (salary == null || salary <= 0) return;

    final socialInsurance = double.tryParse(_socialInsuranceCtrl.text) ?? 0;
    final housingFund = double.tryParse(_housingFundCtrl.text) ?? 0;
    final bonus = double.tryParse(_bonusCtrl.text) ?? 0;

    // 计算应纳税所得额
    final deductions = socialInsurance + housingFund + 5000; // 五险一金+起征点
    _taxableIncome = salary - deductions;

    if (_taxableIncome! <= 0) {
      _taxAmount = 0;
      _taxBracket = 0;
    } else {
      // 查找对应税率档位
      for (var i = 0; i < _taxBrackets.length; i++) {
        final bracket = _taxBrackets[i];
        if (_taxableIncome! <= bracket.max) {
          _taxBracket = i + 1;
          _taxAmount = _taxableIncome! * bracket.rate / 100 - bracket.deduction;
          break;
        }
      }
    }

    _afterTaxIncome = salary - socialInsurance - housingFund - _taxAmount!;

    // 年终奖单独计税
    if (_calculateBonus && bonus > 0) {
      final monthlyBonus = bonus / 12;
      for (var i = 0; i < _taxBrackets.length; i++) {
        final bracket = _taxBrackets[i];
        if (monthlyBonus <= bracket.max) {
          _bonusTax = bonus * bracket.rate / 100 - bracket.deduction;
          break;
        }
      }
      _bonusAfterTax = bonus - _bonusTax!;
      _totalTax = _taxAmount! + _bonusTax!;
      _totalAfterTax = _afterTaxIncome! + _bonusAfterTax!;
    }

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);

    return SingleChildScrollView(
      padding: QSpacing.pagePadding,
      child: Column(
        children: [
          // 工资输入
          MaterialTitleCard(
            title: '税前工资',
            leadingIcon: Icons.account_balance_wallet,
            child: MaterialTextField(
              controller: _salaryCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
              ],
              hintText: '请输入税前月工资',
              suffixText: '元',
              prefixText: '¥',
              onChanged: (_) => _calculate(),
              borderRadius: 12,
              isDense: true,
              noBorder: true,
            ),
          ),

          const SizedBox(height: QSpacing.md),

          // 五险一金
          MaterialTitleCard(
            title: '五险一金',
            leadingIcon: Icons.health_and_safety,
            child: Row(
              children: [
                Expanded(
                  child: MaterialTextField(
                    controller: _socialInsuranceCtrl,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                    ],
                    hintText: '社保金额',
                    suffixText: '元',
                    prefixText: '¥',
                    onChanged: (_) => _calculate(),
                    borderRadius: 12,
                    isDense: true,
                    noBorder: true,
                  ),
                ),
                Container(
                  width: 1,
                  height: 48,
                  margin: const EdgeInsets.symmetric(horizontal: QSpacing.sm),
                  color: theme.textHint.withValues(alpha: 0.3),
                ),
                Expanded(
                  child: MaterialTextField(
                    controller: _housingFundCtrl,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                    ],
                    hintText: '公积金金额',
                    suffixText: '元',
                    prefixText: '¥',
                    onChanged: (_) => _calculate(),
                    borderRadius: 12,
                    isDense: true,
                    noBorder: true,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: QSpacing.md),

          // 年终奖(可选)
          MaterialExpandableCard(
            title: '年终奖计算',
            subtitle: '单独计税',
            subtitleStyle: const TextStyle(fontWeight: FontWeight.bold),
            leadingIcon: Icons.card_giftcard,
            expandedIcon: Icons.keyboard_arrow_up,
            collapsedIcon: Icons.keyboard_arrow_down,
            iconSize: 28,
            expandedContent: Column(
              children: [
                MaterialTextField(
                  controller: _bonusCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                  ],
                  hintText: '请输入年终奖金额',
                  suffixText: '元',
                  prefixText: '¥',
                  onChanged: (_) => _calculate(),
                  borderRadius: 12,
                  isDense: true,
                  noBorder: true,
                ),
              ],
            ),
          ),

          const SizedBox(height: QSpacing.lg),

          // 结果
          if (_afterTaxIncome != null)
            MaterialResultCard(
              gradient: theme.gradient,
              child: Column(
                children: [
                  _buildResultItem(
                    icon: Icons.person,
                    label: '税后工资',
                    value: '¥${_afterTaxIncome!.toStringAsFixed(2)}',
                    subValue: '档位${_taxBracket ?? 1}',
                    color: QColors.success,
                    isIncome: true,
                  ),
                  const SizedBox(height: QSpacing.sm),
                  _buildResultItem(
                    icon: Icons.receipt,
                    label: '个税',
                    value: '¥${_taxAmount!.toStringAsFixed(2)}',
                    color: QColors.error,
                    isIncome: false,
                  ),
                  if (_calculateBonus && _bonusAfterTax != null)
                    Padding(
                      padding: const EdgeInsets.only(top: QSpacing.sm),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: _buildResultItem(
                                  icon: Icons.card_giftcard,
                                  label: '年终奖税后',
                                  value:
                                      '¥${_bonusAfterTax!.toStringAsFixed(2)}',
                                  color: QColors.success,
                                  isIncome: true,
                                ),
                              ),
                              const SizedBox(width: QSpacing.sm),
                              Expanded(
                                child: _buildResultItem(
                                  icon: Icons.receipt,
                                  label: '年终奖税',
                                  value: '¥${_bonusTax!.toStringAsFixed(2)}',
                                  color: QColors.error,
                                  isIncome: false,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: QSpacing.sm),
                          Container(
                            padding: const EdgeInsets.all(QSpacing.md),
                            decoration: BoxDecoration(
                              color: QColors.pureWhite.withOpacity(0.15),
                              borderRadius: QRadii.mdRadius,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    '总收入: ¥${_totalAfterTax!.toStringAsFixed(2)}',
                                    style: const TextStyle(
                                      fontSize: 26,
                                      color: QColors.success,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                Text(
                                  '总税: ¥${_totalTax!.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    fontSize: 26,
                                    color: QColors.error,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),

          const SizedBox(height: QSpacing.xl),

          // 计算按钮
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: _calculate,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFFB74D),
                foregroundColor: QColors.pureWhite,
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                '计算',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultItem({
    required IconData icon,
    required String label,
    required String value,
    String? subValue,
    required Color color,
    bool isIncome = true,
  }) {
    return Container(
      padding: const EdgeInsets.all(QSpacing.md),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: QRadii.mdRadius,
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: QSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF757575), // 中灰色
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 26,
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          if (subValue != null)
            Text(
              subValue,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF9E9E9E),
              ), // 浅灰色
            ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _salaryCtrl.dispose();
    _socialInsuranceCtrl.dispose();
    _housingFundCtrl.dispose();
    _bonusCtrl.dispose();
    super.dispose();
  }
}

class TaxBracket {
  final double min;
  final double max;
  final double rate;
  final double deduction;

  const TaxBracket({
    required this.min,
    required this.max,
    required this.rate,
    required this.deduction,
  });
}
