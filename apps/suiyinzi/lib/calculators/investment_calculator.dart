import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:design/design.dart';

/// 投资收益计算器 - 框架版本
class InvestmentCalculator extends StatefulWidget {
  const InvestmentCalculator({super.key});

  @override
  State<InvestmentCalculator> createState() => _InvestmentCalculatorState();
}

class _InvestmentCalculatorState extends State<InvestmentCalculator> {
  String _mode = 'compound'; // compound/regular/annualized
  final TextEditingController _principalCtrl = TextEditingController();
  final TextEditingController _rateCtrl = TextEditingController(text: '5');
  final TextEditingController _yearsCtrl = TextEditingController(text: '10');
  final TextEditingController _monthlyCtrl = TextEditingController();

  double? _finalAmount;
  double? _totalProfit;

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);

    return SingleChildScrollView(
      padding: QSpacing.pagePadding,
      child: Column(
        children: [
          MaterialTitleCard(
            title: '计算类型',
            leadingIcon: Icons.trending_up,
            child: MaterialSegmentedButton(
              selectedIndex: _mode == 'compound'
                  ? 0
                  : _mode == 'regular'
                  ? 1
                  : 2,
              onSelectionChanged: (index) {
                setState(() {
                  _mode = index == 0
                      ? 'compound'
                      : index == 1
                      ? 'regular'
                      : 'annualized';
                });
              },
              options: const [
                SegmentOption(label: '复利计算'),
                SegmentOption(label: '定投收益'),
                SegmentOption(label: '年化收益率'),
              ],
            ),
          ),
          const SizedBox(height: QSpacing.md),
          MaterialTitleCard(
            title: '投资参数',
            leadingIcon: Icons.edit,
            child: Column(
              children: [
                if (_mode == 'compound' || _mode == 'annualized')
                  MaterialTextField(
                    label: '本金',
                    controller: _principalCtrl,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                    ],
                    prefixIcon: Icons.attach_money,
                    onChanged: (_) => _calculate(),
                    borderRadius: 12,
                    noBorder: true,
                  ),
                if (_mode == 'regular')
                  MaterialTextField(
                    label: '每月投入',
                    controller: _monthlyCtrl,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                    ],
                    prefixIcon: Icons.attach_money,
                    onChanged: (_) => _calculate(),
                    borderRadius: 12,
                    noBorder: true,
                  ),
                const SizedBox(height: QSpacing.sm),
                MaterialTextField(
                  label: '年化收益率(%)',
                  controller: _rateCtrl,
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
                  label: '投资年限',
                  value: double.tryParse(_yearsCtrl.text) ?? 10,
                  min: 1,
                  max: 50,
                  step: 1,
                  onChanged: (v) {
                    _yearsCtrl.text = v.toInt().toString();
                    _calculate();
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: QSpacing.lg),
          if (_finalAmount != null)
            MaterialResultCard(
              gradient: theme.gradient,
              child: Column(
                children: [
                  Text(
                    '最终金额: ¥${_finalAmount!.toStringAsFixed(2)}',
                    style: QTextStyles.titleMedium.copyWith(
                      color: QColors.pureWhite,
                    ),
                  ),
                  if (_totalProfit != null)
                    Text(
                      '总收益: ¥${_totalProfit!.toStringAsFixed(2)}',
                      style: QTextStyles.bodyMedium.copyWith(
                        color: QColors.success,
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
    final rate = (double.tryParse(_rateCtrl.text) ?? 5) / 100;
    final years = int.tryParse(_yearsCtrl.text) ?? 10;

    if (_mode == 'compound') {
      final principal = double.tryParse(_principalCtrl.text);
      if (principal != null && principal > 0) {
        _finalAmount = principal * (1 + rate).pow(years);
        _totalProfit = _finalAmount! - principal;
      }
    } else if (_mode == 'regular') {
      final monthly = double.tryParse(_monthlyCtrl.text);
      if (monthly != null && monthly > 0) {
        final months = years * 12;
        final monthlyRate = rate / 12;
        _finalAmount =
            monthly * ((1 + monthlyRate).pow(months) - 1) / monthlyRate;
        _totalProfit = _finalAmount! - monthly * months;
      }
    }

    setState(() {});
  }

  @override
  void dispose() {
    _principalCtrl.dispose();
    _rateCtrl.dispose();
    _yearsCtrl.dispose();
    _monthlyCtrl.dispose();
    super.dispose();
  }
}

extension PowExtension on double {
  double pow(int exponent) {
    var result = 1.0;
    for (var i = 0; i < exponent; i++) {
      result *= this;
    }
    return result;
  }
}
