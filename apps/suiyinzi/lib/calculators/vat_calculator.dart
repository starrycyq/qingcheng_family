import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:design/design.dart';

/// 增值税计算器
///
/// 功能特性:
/// - 税率选择(13%/9%/6%/3%+自定义)
/// - 含税价→不含税价
/// - 不含税价→含税价
/// - 税额精确计算
/// - 批量计算
class VatCalculator extends StatefulWidget {
  const VatCalculator({super.key});

  @override
  State<VatCalculator> createState() => _VatCalculatorState();
}

class _VatCalculatorState extends State<VatCalculator> {
  String _calculationMode = 'toExcluded'; // toExcluded/toIncluded
  final TextEditingController _priceCtrl = TextEditingController();
  double _taxRate = 13;
  final TextEditingController _customRateCtrl = TextEditingController();
  bool _useCustomRate = false;

  double? _taxAmount;
  double? _resultPrice;
  double? _originalPrice;

  void _calculate() {
    final price = double.tryParse(_priceCtrl.text);
    if (price == null || price <= 0) return;

    final rate = _useCustomRate
        ? (double.tryParse(_customRateCtrl.text) ?? 13)
        : _taxRate;

    if (_calculationMode == 'toExcluded') {
      // 含税价 → 不含税价
      _originalPrice = price;
      _resultPrice = price / (1 + rate / 100);
      _taxAmount = price - _resultPrice!;
    } else {
      // 不含税价 → 含税价
      _originalPrice = price;
      _resultPrice = price * (1 + rate / 100);
      _taxAmount = _resultPrice! - price;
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
          // 换算方向
          MaterialTitleCard(
            title: '换算方向',
            leadingIcon: Icons.swap_horiz,
            child: MaterialSegmentedButton(
              selectedIndex: _calculationMode == 'toExcluded' ? 0 : 1,
              onSelectionChanged: (index) {
                setState(() {
                  _calculationMode = index == 0 ? 'toExcluded' : 'toIncluded';
                });
                _calculate();
              },
              options: const [
                SegmentOption(label: '含税→不含税'),
                SegmentOption(label: '不含税→含税'),
              ],
            ),
          ),

          const SizedBox(height: QSpacing.md),

          // 税率选择
          MaterialTitleCard(
            title: '税率选择',
            leadingIcon: Icons.percent,
            child: Column(
              children: [
                GridView.count(
                  shrinkWrap: true,
                  crossAxisCount: 2,
                  childAspectRatio: 2.5,
                  mainAxisSpacing: QSpacing.sm,
                  crossAxisSpacing: QSpacing.sm,
                  children: [
                    _buildTaxRateCard('13%', 13, '一般纳税人', theme),
                    _buildTaxRateCard('9%', 9, '交通运输', theme),
                    _buildTaxRateCard('6%', 6, '服务业', theme),
                    _buildTaxRateCard('3%', 3, '小规模', theme),
                  ],
                ),
                const SizedBox(height: QSpacing.sm),
                Row(
                  children: [
                    Checkbox(
                      value: _useCustomRate,
                      onChanged: (v) {
                        setState(() => _useCustomRate = v ?? false);
                        _calculate();
                      },
                    ),
                    Expanded(
                      child: MaterialTextField(
                        label: '自定义税率',
                        controller: _customRateCtrl,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                        ],
                        suffix: const Text('%'),
                        onChanged: (_) => _calculate(),
                        enabled: _useCustomRate,
                        borderRadius: 12,
                        noBorder: true,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: QSpacing.md),

          // 价格输入
          MaterialTitleCard(
            title: _calculationMode == 'toExcluded' ? '含税价' : '不含税价',
            leadingIcon: Icons.attach_money,
            child: MaterialTextField(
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
          ),

          const SizedBox(height: QSpacing.lg),

          // 结果
          if (_resultPrice != null)
            MaterialResultCard(
              gradient: theme.gradient,
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _buildResultItem(
                          icon: Icons.attach_money,
                          label: _calculationMode == 'toExcluded'
                              ? '不含税价'
                              : '含税价',
                          value: '¥${_resultPrice!.toStringAsFixed(2)}',
                          color: QColors.success,
                        ),
                      ),
                      const SizedBox(width: QSpacing.sm),
                      Expanded(
                        child: _buildResultItem(
                          icon: Icons.receipt,
                          label: '税额',
                          value: '¥${_taxAmount!.toStringAsFixed(2)}',
                          color: QColors.warning,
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
                    child: Text(
                      '税率: ${(_useCustomRate ? double.tryParse(_customRateCtrl.text) ?? 13 : _taxRate).toStringAsFixed(1)}%',
                      style: QTextStyles.labelMedium.copyWith(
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
    );
  }

  Widget _buildTaxRateCard(
    String label,
    double rate,
    String desc,
    QThemeData theme,
  ) {
    final isSelected = !_useCustomRate && _taxRate == rate;

    return MaterialCard(
      onTap: () {
        setState(() {
          _useCustomRate = false;
          _taxRate = rate;
        });
        _calculate();
      },
      backgroundColor: isSelected
          ? theme.primaryColor.withOpacity(0.15)
          : theme.cardColor,
      borderRadius: 12,
      elevationLevel: isSelected
          ? ElevationLevel.level8
          : ElevationLevel.level2,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: QTextStyles.titleMedium.copyWith(
              color: isSelected ? theme.primaryColor : theme.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            desc,
            style: QTextStyles.labelSmall.copyWith(color: theme.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildResultItem({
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

  @override
  void dispose() {
    _priceCtrl.dispose();
    _customRateCtrl.dispose();
    super.dispose();
  }
}
