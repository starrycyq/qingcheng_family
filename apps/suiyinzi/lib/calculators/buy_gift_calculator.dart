import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:design/design.dart';

/// 买赠优惠解析器 - 精细化版本
///
/// 功能特性:
/// - 支持7种类型(买N送M/第N件X折/买一送一/买二送一/买三送二/买A送B/买二免一)
/// - 显示实际单价vs标价单价
/// - 显示总节省金额
/// - 适用场景分析(单次购买vs囤货)
/// - 保质期提醒
class BuyGiftCalculator extends StatefulWidget {
  const BuyGiftCalculator({super.key});

  @override
  State<BuyGiftCalculator> createState() => _BuyGiftCalculatorState();
}

class _BuyGiftCalculatorState extends State<BuyGiftCalculator> {
  // 优惠类型
  String _promoType = 'buy_n_get_m';

  // 参数
  final TextEditingController _buyNCtrl = TextEditingController(text: '1');
  final TextEditingController _getMCtrl = TextEditingController(text: '1');
  final TextEditingController _nthDiscountCtrl = TextEditingController(
    text: '5',
  );
  final TextEditingController _priceCtrl = TextEditingController();
  final TextEditingController _giftPriceCtrl = TextEditingController();

  // 结果
  double? _realDiscountRate;
  double? _equivalentDiscount;
  double? _actualPrice;
  double? _savedAmount;
  int? _needBuyCount;
  String? _analysis;
  String? _scenario;

  void _calculate() {
    final price = double.tryParse(_priceCtrl.text);

    if (price == null || price <= 0) {
      setState(() {
        _realDiscountRate = null;
      });
      return;
    }

    switch (_promoType) {
      case 'buy_n_get_m':
        _calculateBuyNGetM(price);
        break;
      case 'nth_discount':
        _calculateNthDiscount(price);
        break;
      case 'buy_one_get_one':
        _calculateBuyOneGetOne(price);
        break;
      case 'buy_two_get_one':
        _calculateBuyTwoGetOne(price);
        break;
      case 'buy_three_get_two':
        _calculateBuyThreeGetTwo(price);
        break;
      case 'buy_a_get_b':
        _calculateBuyAGetB(price);
        break;
      case 'buy_two_free_one':
        _calculateBuyTwoFreeOne(price);
        break;
    }

    setState(() {});
  }

  void _calculateBuyNGetM(double price) {
    final buyN = int.tryParse(_buyNCtrl.text) ?? 1;
    final getM = int.tryParse(_getMCtrl.text) ?? 1;

    final totalPay = buyN * price;
    final totalGet = buyN + getM;

    _realDiscountRate = (1 - (buyN / totalGet)) * 100;
    _actualPrice = totalPay / totalGet;
    _equivalentDiscount = (buyN / totalGet) * 10;
    _needBuyCount = buyN;
    _savedAmount = getM * price;

    // 分析
    if (getM >= buyN) {
      _analysis =
          '买$buyN送$getM ≈ ${_equivalentDiscount!.toStringAsFixed(1)}折，优惠力度大！';
    } else {
      _analysis =
          '买$buyN送$getM ≈ ${_equivalentDiscount!.toStringAsFixed(1)}折，力度一般';
    }

    _scenario =
        '单次购买：得到$totalGet件，节省¥${_savedAmount!.toStringAsFixed(2)}\n'
        '囤货场景：适合长期使用，注意保质期';
  }

  void _calculateNthDiscount(double price) {
    final nthDiscount = double.tryParse(_nthDiscountCtrl.text) ?? 5;
    final discountRate = nthDiscount / 10;

    final totalPay = price + price * discountRate;
    final totalGet = 2;

    _realDiscountRate = (1 - totalPay / (price * 2)) * 100;
    _actualPrice = totalPay / totalGet;
    _equivalentDiscount = (totalPay / (price * 2)) * 10;
    _needBuyCount = 2;
    _savedAmount = price * (1 - discountRate);

    _analysis =
        '第2件$nthDiscount折 ≈ 平均${_equivalentDiscount!.toStringAsFixed(1)}折';
    _scenario = '需买2件，适合需要多件的场景';
  }

  void _calculateBuyOneGetOne(double price) {
    _realDiscountRate = 50;
    _actualPrice = price / 2;
    _equivalentDiscount = 5;
    _needBuyCount = 1;
    _savedAmount = price;

    _analysis = '买一送一 = 真实5折，力度很大';
    _scenario =
        '得到2件，相当于每件¥${_actualPrice!.toStringAsFixed(2)}\n'
        '适合囤货或分享';
  }

  void _calculateBuyTwoGetOne(double price) {
    final totalPay = 2 * price;
    final totalGet = 3;

    _realDiscountRate = (1 - (2 / totalGet)) * 100;
    _actualPrice = totalPay / totalGet;
    _equivalentDiscount = (2 / totalGet) * 10;
    _needBuyCount = 2;
    _savedAmount = price;

    _analysis = '买二送一 ≈ ${_equivalentDiscount!.toStringAsFixed(1)}折，优惠力度较好';
    _scenario = '得到3件，适合家庭使用';
  }

  void _calculateBuyThreeGetTwo(double price) {
    final totalPay = 3 * price;
    final totalGet = 5;

    _realDiscountRate = (1 - (3 / totalGet)) * 100;
    _actualPrice = totalPay / totalGet;
    _equivalentDiscount = (3 / totalGet) * 10;
    _needBuyCount = 3;
    _savedAmount = 2 * price;

    _analysis = '买三送二 ≈ ${_equivalentDiscount!.toStringAsFixed(1)}折，优惠力度大';
    _scenario = '得到5件，适合长期囤货';
  }

  void _calculateBuyAGetB(double price) {
    final giftPrice = double.tryParse(_giftPriceCtrl.text);

    if (giftPrice == null || giftPrice <= 0) {
      _analysis = '请输入赠品价格';
      return;
    }

    final totalPay = price;
    final totalValue = price + giftPrice;

    _realDiscountRate = (giftPrice / totalValue) * 100;
    _actualPrice = price;
    _equivalentDiscount = (price / totalValue) * 10;
    _needBuyCount = 1;
    _savedAmount = giftPrice;

    _analysis =
        '买A送B(B价值¥${giftPrice.toStringAsFixed(2)}) ≈ ${_equivalentDiscount!.toStringAsFixed(1)}折';
    _scenario = '得到主商品+赠品，适合需要赠品的场景';
  }

  void _calculateBuyTwoFreeOne(double price) {
    final totalPay = 2 * price;
    final totalGet = 3;

    _realDiscountRate = (1 - (2 / totalGet)) * 100;
    _actualPrice = totalPay / totalGet;
    _equivalentDiscount = (2 / totalGet) * 10;
    _needBuyCount = 2;
    _savedAmount = price;

    _analysis = '买二免一 ≈ ${_equivalentDiscount!.toStringAsFixed(1)}折（买2件，免1件）';
    _scenario = '得到3件，实付2件钱，适合多件需求';
  }

  @override
  void dispose() {
    _buyNCtrl.dispose();
    _getMCtrl.dispose();
    _nthDiscountCtrl.dispose();
    _priceCtrl.dispose();
    _giftPriceCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);

    return SingleChildScrollView(
      padding: QSpacing.pagePadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 优惠类型选择(精美卡片)
          MaterialTitleCard(
            title: '优惠类型',
            leadingIcon: Icons.card_giftcard,
            child: GridView.count(
              shrinkWrap: true,
              crossAxisCount: 2,
              childAspectRatio: 1.5,
              mainAxisSpacing: QSpacing.sm,
              crossAxisSpacing: QSpacing.sm,
              children: [
                _buildPromoTypeCard(
                  'buy_n_get_m',
                  '买N送M',
                  Icons.add_circle,
                  theme,
                ),
                _buildPromoTypeCard(
                  'nth_discount',
                  '第N件X折',
                  Icons.local_offer,
                  theme,
                ),
                _buildPromoTypeCard(
                  'buy_one_get_one',
                  '买一送一',
                  Icons.card_giftcard,
                  theme,
                ),
                _buildPromoTypeCard(
                  'buy_two_get_one',
                  '买二送一',
                  Icons.card_giftcard,
                  theme,
                ),
                _buildPromoTypeCard(
                  'buy_three_get_two',
                  '买三送二',
                  Icons.card_giftcard,
                  theme,
                ),
                _buildPromoTypeCard(
                  'buy_a_get_b',
                  '买A送B',
                  Icons.swap_horiz,
                  theme,
                ),
                _buildPromoTypeCard(
                  'buy_two_free_one',
                  '买二免一',
                  Icons.money_off,
                  theme,
                ),
              ],
            ),
          ),

          const SizedBox(height: QSpacing.md),

          // 参数输入(根据类型)
          MaterialTitleCard(
            title: '商品信息',
            leadingIcon: Icons.shopping_bag,
            child: Column(
              children: [
                if (_promoType == 'buy_n_get_m')
                  Row(
                    children: [
                      Expanded(
                        child: MaterialNumberField(
                          label: '买N',
                          value: double.tryParse(_buyNCtrl.text) ?? 1,
                          min: 1,
                          max: 10,
                          step: 1,
                          onChanged: (v) {
                            _buyNCtrl.text = v.toInt().toString();
                            _calculate();
                          },
                        ),
                      ),
                      const SizedBox(width: QSpacing.sm),
                      Expanded(
                        child: MaterialNumberField(
                          label: '送M',
                          value: double.tryParse(_getMCtrl.text) ?? 1,
                          min: 0,
                          max: 10,
                          step: 1,
                          onChanged: (v) {
                            _getMCtrl.text = v.toInt().toString();
                            _calculate();
                          },
                        ),
                      ),
                    ],
                  ),
                if (_promoType == 'nth_discount')
                  MaterialTextField(
                    label: '第N件折扣',
                    controller: _nthDiscountCtrl,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                    ],
                    suffix: const Text('折'),
                    onChanged: (_) => _calculate(),
                    borderRadius: 12,
                    noBorder: true,
                  ),
                if (_promoType == 'buy_a_get_b')
                  MaterialTextField(
                    label: '赠品价格',
                    controller: _giftPriceCtrl,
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
                  label: '商品单价',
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
              ],
            ),
          ),

          const SizedBox(height: QSpacing.lg),

          // 结果显示
          if (_realDiscountRate != null)
            MaterialResultCard(
              gradient: theme.gradient,
              showWithAnimation: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 真实折扣率
                  _buildResultRow(
                    icon: Icons.warning_amber,
                    label: '真实折扣率',
                    value: '${_realDiscountRate!.toStringAsFixed(1)}%',
                    subValue: '约 ${_equivalentDiscount!.toStringAsFixed(1)} 折',
                    color: QColors.warning,
                  ),
                  const SizedBox(height: QSpacing.sm),

                  // 实际单价
                  if (_actualPrice != null)
                    _buildResultRow(
                      icon: Icons.attach_money,
                      label: '实际单价',
                      value: '¥${_actualPrice!.toStringAsFixed(2)}',
                      subValue: 'vs 标价 ¥${_priceCtrl.text}',
                      color: QColors.success,
                    ),

                  // 总节省
                  if (_savedAmount != null)
                    Padding(
                      padding: const EdgeInsets.only(top: QSpacing.sm),
                      child: _buildResultRow(
                        icon: Icons.savings,
                        label: '总节省',
                        value: '¥${_savedAmount!.toStringAsFixed(2)}',
                        subValue: _needBuyCount != null
                            ? '需买$_needBuyCount件'
                            : '',
                        color: theme.primaryColor,
                      ),
                    ),

                  // 分析
                  if (_analysis != null)
                    Padding(
                      padding: const EdgeInsets.only(top: QSpacing.md),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(QSpacing.md),
                        decoration: BoxDecoration(
                          color: QColors.pureWhite.withOpacity(0.15),
                          borderRadius: QRadii.mdRadius,
                        ),
                        child: Text(
                          _analysis!,
                          style: QTextStyles.titleSmall.copyWith(
                            color: QColors.pureWhite,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),

                  // 适用场景
                  if (_scenario != null)
                    Padding(
                      padding: const EdgeInsets.only(top: QSpacing.sm),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(QSpacing.md),
                        decoration: BoxDecoration(
                          color: QColors.pureWhite.withOpacity(0.1),
                          borderRadius: QRadii.mdRadius,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: _scenario!.split('\n').map((line) {
                            return Padding(
                              padding: const EdgeInsets.only(
                                bottom: QSpacing.xs,
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.info_outline,
                                    color: QColors.pureWhite.withOpacity(0.8),
                                    size: 16,
                                  ),
                                  const SizedBox(width: QSpacing.sm),
                                  Text(
                                    line,
                                    style: QTextStyles.bodySmall.copyWith(
                                      color: QColors.pureWhite.withOpacity(0.9),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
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

  Widget _buildPromoTypeCard(
    String type,
    String label,
    IconData icon,
    QThemeData theme,
  ) {
    final isSelected = _promoType == type;

    return MaterialCard(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() => _promoType = type);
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
          Icon(
            icon,
            size: 28,
            color: isSelected ? theme.primaryColor : theme.textSecondary,
          ),
          const SizedBox(height: QSpacing.xs),
          Text(
            label,
            style: QTextStyles.labelMedium.copyWith(
              color: isSelected ? theme.primaryColor : theme.textPrimary,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultRow({
    required IconData icon,
    required String label,
    required String value,
    required String subValue,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(QSpacing.md),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: QRadii.mdRadius,
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: QSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: QTextStyles.labelMedium.copyWith(
                    color: QColors.pureWhite.withOpacity(0.9),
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
          ),
          Text(
            subValue,
            style: QTextStyles.labelSmall.copyWith(
              color: QColors.pureWhite.withOpacity(0.8),
            ),
          ),
        ],
      ),
    );
  }
}
