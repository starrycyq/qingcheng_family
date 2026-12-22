import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import '../state/work_state.dart';

/// 薪资配置页面 - 暖金棕品牌色，对齐设计稿
class SalaryScreen extends StatefulWidget {
  const SalaryScreen({super.key});
  @override
  State<SalaryScreen> createState() => _SalaryScreenState();
}

class _SalaryScreenState extends State<SalaryScreen> {
  // ---- 与 WorkState 绑定的输入控制器 ----
  final _hourlyCtrl = TextEditingController();
  final _dailyCtrl = TextEditingController();
  final _monthlyCtrl = TextEditingController();
  final _fixedRateCtrl = TextEditingController();
  final _thresholdCtrl = TextEditingController();
  final _rateAboveCtrl = TextEditingController();
  final _rateBelowCtrl = TextEditingController();
  final _baseSalaryCtrl = TextEditingController();

  // ---- 预估参数（本地状态，WorkState API 未提供，仅用于本页薪资预估）----
  final _hoursPerDayCtrl = TextEditingController(text: '8');
  final _daysPerWeekCtrl = TextEditingController(text: '5');
  final _daysPerMonthCtrl = TextEditingController(text: '21.75');

  // 跟踪上次加载的模式，避免每次 build 都重置文本框
  SalaryMode? _lastLoadedMode;

  static const double _weeksPerMonth = 4.345;

  /// 金额转字符串：整数去掉小数点，便于编辑
  String _moneyStr(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toString();

  void _loadSettings(SalarySettings s) {
    _hourlyCtrl.text = _moneyStr(s.hourlyRate);
    _dailyCtrl.text = _moneyStr(s.dailyRate);
    _monthlyCtrl.text = _moneyStr(s.monthlyRate);
    _fixedRateCtrl.text = _moneyStr(s.fixedRate);
    _thresholdCtrl.text = s.threshold.toString();
    _rateAboveCtrl.text = _moneyStr(s.rateAbove);
    _rateBelowCtrl.text = _moneyStr(s.rateBelow);
    _baseSalaryCtrl.text = _moneyStr(s.baseSalary);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // 仅在模式切换时重新加载设置，避免每秒重置文本框
    final state = context.read<WorkState>();
    if (_lastLoadedMode != state.salaryMode) {
      _lastLoadedMode = state.salaryMode;
      _loadSettings(state.currentSettings);
    }
  }

  @override
  void dispose() {
    _hourlyCtrl.dispose();
    _dailyCtrl.dispose();
    _monthlyCtrl.dispose();
    _fixedRateCtrl.dispose();
    _thresholdCtrl.dispose();
    _rateAboveCtrl.dispose();
    _rateBelowCtrl.dispose();
    _baseSalaryCtrl.dispose();
    _hoursPerDayCtrl.dispose();
    _daysPerWeekCtrl.dispose();
    _daysPerMonthCtrl.dispose();
    super.dispose();
  }

  // ==================== 数值解析 / 预估 ====================

  double _parse(TextEditingController c, double fallback) =>
      double.tryParse(c.text) ?? fallback;

  double get _hoursPerDay => _parse(_hoursPerDayCtrl, 8);
  double get _daysPerWeek => _parse(_daysPerWeekCtrl, 5);
  double get _daysPerMonth => _parse(_daysPerMonthCtrl, 21.75);

  ({double daily, double monthly, double yearly}) _estimate(WorkState state) {
    final s = state.currentSettings;
    switch (state.salaryMode) {
      case SalaryMode.hourly:
        final rate = _parse(_hourlyCtrl, s.hourlyRate);
        final daily = rate * _hoursPerDay;
        final monthly = daily * _daysPerWeek * _weeksPerMonth;
        return (daily: daily, monthly: monthly, yearly: monthly * 12);
      case SalaryMode.daily:
        final rate = _parse(_dailyCtrl, s.dailyRate);
        final daily = rate;
        final monthly = rate * _daysPerWeek * _weeksPerMonth;
        return (daily: daily, monthly: monthly, yearly: monthly * 12);
      case SalaryMode.monthly:
        final rate = _parse(_monthlyCtrl, s.monthlyRate);
        final monthly = rate;
        final daily = rate / _daysPerMonth;
        return (daily: daily, monthly: monthly, yearly: monthly * 12);
      case SalaryMode.hourlyWorker:
        // 阶梯模式预估采用低费率（保守估计）
        final rate = s.hourlyWorkerType == HourlyWorkerType.fixed
            ? _parse(_fixedRateCtrl, s.fixedRate)
            : _parse(_rateBelowCtrl, s.rateBelow);
        final daily = rate * _hoursPerDay;
        final monthly = daily * _daysPerWeek * _weeksPerMonth;
        return (daily: daily, monthly: monthly, yearly: monthly * 12);
      case SalaryMode.equalPay:
        final base = _parse(_baseSalaryCtrl, s.baseSalary);
        final monthly = base;
        final daily = base / _daysPerMonth;
        return (daily: daily, monthly: monthly, yearly: monthly * 12);
      case SalaryMode.total:
        return (daily: 0, monthly: 0, yearly: 0);
    }
  }

  // ==================== 工具 ====================

  String _weekDay(DateTime d) {
    const days = ['周一', '周二', '周三', '周四', '周五', '周六', '周日'];
    return days[d.weekday - 1];
  }

  IconData _modeIcon(SalaryMode mode) => switch (mode) {
        SalaryMode.hourly => Icons.schedule_rounded,
        SalaryMode.daily => Icons.today_rounded,
        SalaryMode.monthly => Icons.calendar_month_rounded,
        SalaryMode.hourlyWorker => Icons.engineering_rounded,
        SalaryMode.equalPay => Icons.balance_rounded,
        SalaryMode.total => Icons.summarize_rounded,
      };

  // ==================== Build ====================

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final state = context.watch<WorkState>();
    final now = state.currentTime;
    final mode = state.salaryMode;

    return Scaffold(
      backgroundColor: QColors.warmBackground,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildHeader(now),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                children: [
                  _buildModeSelector(state),
                  const SizedBox(height: 16),
                  if (mode == SalaryMode.total)
                    _buildTotalInfoCard(theme)
                  else ...[
                    _buildConfigCard(state, mode, theme),
                    const SizedBox(height: 16),
                    _buildPreviewCard(state, theme),
                    const SizedBox(height: 20),
                    _buildSaveButton(state, theme),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==================== App Header（与打卡页一致）====================

  Widget _buildHeader(DateTime now) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: const BoxDecoration(
        color: QColors.warmBackground,
        border: Border(
          bottom: BorderSide(color: QColors.warmDivider, width: 1),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                Text(
                  '${now.month}月${now.day}日',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: QColors.warmForeground,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  _weekDay(now),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: QColors.warmMutedForeground,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '打工计时',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: QColors.warmForeground,
              letterSpacing: -0.01 * 16,
            ),
          ),
          const Expanded(child: SizedBox(width: 48)),
          GestureDetector(
            onTap: () {},
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: QColors.warmCard,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: QColors.warmBorder),
              ),
              child: Icon(
                Icons.settings_rounded,
                size: 16,
                color: QColors.warmMutedForeground,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==================== 薪资模式选择器 ====================

  Widget _buildModeSelector(WorkState state) {
    final modes = SalaryMode.values;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (int i = 0; i < modes.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            _buildModeTab(modes[i], state.salaryMode == modes[i], state),
          ],
        ],
      ),
    );
  }

  Widget _buildModeTab(SalaryMode mode, bool isSelected, WorkState state) {
    final modeColor = mode.color;
    return GestureDetector(
      onTap: () => state.setSalaryMode(mode),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? QColors.warmCard : QColors.warmMuted,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? QColors.warmBorder : Colors.transparent,
          ),
          boxShadow: isSelected
              ? const [
                  BoxShadow(
                    color: Color(0x0A1F1A15),
                    blurRadius: 2,
                    offset: Offset(0, 1),
                  ),
                ]
              : const <BoxShadow>[],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: modeColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  mode.label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected
                        ? QColors.warmBronze
                        : QColors.warmMutedForeground,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            // 底部圆点指示器（选中态）
            Container(
              width: 4,
              height: 4,
              decoration: BoxDecoration(
                color: isSelected ? QColors.warmBronze : Colors.transparent,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==================== 当前模式配置表单 ====================

  Widget _buildConfigCard(WorkState state, SalaryMode mode, QThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: QColors.warmCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: QColors.warmBorder),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A1F1A15),
            blurRadius: 2,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: mode.color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(_modeIcon(mode), size: 16, color: mode.color),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${mode.label}设置',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: QColors.warmForeground,
                      ),
                    ),
                    Text(
                      mode.description,
                      style: TextStyle(
                        fontSize: 12,
                        color: QColors.warmSubtleForeground,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(height: 1, color: QColors.warmDivider),
          const SizedBox(height: 16),
          ..._buildFields(state, mode),
        ],
      ),
    );
  }

  List<Widget> _buildFields(WorkState state, SalaryMode mode) {
    final s = state.currentSettings;
    switch (mode) {
      case SalaryMode.hourly:
        return [
          _buildLabeledField(
            label: '时薪金额',
            controller: _hourlyCtrl,
            prefix: '¥ ',
            large: true,
            hint: '25.00',
            onChanged: (v) {
              s.hourlyRate = double.tryParse(v) ?? s.hourlyRate;
              setState(() {});
            },
          ),
          const SizedBox(height: 10),
          _buildCaption('按每小时费率计算，适合兼职或弹性工作。'),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildLabeledField(
                  label: '每日工作时长',
                  controller: _hoursPerDayCtrl,
                  suffix: '小时',
                  onChanged: (v) => setState(() {}),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildLabeledField(
                  label: '每周工作天数',
                  controller: _daysPerWeekCtrl,
                  suffix: '天',
                  onChanged: (v) => setState(() {}),
                ),
              ),
            ],
          ),
        ];

      case SalaryMode.daily:
        return [
          _buildLabeledField(
            label: '日薪金额',
            controller: _dailyCtrl,
            prefix: '¥ ',
            large: true,
            hint: '200.00',
            onChanged: (v) {
              s.dailyRate = double.tryParse(v) ?? s.dailyRate;
              setState(() {});
            },
          ),
          const SizedBox(height: 10),
          _buildCaption('按工作日计薪，每日固定金额。'),
          const SizedBox(height: 16),
          _buildLabeledField(
            label: '每日工作时长',
            controller: _hoursPerDayCtrl,
            suffix: '小时',
            onChanged: (v) => setState(() {}),
          ),
        ];

      case SalaryMode.monthly:
        return [
          _buildLabeledField(
            label: '月薪金额',
            controller: _monthlyCtrl,
            prefix: '¥ ',
            large: true,
            hint: '8000.00',
            onChanged: (v) {
              s.monthlyRate = double.tryParse(v) ?? s.monthlyRate;
              setState(() {});
            },
          ),
          const SizedBox(height: 10),
          _buildCaption('按月固定薪资，按工作天数折算日薪。'),
          const SizedBox(height: 16),
          _buildLabeledField(
            label: '每月工作天数',
            controller: _daysPerMonthCtrl,
            suffix: '天',
            onChanged: (v) => setState(() {}),
          ),
        ];

      case SalaryMode.hourlyWorker:
        return [
          Text(
            '计薪类型',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: QColors.warmMutedForeground,
            ),
          ),
          const SizedBox(height: 6),
          _buildTypeToggle(state),
          const SizedBox(height: 16),
          if (s.hourlyWorkerType == HourlyWorkerType.fixed) ...[
            _buildLabeledField(
              label: '固定时薪',
              controller: _fixedRateCtrl,
              prefix: '¥ ',
              hint: '18.00',
              onChanged: (v) {
                s.fixedRate = double.tryParse(v) ?? s.fixedRate;
                setState(() {});
              },
            ),
            const SizedBox(height: 10),
            _buildCaption('无论工时多少，统一按此费率计薪。'),
          ] else ...[
            _buildLabeledField(
              label: '月度工时阈值',
              controller: _thresholdCtrl,
              suffix: '小时',
              hint: '70',
              keyboardType: TextInputType.number,
              onChanged: (v) {
                s.threshold = int.tryParse(v) ?? s.threshold;
                setState(() {});
              },
            ),
            const SizedBox(height: 10),
            _buildCaption('月度工时达到阈值以上适用高费率，以下适用低费率。'),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildLabeledField(
                    label: '阈值以上',
                    controller: _rateAboveCtrl,
                    prefix: '¥ ',
                    hint: '19.00',
                    onChanged: (v) {
                      s.rateAbove = double.tryParse(v) ?? s.rateAbove;
                      setState(() {});
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildLabeledField(
                    label: '阈值以下',
                    controller: _rateBelowCtrl,
                    prefix: '¥ ',
                    hint: '18.00',
                    onChanged: (v) {
                      s.rateBelow = double.tryParse(v) ?? s.rateBelow;
                      setState(() {});
                    },
                  ),
                ),
              ],
            ),
          ],
        ];

      case SalaryMode.equalPay:
        return [
          _buildLabeledField(
            label: '底薪金额',
            controller: _baseSalaryCtrl,
            prefix: '¥ ',
            large: true,
            hint: '2500.00',
            onChanged: (v) {
              s.baseSalary = double.tryParse(v) ?? s.baseSalary;
              setState(() {});
            },
          ),
          const SizedBox(height: 10),
          _buildCaption('按月底薪计薪，按工作天数折算日薪。'),
          const SizedBox(height: 16),
          _buildLabeledField(
            label: '每月工作天数',
            controller: _daysPerMonthCtrl,
            suffix: '天',
            onChanged: (v) => setState(() {}),
          ),
        ];

      case SalaryMode.total:
        return [];
    }
  }

  Widget _buildCaption(String text) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 12,
        color: QColors.warmSubtleForeground,
        height: 1.4,
      ),
    );
  }

  Widget _buildLabeledField({
    required String label,
    required TextEditingController controller,
    String? hint,
    String? prefix,
    String? suffix,
    bool large = false,
    TextInputType keyboardType =
        const TextInputType.numberWithOptions(decimal: true),
    ValueChanged<String>? onChanged,
  }) {
    final fontSize = large ? 28.0 : 15.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: QColors.warmMutedForeground,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          onChanged: onChanged,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: large ? FontWeight.w800 : FontWeight.w600,
            color: QColors.warmForeground,
            letterSpacing: -0.01 * fontSize,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
          decoration: InputDecoration(
            prefixText: prefix,
            suffixText: suffix,
            hintText: hint,
            hintStyle: TextStyle(
              fontSize: fontSize,
              color: QColors.warmSubtleForeground,
              fontWeight: FontWeight.w500,
            ),
            filled: true,
            fillColor: QColors.warmBackground,
            isDense: true,
            contentPadding: EdgeInsets.symmetric(
              horizontal: 12,
              vertical: large ? 14 : 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(large ? 12 : 8),
              borderSide: const BorderSide(color: QColors.warmBorder),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(large ? 12 : 8),
              borderSide: const BorderSide(color: QColors.warmBorder),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(large ? 12 : 8),
              borderSide:
                  const BorderSide(color: QColors.warmBronze, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }

  /// 小时工计薪类型切换（固定 / 阶梯）
  Widget _buildTypeToggle(WorkState state) {
    final s = state.currentSettings;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: QColors.warmMuted,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildTypeSegment(
              HourlyWorkerType.fixed.label,
              s.hourlyWorkerType == HourlyWorkerType.fixed,
              () => setState(() {
                s.hourlyWorkerType = HourlyWorkerType.fixed;
              }),
            ),
          ),
          Expanded(
            child: _buildTypeSegment(
              HourlyWorkerType.tiered.label,
              s.hourlyWorkerType == HourlyWorkerType.tiered,
              () => setState(() {
                s.hourlyWorkerType = HourlyWorkerType.tiered;
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTypeSegment(String label, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: selected ? QColors.warmCard : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color:
                selected ? QColors.warmBronze : QColors.warmMutedForeground,
          ),
        ),
      ),
    );
  }

  // ==================== 薪资预览卡片 ====================

  Widget _buildPreviewCard(WorkState state, QThemeData theme) {
    final est = _estimate(state);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: QColors.warmCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: QColors.warmBorder),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A1F1A15),
            blurRadius: 2,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.insights_rounded,
                size: 14,
                color: QColors.warmSubtleForeground,
              ),
              const SizedBox(width: 6),
              Text(
                '薪资预估',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: QColors.warmSubtleForeground,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '预计日薪',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: QColors.warmMutedForeground,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '¥${est.daily.toStringAsFixed(2)}',
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w800,
              color: QColors.warmBronze,
              letterSpacing: -0.01 * 32,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 12),
          Container(height: 1, color: QColors.warmDivider),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: _buildPreviewItem(
                    '月薪估算',
                    '¥${est.monthly.toStringAsFixed(0)}',
                  ),
                ),
              ),
              Container(width: 1, height: 40, color: QColors.warmDivider),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 12),
                  child: _buildPreviewItem(
                    '年薪估算',
                    '¥${est.yearly.toStringAsFixed(0)}',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '预估基于当前配置与工作时长参数',
            style: TextStyle(
              fontSize: 11,
              color: QColors.warmSubtleForeground,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreviewItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: QColors.warmSubtleForeground,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: QColors.warmForeground,
            letterSpacing: -0.01 * 15,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }

  // ==================== 保存按钮 ====================

  Widget _buildSaveButton(WorkState state, QThemeData theme) {
    return GestureDetector(
      onTap: () {
        final s = state.currentSettings;
        // 同步控制器文本到设置对象后保存
        s.hourlyRate = double.tryParse(_hourlyCtrl.text) ?? s.hourlyRate;
        s.dailyRate = double.tryParse(_dailyCtrl.text) ?? s.dailyRate;
        s.monthlyRate = double.tryParse(_monthlyCtrl.text) ?? s.monthlyRate;
        s.fixedRate = double.tryParse(_fixedRateCtrl.text) ?? s.fixedRate;
        s.threshold = int.tryParse(_thresholdCtrl.text) ?? s.threshold;
        s.rateAbove = double.tryParse(_rateAboveCtrl.text) ?? s.rateAbove;
        s.rateBelow = double.tryParse(_rateBelowCtrl.text) ?? s.rateBelow;
        s.baseSalary = double.tryParse(_baseSalaryCtrl.text) ?? s.baseSalary;
        state.saveCurrentSettings(s);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('设置已保存'),
            backgroundColor: QColors.success,
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: theme.borderRadius),
            duration: const Duration(seconds: 1),
          ),
        );
      },
      child: Container(
        width: double.infinity,
        height: 52,
        decoration: BoxDecoration(
          color: QColors.warmBronze,
          borderRadius: BorderRadius.circular(12),
          boxShadow: const [
            BoxShadow(
              color: Color(0x1E000000),
              blurRadius: 24,
              offset: Offset(0, 8),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Text(
          '保存设置',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: QColors.pureWhite,
          ),
        ),
      ),
    );
  }

  // ==================== 总计模式占位 ====================

  Widget _buildTotalInfoCard(QThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: QColors.warmCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: QColors.warmBorder),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A1F1A15),
            blurRadius: 2,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: QColors.warmMuted,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.summarize_rounded,
              size: 24,
              color: QColors.warmSubtleForeground,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '总计模式',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: QColors.warmForeground,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '总计模式为只读汇总视图，用于查看所有薪资模式的累计记录。\n请切换到具体薪资模式进行配置。',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: QColors.warmMutedForeground,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
