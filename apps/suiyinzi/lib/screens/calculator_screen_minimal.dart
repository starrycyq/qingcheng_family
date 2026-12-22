import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// 碎银子计算器页面 - 极简黑白设计
///
/// 设计哲学:
/// - 90% 黑白灰 (极简)
/// - 1个橙色点缀 (醒目的碎银子主题色)
/// - 大标题 (清晰层级)
/// - 大量留白 (呼吸感)
/// - 简单图标 (不装饰)
class CalculatorScreenMinimal extends StatefulWidget {
  const CalculatorScreenMinimal({super.key});

  @override
  State<CalculatorScreenMinimal> createState() =>
      _CalculatorScreenMinimalState();
}

class _CalculatorScreenMinimalState extends State<CalculatorScreenMinimal> {
  int _selectedIndex = 0;

  // 极简配色
  static const Color _background = Color(0xFFFAFAFA); // 极浅灰背景
  static const Color _surface = Color(0xFFFFFFFF); // 纯白卡片
  static const Color _textPrimary = Color(0xFF000000); // 纯黑文字
  static const Color _textSecondary = Color(0xFF6B7280); // 灰色文字
  static const Color _divider = Color(0xFFE5E7EB); // 浅灰分割线
  static const Color _accent = Color(0xFFFF6B35); // 碎银子橙色

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // 简洁的页面标题
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 40, 24, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '碎银子',
                      style: TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w700,
                        color: _textPrimary,
                        letterSpacing: -0.5,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '算清楚每一笔小钱',
                      style: TextStyle(
                        fontSize: 17,
                        color: _textSecondary,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // 四个核心计算器 - 简洁的网格
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.1,
                ),
                delegate: SliverChildListDelegate([
                  _MinimalCalculatorCard(
                    title: '对比哪个划算',
                    subtitle: '性价比对比',
                    icon: Icons.compare_arrows,
                    onTap: () => _showValueComparison(context),
                  ),
                  _MinimalCalculatorCard(
                    title: '看穿满减套路',
                    subtitle: '真实折扣率',
                    icon: Icons.percent,
                    onTap: () => _showDiscountTrap(context),
                  ),
                  _MinimalCalculatorCard(
                    title: '解析买赠陷阱',
                    subtitle: '买赠折扣',
                    icon: Icons.card_giftcard,
                    onTap: () => _showBuyGift(context),
                  ),
                  _MinimalCalculatorCard(
                    title: '精确折上折',
                    subtitle: '多重折扣',
                    icon: Icons.layers,
                    onTap: () => _showStackedDiscount(context),
                  ),
                ]),
              ),
            ),

            // 底部留白
            const SliverPadding(padding: EdgeInsets.only(bottom: 40)),
          ],
        ),
      ),
    );
  }

  void _showValueComparison(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const _ValueComparisonPage()),
    );
  }

  void _showDiscountTrap(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const _DiscountTrapPage()),
    );
  }

  void _showBuyGift(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const _BuyGiftPage()),
    );
  }

  void _showStackedDiscount(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const _StackedDiscountPage()),
    );
  }
}

/// 极简计算器卡片 - 黑白配色,大量留白
class _MinimalCalculatorCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const _MinimalCalculatorCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: const Color(0xFFE5E7EB),
              width: 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // 简单图标
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: const Color(0xFFFF6B35).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  icon,
                  color: const Color(0xFFFF6B35),
                  size: 20,
                ),
              ),
              // 标题和副标题
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF000000),
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF6B7280),
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ==================== 性价比对比器页面 ====================

class _ValueComparisonPage extends StatefulWidget {
  const _ValueComparisonPage();

  @override
  State<_ValueComparisonPage> createState() => _ValueComparisonPageState();
}

class _ValueComparisonPageState extends State<_ValueComparisonPage> {
  final _price1Ctrl = TextEditingController();
  final _spec1Ctrl = TextEditingController();
  final _price2Ctrl = TextEditingController();
  final _spec2Ctrl = TextEditingController();

  String _unit1 = 'g';
  String _unit2 = 'g';
  final List<String> _units = ['g', 'kg', 'ml', 'L', '斤'];

  Map<String, dynamic>? _result;

  void _calculate() {
    final price1 = double.tryParse(_price1Ctrl.text);
    final spec1 = double.tryParse(_spec1Ctrl.text);
    final price2 = double.tryParse(_price2Ctrl.text);
    final spec2 = double.tryParse(_spec2Ctrl.text);

    if (price1 == null || spec1 == null || price1 <= 0 || spec1 <= 0 ||
        price2 == null || spec2 == null || price2 <= 0 || spec2 <= 0) {
      setState(() => _result = null);
      return;
    }

    final unitPrice1 = _calculateUnitPrice(price1, spec1, _unit1);
    final unitPrice2 = _calculateUnitPrice(price2, spec2, _unit2);

    final product1Better = unitPrice1 < unitPrice2;
    final savedPercent = ((unitPrice2 - unitPrice1).abs() / (product1Better ? unitPrice2 : unitPrice1)) * 100;

    setState(() {
      _result = {
        'unitPrice1': unitPrice1,
        'unitPrice2': unitPrice2,
        'product1Better': product1Better,
        'savedPercent': savedPercent,
      };
    });
  }

  double _calculateUnitPrice(double price, double spec, String unit) {
    double normalizedSpec = spec;
    if (unit == 'kg' || unit == 'L') {
      normalizedSpec = spec * 1000;
    } else if (unit == '斤') {
      normalizedSpec = spec * 500;
    }
    return price / normalizedSpec;
  }

  @override
  void dispose() {
    _price1Ctrl.dispose();
    _spec1Ctrl.dispose();
    _price2Ctrl.dispose();
    _spec2Ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF000000)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          '对比哪个更划算',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: Color(0xFF000000),
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              const Text(
                '输入两个商品的规格和价格,系统会帮你计算哪个性价比更高',
                style: TextStyle(
                  fontSize: 15,
                  color: Color(0xFF6B7280),
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 32),

              // 商品A
              _buildProductInput(
                name: '商品A',
                priceCtrl: _price1Ctrl,
                specCtrl: _spec1Ctrl,
                unit: _unit1,
                onUnitChanged: (v) => setState(() => _unit1 = v),
              ),
              const SizedBox(height: 24),

              // 商品B
              _buildProductInput(
                name: '商品B',
                priceCtrl: _price2Ctrl,
                specCtrl: _spec2Ctrl,
                unit: _unit2,
                onUnitChanged: (v) => setState(() => _unit2 = v),
              ),

              // 结果
              if (_result != null) ...[
                const SizedBox(height: 32),
                _buildResult(),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProductInput({
    required String name,
    required TextEditingController priceCtrl,
    required TextEditingController specCtrl,
    required String unit,
    required ValueChanged<String> onUnitChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          name,
          style: const TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w600,
            color: Color(0xFF000000),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            // 规格
            Expanded(
              flex: 2,
              child: TextField(
                controller: specCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                ],
                onChanged: (_) => _calculate(),
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF000000),
                ),
                decoration: InputDecoration(
                  hintText: '规格',
                  hintStyle: const TextStyle(
                    color: Color(0xFF9CA3AF),
                    fontWeight: FontWeight.w400,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF000000), width: 2),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                ),
              ),
            ),
            const SizedBox(width: 8),
            // 单位
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFFE5E7EB)),
                borderRadius: BorderRadius.circular(12),
              ),
              child: DropdownButton<String>(
                value: unit,
                underline: const SizedBox(),
                icon: const Icon(Icons.keyboard_arrow_down, color: Color(0xFF6B7280)),
                style: const TextStyle(
                  fontSize: 17,
                  color: Color(0xFF000000),
                  fontWeight: FontWeight.w500,
                ),
                items: _units
                    .map((u) => DropdownMenuItem(
                          value: u,
                          child: Text(u),
                        ))
                    .toList(),
                onChanged: (v) {
                  if (v != null) {
                    onUnitChanged(v);
                    _calculate();
                  }
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // 价格
        TextField(
          controller: priceCtrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
          ],
          onChanged: (_) => _calculate(),
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w500,
            color: Color(0xFF000000),
          ),
          decoration: InputDecoration(
            hintText: '价格',
            prefixText: '¥ ',
            prefixStyle: const TextStyle(
              fontSize: 17,
              color: Color(0xFF6B7280),
              fontWeight: FontWeight.w400,
            ),
            hintStyle: const TextStyle(
              color: Color(0xFF9CA3AF),
              fontWeight: FontWeight.w400,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF000000), width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          ),
        ),
      ],
    );
  }

  Widget _buildResult() {
    final result = _result!;
    final product1Better = result['product1Better'] as bool;
    final unitPrice1 = result['unitPrice1'] as double;
    final unitPrice2 = result['unitPrice2'] as double;
    final savedPercent = result['savedPercent'] as double;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        children: [
          // 单价对比
          Row(
            children: [
              Expanded(
                child: _buildPriceItem(
                  '商品A',
                  unitPrice1,
                  isBetter: product1Better,
                ),
              ),
              Container(
                width: 1,
                height: 40,
                color: const Color(0xFFE5E7EB),
              ),
              Expanded(
                child: _buildPriceItem(
                  '商品B',
                  unitPrice2,
                  isBetter: !product1Better,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // 结论
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFFF6B35).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.lightbulb_outline,
                  color: Color(0xFFFF6B35),
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${product1Better ? "商品A" : "商品B"} 更划算,便宜 ${savedPercent.toStringAsFixed(1)}%',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFFF6B35),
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

  Widget _buildPriceItem(String name, double unitPrice, {required bool isBetter}) {
    return Column(
      children: [
        Text(
          name,
          style: const TextStyle(
            fontSize: 13,
            color: Color(0xFF6B7280),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '¥${unitPrice.toStringAsFixed(4)}',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: isBetter ? const Color(0xFFFF6B35) : const Color(0xFF000000),
          ),
        ),
        if (isBetter) ...[
          const SizedBox(height: 4),
          const Text(
            '更划算',
            style: TextStyle(
              fontSize: 12,
              color: Color(0xFFFF6B35),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ],
    );
  }
}

// 占位页面 - 简化实现
class _DiscountTrapPage extends StatelessWidget {
  const _DiscountTrapPage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF000000)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          '看穿满减套路',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: Color(0xFF000000),
          ),
        ),
        centerTitle: true,
      ),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            '满减陷阱解析器\n功能开发中',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 17,
              color: Color(0xFF6B7280),
              height: 1.5,
            ),
          ),
        ),
      ),
    );
  }
}

class _BuyGiftPage extends StatelessWidget {
  const _BuyGiftPage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF000000)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          '解析买赠陷阱',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: Color(0xFF000000),
          ),
        ),
        centerTitle: true,
      ),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            '买赠优惠解析器\n功能开发中',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 17,
              color: Color(0xFF6B7280),
              height: 1.5,
            ),
          ),
        ),
      ),
    );
  }
}

class _StackedDiscountPage extends StatelessWidget {
  const _StackedDiscountPage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF000000)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          '精确折上折',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: Color(0xFF000000),
          ),
        ),
        centerTitle: true,
      ),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            '折上折计算器\n功能开发中',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 17,
              color: Color(0xFF6B7280),
              height: 1.5,
            ),
          ),
        ),
      ),
    );
  }
}
