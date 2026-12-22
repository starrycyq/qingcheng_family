import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:design/design.dart';

/// 单价换算器 - 框架版本
class UnitPriceConverter extends StatefulWidget {
  const UnitPriceConverter({super.key});

  @override
  State<UnitPriceConverter> createState() => _UnitPriceConverterState();
}

class _UnitPriceConverterState extends State<UnitPriceConverter> {
  final TextEditingController _priceCtrl = TextEditingController();
  final TextEditingController _quantityCtrl = TextEditingController();
  String _fromUnit = 'g';
  String _toUnit = 'kg';

  double? _result;

  final List<UnitInfo> _units = [
    UnitInfo(name: 'g', factor: 1),
    UnitInfo(name: 'kg', factor: 1000),
    UnitInfo(name: 'mg', factor: 0.001),
    UnitInfo(name: '斤', factor: 500),
    UnitInfo(name: '两', factor: 50),
    UnitInfo(name: 'ml', factor: 1),
    UnitInfo(name: 'L', factor: 1000),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);

    return SingleChildScrollView(
      padding: QSpacing.pagePadding,
      child: Column(
        children: [
          MaterialTitleCard(
            title: '单位换算',
            leadingIcon: Icons.scale,
            child: Column(
              children: [
                MaterialTextField(
                  label: '价格',
                  controller: _priceCtrl,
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
                  label: '数量',
                  controller: _quantityCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                  ],
                  onChanged: (_) => _calculate(),
                  borderRadius: 12,
                  noBorder: true,
                ),
                const SizedBox(height: QSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: MaterialSelectField<String>(
                        label: '原单位',
                        value: _fromUnit,
                        options: _units
                            .map(
                              (u) => SelectOption(label: u.name, value: u.name),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _fromUnit = v);
                          _calculate();
                        },
                      ),
                    ),
                    const SizedBox(width: QSpacing.sm),
                    Expanded(
                      child: MaterialSelectField<String>(
                        label: '目标单位',
                        value: _toUnit,
                        options: _units
                            .map(
                              (u) => SelectOption(label: u.name, value: u.name),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _toUnit = v);
                          _calculate();
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: QSpacing.lg),
          if (_result != null)
            MaterialResultCard(
              gradient: theme.gradient,
              child: Text(
                '¥${_result!.toStringAsFixed(4)}/$_toUnit',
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
    final price = double.tryParse(_priceCtrl.text);
    final quantity = double.tryParse(_quantityCtrl.text);

    if (price != null && quantity != null && price > 0 && quantity > 0) {
      final fromFactor = _units.firstWhere((u) => u.name == _fromUnit).factor;
      final toFactor = _units.firstWhere((u) => u.name == _toUnit).factor;

      final normalizedQuantity = quantity * fromFactor;
      _result = price / normalizedQuantity * toFactor;
      setState(() {});
    }
  }

  @override
  void dispose() {
    _priceCtrl.dispose();
    _quantityCtrl.dispose();
    super.dispose();
  }
}

class UnitInfo {
  final String name;
  final double factor;

  const UnitInfo({required this.name, required this.factor});
}
