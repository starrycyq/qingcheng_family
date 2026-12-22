import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:design/design.dart';

/// 房贷计算器 - 框架版本
class MortgageCalculator extends StatefulWidget {
  const MortgageCalculator({super.key});

  @override
  State<MortgageCalculator> createState() => _MortgageCalculatorState();
}

class _MortgageCalculatorState extends State<MortgageCalculator> {
  String _loanType = 'commercial'; // commercial/fund/combined
  String _repaymentMethod = 'equal'; // equal/principal
  final TextEditingController _amountCtrl = TextEditingController();
  final TextEditingController _yearsCtrl = TextEditingController(text: '30');
  final TextEditingController _rateCtrl = TextEditingController(text: '4.9');

  double? _monthlyPayment;
  double? _totalInterest;
  double? _totalPayment;

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);

    return SingleChildScrollView(
      padding: QSpacing.pagePadding,
      child: Column(
        children: [
          MaterialTitleCard(
            title: '贷款类型',
            leadingIcon: Icons.home,
            child: MaterialSegmentedButton(
              selectedIndex: _loanType == 'commercial'
                  ? 0
                  : _loanType == 'fund'
                  ? 1
                  : 2,
              onSelectionChanged: (index) {
                setState(() {
                  _loanType = index == 0
                      ? 'commercial'
                      : index == 1
                      ? 'fund'
                      : 'combined';
                });
              },
              options: const [
                SegmentOption(label: '商业贷款'),
                SegmentOption(label: '公积金'),
                SegmentOption(label: '组合贷'),
              ],
            ),
          ),
          const SizedBox(height: QSpacing.md),
          MaterialTitleCard(
            title: '还款方式',
            leadingIcon: Icons.account_balance,
            child: MaterialSegmentedButton(
              selectedIndex: _repaymentMethod == 'equal' ? 0 : 1,
              onSelectionChanged: (index) {
                setState(() {
                  _repaymentMethod = index == 0 ? 'equal' : 'principal';
                });
              },
              options: const [
                SegmentOption(label: '等额本息'),
                SegmentOption(label: '等额本金'),
              ],
            ),
          ),
          const SizedBox(height: QSpacing.md),
          MaterialTitleCard(
            title: '贷款信息',
            leadingIcon: Icons.edit,
            child: Column(
              children: [
                MaterialTextField(
                  label: '贷款金额(万)',
                  controller: _amountCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                  ],
                  onChanged: (_) => _calculate(),
                  borderRadius: 12,
                  noBorder: true,
                ),
                const SizedBox(height: QSpacing.sm),
                MaterialNumberField(
                  label: '贷款年限(年)',
                  value: double.tryParse(_yearsCtrl.text) ?? 30,
                  min: 1,
                  max: 30,
                  step: 1,
                  onChanged: (v) {
                    _yearsCtrl.text = v.toInt().toString();
                    _calculate();
                  },
                ),
                const SizedBox(height: QSpacing.sm),
                MaterialTextField(
                  label: '年利率(%)',
                  controller: _rateCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                  ],
                  onChanged: (_) => _calculate(),
                  borderRadius: 12,
                  noBorder: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: QSpacing.lg),
          if (_monthlyPayment != null)
            MaterialResultCard(
              gradient: theme.gradient,
              child: Column(
                children: [
                  Text(
                    '月供: ¥${_monthlyPayment!.toStringAsFixed(2)}',
                    style: QTextStyles.titleMedium.copyWith(
                      color: QColors.pureWhite,
                    ),
                  ),
                  Text(
                    '总利息: ¥${_totalInterest!.toStringAsFixed(2)}',
                    style: QTextStyles.bodyMedium.copyWith(
                      color: QColors.pureWhite,
                    ),
                  ),
                  Text(
                    '总还款: ¥${_totalPayment!.toStringAsFixed(2)}',
                    style: QTextStyles.bodyMedium.copyWith(
                      color: QColors.pureWhite,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  void _calculate() {
    final amount = (double.tryParse(_amountCtrl.text) ?? 0) * 10000; // 万元转元
    final years = int.tryParse(_yearsCtrl.text) ?? 30;
    final rate = (double.tryParse(_rateCtrl.text) ?? 4.9) / 100;

    if (amount <= 0) return;

    final months = years * 12;
    final monthlyRate = rate / 12;

    if (_repaymentMethod == 'equal') {
      // 等额本息
      _monthlyPayment =
          amount *
          monthlyRate *
          (1 + monthlyRate).pow(months) /
          ((1 + monthlyRate).pow(months) - 1);
      _totalPayment = _monthlyPayment! * months;
      _totalInterest = _totalPayment! - amount;
    } else {
      // 等额本金(首月)
      _monthlyPayment = amount / months + amount * monthlyRate;
      _totalPayment = amount + amount * monthlyRate * (months + 1) / 2;
      _totalInterest = _totalPayment! - amount;
    }

    setState(() {});
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _yearsCtrl.dispose();
    _rateCtrl.dispose();
    super.dispose();
  }
}

extension PowExtension on num {
  num pow(int exponent) {
    return this.toDouble().pow(exponent);
  }
}

extension DoublePowExtension on double {
  double pow(int exponent) {
    var result = 1.0;
    for (var i = 0; i < exponent; i++) {
      result *= this;
    }
    return result;
  }
}
