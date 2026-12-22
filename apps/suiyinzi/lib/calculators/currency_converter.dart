import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:design/design.dart';

/// 汇率换算 - 框架版本
class CurrencyConverter extends StatefulWidget {
  const CurrencyConverter({super.key});

  @override
  State<CurrencyConverter> createState() => _CurrencyConverterState();
}

class _CurrencyConverterState extends State<CurrencyConverter> {
  final TextEditingController _amountCtrl = TextEditingController();
  String _fromCurrency = 'CNY';
  String _toCurrency = 'USD';
  final TextEditingController _rateCtrl = TextEditingController(text: '7.2');

  double? _result;

  final List<CurrencyInfo> _currencies = [
    CurrencyInfo(code: 'CNY', name: '人民币', symbol: '¥'),
    CurrencyInfo(code: 'USD', name: '美元', symbol: '\$'),
    CurrencyInfo(code: 'EUR', name: '欧元', symbol: '€'),
    CurrencyInfo(code: 'JPY', name: '日元', symbol: '¥'),
    CurrencyInfo(code: 'GBP', name: '英镑', symbol: '£'),
    CurrencyInfo(code: 'KRW', name: '韩元', symbol: '₩'),
    CurrencyInfo(code: 'HKD', name: '港币', symbol: 'HK\$'),
    CurrencyInfo(code: 'AUD', name: '澳元', symbol: 'A\$'),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);

    return SingleChildScrollView(
      padding: QSpacing.pagePadding,
      child: Column(
        children: [
          MaterialTitleCard(
            title: '货币选择',
            leadingIcon: Icons.public,
            child: Row(
              children: [
                Expanded(
                  child: MaterialSelectField<String>(
                    label: '从',
                    value: _fromCurrency,
                    options: _currencies
                        .map(
                          (c) => SelectOption(
                            label: '${c.symbol} ${c.name}',
                            value: c.code,
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _fromCurrency = v);
                      _calculate();
                    },
                  ),
                ),
                const SizedBox(width: QSpacing.sm),
                Expanded(
                  child: MaterialSelectField<String>(
                    label: '到',
                    value: _toCurrency,
                    options: _currencies
                        .map(
                          (c) => SelectOption(
                            label: '${c.symbol} ${c.name}',
                            value: c.code,
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _toCurrency = v);
                      _calculate();
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: QSpacing.md),
          MaterialTitleCard(
            title: '金额',
            leadingIcon: Icons.attach_money,
            child: Column(
              children: [
                MaterialTextField(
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
                MaterialTextField(
                  label: '汇率(手动输入)',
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
          if (_result != null)
            MaterialResultCard(
              gradient: theme.gradient,
              child: Text(
                '${_currencies.firstWhere((c) => c.code == _toCurrency).symbol}${_result!.toStringAsFixed(2)}',
                style: QTextStyles.titleLarge.copyWith(
                  color: QColors.pureWhite,
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _calculate() {
    final amount = double.tryParse(_amountCtrl.text);
    final rate = double.tryParse(_rateCtrl.text);

    if (amount != null && rate != null && amount > 0 && rate > 0) {
      _result = amount / rate;
      setState(() {});
    }
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _rateCtrl.dispose();
    super.dispose();
  }
}

class CurrencyInfo {
  final String code;
  final String name;
  final String symbol;

  const CurrencyInfo({
    required this.code,
    required this.name,
    required this.symbol,
  });
}
