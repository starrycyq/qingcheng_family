import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:design/design.dart';

/// 时间成本计算器 - 框架版本
class TimeCostCalculator extends StatefulWidget {
  const TimeCostCalculator({super.key});

  @override
  State<TimeCostCalculator> createState() => _TimeCostCalculatorState();
}

class _TimeCostCalculatorState extends State<TimeCostCalculator> {
  final TextEditingController _hourlyRateCtrl = TextEditingController();
  final TextEditingController _hoursCtrl = TextEditingController();
  final TextEditingController _discountCtrl = TextEditingController();

  double? _timeCost;
  double? _savedAmount;
  String? _suggestion;

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);

    return SingleChildScrollView(
      padding: QSpacing.pagePadding,
      child: Column(
        children: [
          MaterialTitleCard(
            title: '时间价值',
            leadingIcon: Icons.schedule,
            child: MaterialTextField(
              label: '每小时价值',
              controller: _hourlyRateCtrl,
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
          MaterialTitleCard(
            title: '购物时间',
            leadingIcon: Icons.shopping_cart,
            child: Column(
              children: [
                MaterialNumberField(
                  label: '花费时间(小时)',
                  value: double.tryParse(_hoursCtrl.text) ?? 1,
                  min: 0,
                  max: 24,
                  step: 0.5,
                  decimalPlaces: 1,
                  onChanged: (v) {
                    _hoursCtrl.text = v.toStringAsFixed(1);
                    _calculate();
                  },
                ),
                const SizedBox(height: QSpacing.sm),
                MaterialTextField(
                  label: '节省金额',
                  controller: _discountCtrl,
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
          ),
          const SizedBox(height: QSpacing.lg),
          if (_timeCost != null)
            MaterialResultCard(
              gradient: theme.gradient,
              child: Column(
                children: [
                  Text(
                    '时间成本: ¥${_timeCost!.toStringAsFixed(2)}',
                    style: QTextStyles.titleMedium.copyWith(
                      color: QColors.pureWhite,
                    ),
                  ),
                  if (_savedAmount != null)
                    Padding(
                      padding: const EdgeInsets.only(top: QSpacing.sm),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              '节省金额: ¥${_savedAmount!.toStringAsFixed(2)}',
                              style: QTextStyles.bodyMedium.copyWith(
                                color: QColors.success,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              _timeCost! <= _savedAmount! ? '值得' : '不值得',
                              style: QTextStyles.bodyMedium.copyWith(
                                color: _timeCost! <= _savedAmount!
                                    ? QColors.success
                                    : QColors.warning,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (_suggestion != null)
                    Padding(
                      padding: const EdgeInsets.only(top: QSpacing.sm),
                      child: Text(
                        _suggestion!,
                        style: QTextStyles.bodySmall.copyWith(
                          color: QColors.pureWhite,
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

  void _calculate() {
    final hourlyRate = double.tryParse(_hourlyRateCtrl.text);
    final hours = double.tryParse(_hoursCtrl.text);
    final saved = double.tryParse(_discountCtrl.text);

    if (hourlyRate != null && hours != null && hourlyRate > 0 && hours > 0) {
      _timeCost = hourlyRate * hours;

      if (saved != null && saved > 0) {
        _savedAmount = saved;

        if (_timeCost! <= _savedAmount!) {
          _suggestion = '购物节省的金额大于时间成本，值得花费时间去购物';
        } else {
          _suggestion = '时间成本大于节省金额，不值得花费这么多时间，建议直接购买';
        }
      }

      setState(() {});
    }
  }

  @override
  void dispose() {
    _hourlyRateCtrl.dispose();
    _hoursCtrl.dispose();
    _discountCtrl.dispose();
    super.dispose();
  }
}
