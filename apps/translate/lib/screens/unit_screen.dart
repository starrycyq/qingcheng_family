import 'package:flutter/material.dart';
import 'package:design/design.dart';

/// 单位数据
class _UnitItem {
  final String name;
  final String symbol;
  final double Function(double) toBase;
  final double Function(double) fromBase;

  const _UnitItem({
    required this.name,
    required this.symbol,
    required this.toBase,
    required this.fromBase,
  });
}

/// 分类数据
class _UnitCategory {
  final String name;
  final IconData icon;
  final List<_UnitItem> units;

  const _UnitCategory({
    required this.name,
    required this.icon,
    required this.units,
  });
}

/// 单位转换页面
class UnitScreen extends StatefulWidget {
  const UnitScreen({super.key});

  @override
  State<UnitScreen> createState() => _UnitScreenState();
}

class _UnitScreenState extends State<UnitScreen> {
  static const _accentColor = Color(0xFF4CAF50);

  final _inputController = TextEditingController();

  final List<_UnitCategory> _categories = const [
    _UnitCategory(name: '温度', icon: Icons.thermostat, units: [
      _UnitItem(name: '摄氏', symbol: '°C', toBase: _id, fromBase: _id),
      _UnitItem(
        name: '华氏',
        symbol: '°F',
        toBase: _fToC,
        fromBase: _cToF,
      ),
      _UnitItem(
        name: '开尔文',
        symbol: 'K',
        toBase: _kToC,
        fromBase: _cToK,
      ),
    ]),
    _UnitCategory(name: '长度', icon: Icons.straighten, units: [
      _UnitItem(name: '毫米', symbol: 'mm', toBase: _mmToM, fromBase: _mToMm),
      _UnitItem(name: '厘米', symbol: 'cm', toBase: _cmToM, fromBase: _mToCm),
      _UnitItem(name: '寸', symbol: '寸', toBase: _cunToM, fromBase: _mToCun),
      _UnitItem(name: '英寸', symbol: 'in', toBase: _inToM, fromBase: _mToIn),
      _UnitItem(name: '尺', symbol: '尺', toBase: _chiToM, fromBase: _mToChi),
      _UnitItem(name: '米', symbol: 'm', toBase: _id, fromBase: _id),
      _UnitItem(
        name: '丈',
        symbol: '丈',
        toBase: _zhangToM,
        fromBase: _mToZhang,
      ),
      _UnitItem(name: '英尺', symbol: 'ft', toBase: _ftToM, fromBase: _mToFt),
      _UnitItem(name: '码', symbol: 'yd', toBase: _ydToM, fromBase: _mToYd),
      _UnitItem(name: '里', symbol: '里', toBase: _liToM, fromBase: _mToLi),
      _UnitItem(name: '公里', symbol: 'km', toBase: _kmToM, fromBase: _mToKm),
      _UnitItem(name: '英里', symbol: 'mi', toBase: _miToM, fromBase: _mToMi),
      _UnitItem(
        name: '海里',
        symbol: 'nmi',
        toBase: _nmiToM,
        fromBase: _mToNmi,
      ),
      _UnitItem(name: '微米', symbol: 'μm', toBase: _umToM, fromBase: _mToUm),
    ]),
    _UnitCategory(name: '重量', icon: Icons.balance_outlined, units: [
      _UnitItem(name: '毫克', symbol: 'mg', toBase: _mgToKg, fromBase: _kgToMg),
      _UnitItem(
        name: '钱',
        symbol: '钱',
        toBase: _qianToKg,
        fromBase: _kgToQian,
      ),
      _UnitItem(name: '克', symbol: 'g', toBase: _gToKg, fromBase: _kgToG),
      _UnitItem(
        name: '两',
        symbol: '两',
        toBase: _liangToKg,
        fromBase: _kgToLiang,
      ),
      _UnitItem(name: '盎司', symbol: 'oz', toBase: _ozToKg, fromBase: _kgToOz),
      _UnitItem(name: '斤', symbol: '斤', toBase: _jinToKg, fromBase: _kgToJin),
      _UnitItem(name: '千克', symbol: 'kg', toBase: _id, fromBase: _id),
      _UnitItem(name: '磅', symbol: 'lb', toBase: _lbToKg, fromBase: _kgToLb),
      _UnitItem(name: '吨', symbol: 't', toBase: _tToKg, fromBase: _kgToT),
      _UnitItem(name: '克拉', symbol: 'ct', toBase: _ctToKg, fromBase: _kgToCt),
    ]),
    _UnitCategory(name: '面积', icon: Icons.crop_square, units: [
      _UnitItem(
        name: '平方厘米',
        symbol: 'cm²',
        toBase: _cm2ToM2,
        fromBase: _m2ToCm2,
      ),
      _UnitItem(
        name: '平方英寸',
        symbol: 'in²',
        toBase: _in2ToM2,
        fromBase: _m2ToIn2,
      ),
      _UnitItem(
        name: '分',
        symbol: '分',
        toBase: _fenToM2,
        fromBase: _m2ToFen,
      ),
      _UnitItem(name: '平方米', symbol: 'm²', toBase: _id, fromBase: _id),
      _UnitItem(
        name: '平方英尺',
        symbol: 'ft²',
        toBase: _ft2ToM2,
        fromBase: _m2ToFt2,
      ),
      _UnitItem(name: '亩', symbol: '亩', toBase: _muToM2, fromBase: _m2ToMu),
      _UnitItem(name: '公顷', symbol: 'ha', toBase: _haToM2, fromBase: _m2ToHa),
      _UnitItem(
        name: '英亩',
        symbol: 'ac',
        toBase: _acToM2,
        fromBase: _m2ToAc,
      ),
      _UnitItem(
        name: '平方公里',
        symbol: 'km²',
        toBase: _km2ToM2,
        fromBase: _m2ToKm2,
      ),
    ]),
    _UnitCategory(name: '体积', icon: Icons.water_drop, units: [
      _UnitItem(
        name: '毫升',
        symbol: 'mL',
        toBase: _mLToM3,
        fromBase: _m3ToML,
      ),
      _UnitItem(
        name: '液盎司',
        symbol: 'fl oz',
        toBase: _flozToM3,
        fromBase: _m3ToFloz,
      ),
      _UnitItem(
        name: '立方厘米',
        symbol: 'cm³',
        toBase: _cm3ToM3,
        fromBase: _m3ToCm3,
      ),
      _UnitItem(
        name: '品脱',
        symbol: 'pt',
        toBase: _ptToM3,
        fromBase: _m3ToPt,
      ),
      _UnitItem(name: '升', symbol: 'L', toBase: _LToM3, fromBase: _m3ToL),
      _UnitItem(
        name: '夸脱',
        symbol: 'qt',
        toBase: _qtToM3,
        fromBase: _m3ToQt,
      ),
      _UnitItem(
        name: '加仑(美)',
        symbol: 'gal',
        toBase: _galToM3,
        fromBase: _m3ToGal,
      ),
      _UnitItem(name: '立方米', symbol: 'm³', toBase: _id, fromBase: _id),
    ]),
    _UnitCategory(name: '时间', icon: Icons.timer, units: [
      _UnitItem(
        name: '微秒',
        symbol: 'μs',
        toBase: _usToS,
        fromBase: _sToUs,
      ),
      _UnitItem(
        name: '毫秒',
        symbol: 'ms',
        toBase: _msToS,
        fromBase: _sToMs,
      ),
      _UnitItem(name: '秒', symbol: 's', toBase: _id, fromBase: _id),
      _UnitItem(
        name: '分钟',
        symbol: 'min',
        toBase: _minToS,
        fromBase: _sToMin,
      ),
      _UnitItem(name: '小时', symbol: 'h', toBase: _hToS, fromBase: _sToH),
      _UnitItem(name: '天', symbol: '天', toBase: _dToS, fromBase: _sToD),
      _UnitItem(name: '周', symbol: '周', toBase: _wToS, fromBase: _sToW),
      _UnitItem(name: '月', symbol: '月', toBase: _moToS, fromBase: _sToMo),
      _UnitItem(name: '年', symbol: '年', toBase: _yToS, fromBase: _sToY),
    ]),
    _UnitCategory(name: '速度', icon: Icons.speed, units: [
      _UnitItem(name: '米/秒', symbol: 'm/s', toBase: _id, fromBase: _id),
      _UnitItem(
        name: '公里/时',
        symbol: 'km/h',
        toBase: _kmhToMs,
        fromBase: _msToKmh,
      ),
      _UnitItem(name: '节', symbol: 'kn', toBase: _knToMs, fromBase: _msToKn),
      _UnitItem(
        name: '英里/时',
        symbol: 'mph',
        toBase: _mphToMs,
        fromBase: _msToMph,
      ),
      _UnitItem(name: '马赫', symbol: 'Ma', toBase: _maToMs, fromBase: _msToMa),
      _UnitItem(name: '光速', symbol: 'c', toBase: _cToMs, fromBase: _msToC),
    ]),
    _UnitCategory(name: '数据', icon: Icons.storage, units: [
      _UnitItem(
        name: '位',
        symbol: 'bit',
        toBase: _bitToB,
        fromBase: _bToBit,
      ),
      _UnitItem(name: '字节', symbol: 'B', toBase: _id, fromBase: _id),
      _UnitItem(name: 'KB', symbol: 'KB', toBase: _kbToB, fromBase: _bToKb),
      _UnitItem(name: 'MB', symbol: 'MB', toBase: _mbToB, fromBase: _bToMb),
      _UnitItem(name: 'GB', symbol: 'GB', toBase: _gbToB, fromBase: _bToGb),
      _UnitItem(name: 'TB', symbol: 'TB', toBase: _tbToB, fromBase: _bToTb),
    ]),
  ];

  _UnitCategory _selectedCategory = _UnitCategory(name: '', icon: Icons.straighten, units: []);
  _UnitItem _selectedUnit = _UnitItem(name: '', symbol: '', toBase: _id, fromBase: _id);

  @override
  void initState() {
    super.initState();
    _selectedCategory = _categories[0];
    _selectedUnit = _categories[0].units[0];
  }

  List<({_UnitItem unit, String value})> _computeResults() {
    final text = _inputController.text.trim();
    if (text.isEmpty) return [];
    final value = double.tryParse(text);
    if (value == null) return [];
    final baseValue = _selectedUnit.toBase(value);
    return _selectedCategory.units.map((unit) {
      final converted = unit.fromBase(baseValue);
      return (unit: unit, value: _formatResult(converted));
    }).toList();
  }

  String _formatResult(double value) {
    if (value == 0.0) return '0';
    if (value.abs() < 0.0001 || value.abs() > 100000000) {
      return value.toStringAsExponential(2);
    }
    String s = value.toStringAsFixed(4);
    s = s.replaceAll(RegExp(r'0+$'), '');
    if (s.endsWith('.')) s = s.substring(0, s.length - 1);
    return s;
  }

  void _showUnitPicker(QThemeData theme) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: theme.textHint.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                '选择单位',
                style: QTextStyles.titleLarge.copyWith(
                  color: theme.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              ..._selectedCategory.units.map((unit) {
                final isSelected = unit == _selectedUnit;
                return GestureDetector(
                  onTap: () {
                    setState(() => _selectedUnit = unit);
                    Navigator.pop(ctx);
                  },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? _accentColor.withValues(alpha: 0.08)
                          : theme.cardColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected
                            ? _accentColor.withValues(alpha: 0.3)
                            : theme.textHint.withValues(alpha: 0.08),
                      ),
                    ),
                    child: Row(
                      children: [
                        Text(
                          unit.name,
                          style: QTextStyles.bodyMedium.copyWith(
                            color: isSelected
                                ? _accentColor
                                : theme.textPrimary,
                            fontWeight:
                                isSelected ? FontWeight.w700 : FontWeight.w400,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '(${unit.symbol})',
                          style: QTextStyles.bodySmall.copyWith(
                            color: theme.textHint,
                          ),
                        ),
                        const Spacer(),
                        if (isSelected)
                          const Icon(
                            Icons.check_circle_rounded,
                            color: _accentColor,
                            size: 20,
                          ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final results = _computeResults();

    return Scaffold(
      backgroundColor: theme.backgroundColor,
      body: CustomScrollView(
        slivers: [
          // 顶部标题栏
          SliverToBoxAdapter(
            child: QAppHeader.gradient(
              icon: Icons.straighten,
              title: '单位转换',
              subtitle: '温度/长度/重量/时间等',
              showBackButton: true,
              iconGradient: const [_accentColor, Color(0xFF81C784)],
              backgroundGradient: [
                _accentColor.withValues(alpha: 0.06),
                theme.backgroundColor,
              ],
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 8)),

          // 描述文字
          SliverToBoxAdapter(
            child: Padding(
              padding: QSpacing.pagePadding.copyWith(top: 0, bottom: 8),
              child: Text(
                '输入数值，一键查看所有换算结果',
                style: QTextStyles.bodyMedium.copyWith(
                  color: theme.textSecondary,
                ),
              ),
            ),
          ),

          // 分类选择
          SliverToBoxAdapter(child: _buildCategorySelector(theme)),

          // 输入区域
          SliverToBoxAdapter(child: _buildInputArea(theme)),

          // 结果列表
          if (results.isNotEmpty)
            SliverToBoxAdapter(child: _buildResultsHeader(theme)),
          if (results.isNotEmpty)
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (ctx, i) => _buildResultCard(results[i], theme),
                childCount: results.length,
              ),
            ),

          const SliverPadding(padding: EdgeInsets.only(bottom: 32)),
        ],
      ),
    );
  }

  Widget _buildCategorySelector(QThemeData theme) {
    return Padding(
      padding: QSpacing.pagePadding.copyWith(top: 0, bottom: 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '选择类别',
            style: QTextStyles.bodyMedium.copyWith(
              color: theme.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _categories.map((cat) {
              final isSelected = cat == _selectedCategory;
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedCategory = cat;
                    _selectedUnit = cat.units[0];
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected ? _accentColor : theme.cardColor,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isSelected
                          ? _accentColor
                          : theme.textHint.withValues(alpha: 0.1),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(cat.icon, size: 16, color: _accentColor),
                      const SizedBox(width: 6),
                      Text(
                        cat.name,
                        style: QTextStyles.labelMedium.copyWith(
                          color: isSelected
                              ? QColors.pureWhite
                              : theme.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildInputArea(QThemeData theme) {
    return Padding(
      padding: QSpacing.pagePadding.copyWith(top: 16, bottom: 0),
      child: Row(
        children: [
          // 数值输入
          Expanded(
            flex: 2,
            child: QTextField(
              label: '数值',
              hint: '输入数值',
              controller: _inputController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
          const SizedBox(width: 12),
          // 单位选择
          Expanded(
            flex: 1,
            child: GestureDetector(
              onTap: () => _showUnitPicker(theme),
              child: _buildUnitSelector(theme),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUnitSelector(QThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '单位',
          style: QTextStyles.labelMedium.copyWith(color: theme.textSecondary),
        ),
        const SizedBox(height: 8),
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: theme.surfaceColor,
            borderRadius: theme.borderRadius,
            border: Border.all(
              color: QColors.mediumGray.withValues(alpha: 0.3),
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Text(
                _selectedUnit.symbol,
                style: QTextStyles.bodyLarge.copyWith(
                  color: theme.textPrimary,
                ),
              ),
              const Spacer(),
              Icon(
                Icons.expand_more_rounded,
                size: 20,
                color: theme.textHint,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildResultsHeader(QThemeData theme) {
    return Padding(
      padding: QSpacing.pagePadding.copyWith(top: 20, bottom: 8),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 18,
            decoration: BoxDecoration(
              color: _accentColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '换算结果',
            style: QTextStyles.titleMedium.copyWith(
              color: theme.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultCard(
    ({_UnitItem unit, String value}) item,
    QThemeData theme,
  ) {
    final isSource = item.unit == _selectedUnit;
    return Padding(
      padding: QSpacing.pagePadding.copyWith(top: 0, bottom: 4),
      child: Container(
        decoration: BoxDecoration(
          color: isSource
              ? _accentColor.withValues(alpha: 0.1)
              : theme.cardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSource
                ? _accentColor.withValues(alpha: 0.25)
                : theme.textHint.withValues(alpha: 0.08),
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.unit.name,
                  style: QTextStyles.bodyLarge.copyWith(
                    color: isSource ? _accentColor : theme.textPrimary,
                    fontWeight: isSource ? FontWeight.w700 : FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.unit.symbol,
                  style: QTextStyles.bodySmall.copyWith(
                    color: theme.textHint,
                  ),
                ),
              ],
            ),
            const Spacer(),
            Text(
              item.value,
              style: QTextStyles.titleLarge.copyWith(
                color: isSource ? _accentColor : theme.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==================== 温度 ====================
  static double _id(double v) => v;
  static double _fToC(double v) => (v - 32) * 5 / 9;
  static double _cToF(double v) => v * 9 / 5 + 32;
  static double _kToC(double v) => v - 273.15;
  static double _cToK(double v) => v + 273.15;

  // ==================== 长度（基准：米） ====================
  static double _mmToM(double v) => v / 1000;
  static double _mToMm(double v) => v * 1000;
  static double _cmToM(double v) => v / 100;
  static double _mToCm(double v) => v * 100;
  static double _cunToM(double v) => v * 0.0333;
  static double _mToCun(double v) => v / 0.0333;
  static double _inToM(double v) => v * 0.0254;
  static double _mToIn(double v) => v / 0.0254;
  static double _chiToM(double v) => v * 0.333;
  static double _mToChi(double v) => v / 0.333;
  static double _zhangToM(double v) => v * 3.333;
  static double _mToZhang(double v) => v / 3.333;
  static double _ftToM(double v) => v * 0.3048;
  static double _mToFt(double v) => v / 0.3048;
  static double _ydToM(double v) => v * 0.9144;
  static double _mToYd(double v) => v / 0.9144;
  static double _liToM(double v) => v * 500;
  static double _mToLi(double v) => v / 500;
  static double _kmToM(double v) => v * 1000;
  static double _mToKm(double v) => v / 1000;
  static double _miToM(double v) => v * 1609.34;
  static double _mToMi(double v) => v / 1609.34;
  static double _nmiToM(double v) => v * 1852;
  static double _mToNmi(double v) => v / 1852;
  static double _umToM(double v) => v / 1000000;
  static double _mToUm(double v) => v * 1000000;

  // ==================== 重量（基准：千克） ====================
  static double _mgToKg(double v) => v / 1000000;
  static double _kgToMg(double v) => v * 1000000;
  static double _qianToKg(double v) => v * 0.005;
  static double _kgToQian(double v) => v / 0.005;
  static double _gToKg(double v) => v / 1000;
  static double _kgToG(double v) => v * 1000;
  static double _liangToKg(double v) => v * 0.05;
  static double _kgToLiang(double v) => v / 0.05;
  static double _ozToKg(double v) => v * 0.0283495;
  static double _kgToOz(double v) => v / 0.0283495;
  static double _jinToKg(double v) => v * 0.5;
  static double _kgToJin(double v) => v / 0.5;
  static double _lbToKg(double v) => v * 0.453592;
  static double _kgToLb(double v) => v / 0.453592;
  static double _tToKg(double v) => v * 1000;
  static double _kgToT(double v) => v / 1000;
  static double _ctToKg(double v) => v * 0.0002;
  static double _kgToCt(double v) => v / 0.0002;

  // ==================== 面积（基准：平方米） ====================
  static double _cm2ToM2(double v) => v / 10000;
  static double _m2ToCm2(double v) => v * 10000;
  static double _in2ToM2(double v) => v * 0.000645;
  static double _m2ToIn2(double v) => v / 0.000645;
  static double _fenToM2(double v) => v * 66.667;
  static double _m2ToFen(double v) => v / 66.667;
  static double _ft2ToM2(double v) => v * 0.092903;
  static double _m2ToFt2(double v) => v / 0.092903;
  static double _muToM2(double v) => v * 666.667;
  static double _m2ToMu(double v) => v / 666.667;
  static double _haToM2(double v) => v * 10000;
  static double _m2ToHa(double v) => v / 10000;
  static double _acToM2(double v) => v * 4046.86;
  static double _m2ToAc(double v) => v / 4046.86;
  static double _km2ToM2(double v) => v * 1000000;
  static double _m2ToKm2(double v) => v / 1000000;

  // ==================== 体积（基准：立方米） ====================
  static double _mLToM3(double v) => v / 1000000;
  static double _m3ToML(double v) => v * 1000000;
  static double _flozToM3(double v) => v * 0.0000295735;
  static double _m3ToFloz(double v) => v / 0.0000295735;
  static double _cm3ToM3(double v) => v / 1000000;
  static double _m3ToCm3(double v) => v * 1000000;
  static double _ptToM3(double v) => v * 0.000473176;
  static double _m3ToPt(double v) => v / 0.000473176;
  static double _LToM3(double v) => v / 1000;
  static double _m3ToL(double v) => v * 1000;
  static double _qtToM3(double v) => v * 0.000946353;
  static double _m3ToQt(double v) => v / 0.000946353;
  static double _galToM3(double v) => v * 0.00378541;
  static double _m3ToGal(double v) => v / 0.00378541;

  // ==================== 时间（基准：秒） ====================
  static double _usToS(double v) => v / 1000000;
  static double _sToUs(double v) => v * 1000000;
  static double _msToS(double v) => v / 1000;
  static double _sToMs(double v) => v * 1000;
  static double _minToS(double v) => v * 60;
  static double _sToMin(double v) => v / 60;
  static double _hToS(double v) => v * 3600;
  static double _sToH(double v) => v / 3600;
  static double _dToS(double v) => v * 24 * 3600;
  static double _sToD(double v) => v / (24 * 3600);
  static double _wToS(double v) => v * 7 * 24 * 3600;
  static double _sToW(double v) => v / (7 * 24 * 3600);
  static double _moToS(double v) => v * 30.44 * 24 * 3600;
  static double _sToMo(double v) => v / (30.44 * 24 * 3600);
  static double _yToS(double v) => v * 365.25 * 24 * 3600;
  static double _sToY(double v) => v / (365.25 * 24 * 3600);

  // ==================== 速度（基准：米/秒） ====================
  static double _kmhToMs(double v) => v / 3.6;
  static double _msToKmh(double v) => v * 3.6;
  static double _knToMs(double v) => v * 0.514444;
  static double _msToKn(double v) => v / 0.514444;
  static double _mphToMs(double v) => v * 0.44704;
  static double _msToMph(double v) => v / 0.44704;
  static double _maToMs(double v) => v * 340.29;
  static double _msToMa(double v) => v / 340.29;
  static double _cToMs(double v) => v * 299792458;
  static double _msToC(double v) => v / 299792458;

  // ==================== 数据（基准：字节） ====================
  static double _bitToB(double v) => v / 8;
  static double _bToBit(double v) => v * 8;
  static double _kbToB(double v) => v * 1024;
  static double _bToKb(double v) => v / 1024.0;
  static double _mbToB(double v) => v * 1024 * 1024;
  static double _bToMb(double v) => v / (1024.0 * 1024);
  static double _gbToB(double v) => v * 1024 * 1024 * 1024;
  static double _bToGb(double v) => v / (1024.0 * 1024 * 1024);
  static double _tbToB(double v) => v * 1024 * 1024 * 1024 * 1024;
  static double _bToTb(double v) => v / (1024.0 * 1024 * 1024 * 1024);
}