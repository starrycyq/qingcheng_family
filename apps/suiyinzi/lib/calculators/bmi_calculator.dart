import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:design/design.dart';

/// BMI健康计算器 - 框架版本
class BmiCalculator extends StatefulWidget {
  const BmiCalculator({super.key});

  @override
  State<BmiCalculator> createState() => _BmiCalculatorState();
}

class _BmiCalculatorState extends State<BmiCalculator> {
  final TextEditingController _heightCtrl = TextEditingController();
  final TextEditingController _weightCtrl = TextEditingController();

  double? _bmi;
  String? _category;
  String? _suggestion;
  double? _minWeight;
  double? _maxWeight;

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);

    return SingleChildScrollView(
      padding: QSpacing.pagePadding,
      child: Column(
        children: [
          MaterialTitleCard(
            title: '身高体重',
            leadingIcon: Icons.favorite,
            child: Column(
              children: [
                MaterialTextField(
                  label: '身高(cm)',
                  controller: _heightCtrl,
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
                  label: '体重(kg)',
                  controller: _weightCtrl,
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
          if (_bmi != null)
            MaterialResultCard(
              gradient: theme.gradient,
              child: Column(
                children: [
                  Text(
                    'BMI: ${_bmi!.toStringAsFixed(1)}',
                    style: QTextStyles.titleLarge.copyWith(
                      color: QColors.pureWhite,
                    ),
                  ),
                  const SizedBox(height: QSpacing.sm),
                  Text(
                    _category ?? '',
                    style: QTextStyles.titleMedium.copyWith(
                      color: _getCategoryColor(),
                    ),
                  ),
                  const SizedBox(height: QSpacing.sm),
                  if (_minWeight != null && _maxWeight != null)
                    Text(
                      '标准体重范围: ${_minWeight!.toStringAsFixed(1)}-${_maxWeight!.toStringAsFixed(1)}kg',
                      style: QTextStyles.bodyMedium.copyWith(
                        color: QColors.pureWhite,
                      ),
                    ),
                  const SizedBox(height: QSpacing.sm),
                  if (_suggestion != null)
                    Text(
                      _suggestion!,
                      style: QTextStyles.bodySmall.copyWith(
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
    final height = double.tryParse(_heightCtrl.text);
    final weight = double.tryParse(_weightCtrl.text);

    if (height != null && weight != null && height > 0 && weight > 0) {
      final heightM = height / 100;
      _bmi = weight / (heightM * heightM);

      // 判断BMI范围
      if (_bmi! < 18.5) {
        _category = '偏瘦';
        _suggestion = '建议适当增加营养摄入，加强锻炼';
      } else if (_bmi! < 24) {
        _category = '正常';
        _suggestion = '继续保持良好的生活习惯';
      } else if (_bmi! < 28) {
        _category = '偏胖';
        _suggestion = '建议适当控制饮食，增加运动';
      } else {
        _category = '肥胖';
        _suggestion = '建议咨询医生，制定减重计划';
      }

      // 标准体重范围(BMI 18.5-24)
      _minWeight = 18.5 * heightM * heightM;
      _maxWeight = 24 * heightM * heightM;

      setState(() {});
    }
  }

  Color _getCategoryColor() {
    if (_bmi == null) return QColors.pureWhite;
    if (_bmi! < 18.5 || _bmi! >= 28) return QColors.warning;
    if (_bmi! < 24) return QColors.success;
    return QColors.warning;
  }

  @override
  void dispose() {
    _heightCtrl.dispose();
    _weightCtrl.dispose();
    super.dispose();
  }
}
