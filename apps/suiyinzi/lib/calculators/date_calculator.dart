import 'package:flutter/material.dart' hide MaterialButton;
import 'package:design/design.dart';

/// 日期计算器 - 框架版本
class DateCalculator extends StatefulWidget {
  const DateCalculator({super.key});

  @override
  State<DateCalculator> createState() => _DateCalculatorState();
}

class _DateCalculatorState extends State<DateCalculator> {
  DateTime? _startDate = DateTime.now();
  DateTime? _endDate = DateTime.now().add(const Duration(days: 30));
  String _mode = 'interval'; // interval/add/workday/age

  int? _days;
  int? _workdays;

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);

    return SingleChildScrollView(
      padding: QSpacing.pagePadding,
      child: Column(
        children: [
          MaterialTitleCard(
            title: '计算类型',
            leadingIcon: Icons.calendar_today,
            child: MaterialSegmentedButton(
              selectedIndex: _mode == 'interval'
                  ? 0
                  : _mode == 'add'
                  ? 1
                  : _mode == 'workday'
                  ? 2
                  : 3,
              onSelectionChanged: (index) {
                setState(() {
                  _mode = index == 0
                      ? 'interval'
                      : index == 1
                      ? 'add'
                      : index == 2
                      ? 'workday'
                      : 'age';
                });
              },
              options: const [
                SegmentOption(label: '日期间隔'),
                SegmentOption(label: '日期加减'),
                SegmentOption(label: '工作日'),
                SegmentOption(label: '年龄计算'),
              ],
            ),
          ),
          const SizedBox(height: QSpacing.md),
          MaterialTitleCard(
            title: '选择日期',
            leadingIcon: Icons.edit_calendar,
            child: Column(
              children: [
                MaterialButton(
                  label: _startDate != null
                      ? '起始: ${_startDate!.year}-${_startDate!.month}-${_startDate!.day}'
                      : '选择起始日期',
                  icon: Icons.calendar_today,
                  type: ButtonType.secondary,
                  onPressed: () async {
                    final selected = await showDatePicker(
                      context: context,
                      initialDate: _startDate ?? DateTime.now(),
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2100),
                    );
                    if (selected != null) {
                      setState(() => _startDate = selected);
                      _calculate();
                    }
                  },
                ),
                const SizedBox(height: QSpacing.sm),
                MaterialButton(
                  label: _endDate != null
                      ? '结束: ${_endDate!.year}-${_endDate!.month}-${_endDate!.day}'
                      : '选择结束日期',
                  icon: Icons.calendar_today,
                  type: ButtonType.secondary,
                  onPressed: () async {
                    final selected = await showDatePicker(
                      context: context,
                      initialDate: _endDate ?? DateTime.now(),
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2100),
                    );
                    if (selected != null) {
                      setState(() => _endDate = selected);
                      _calculate();
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: QSpacing.lg),
          if (_days != null)
            MaterialResultCard(
              gradient: theme.gradient,
              child: Column(
                children: [
                  Text(
                    '间隔天数: $_days天',
                    style: QTextStyles.titleMedium.copyWith(
                      color: QColors.pureWhite,
                    ),
                  ),
                  if (_workdays != null)
                    Text(
                      '工作日: $_workdays天',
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
    if (_startDate == null || _endDate == null) return;

    _days = _endDate!.difference(_startDate!).inDays;

    if (_mode == 'workday') {
      // 计算工作日(简化版)
      _workdays = 0;
      for (var i = 0; i < _days!; i++) {
        final day = _startDate!.add(Duration(days: i));
        if (day.weekday != DateTime.saturday &&
            day.weekday != DateTime.sunday) {
          _workdays = _workdays! + 1;
        }
      }
    }

    setState(() {});
  }
}
