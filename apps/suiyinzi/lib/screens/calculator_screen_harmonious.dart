import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// 碎银子计算器页面 - 和谐设计
///
/// 设计原则(60-30-10):
/// - 60% 主色调: 白色背景 (基底)
/// - 30% 辅色: 浅灰 (辅助,创造层次)
/// - 10% 点缀色: 碎银子橙 (强调,引导操作)
///
/// 和谐关键:
/// - 字号协调(不大不小,层级合理)
/// - 颜色比例合理(60-30-10)
/// - 元素大小成比例
class CalculatorScreenHarmonious extends StatefulWidget {
  const CalculatorScreenHarmonious({super.key});

  @override
  State<CalculatorScreenHarmonious> createState() =>
      _CalculatorScreenHarmoniousState();
}

class _CalculatorScreenHarmoniousState
    extends State<CalculatorScreenHarmonious> {
  // ========== 和谐配色(60-30-10) ==========

  // 60% 主色调 - 白色基底
  static const Color _baseColor = Color(0xFFFFFFFF); // 纯白背景

  // 30% 辅色 - 浅灰辅助,创造层次
  static const Color _subColor = Color(0xFFF5F5F7); // 卡片背景(极浅灰)
  static const Color _subColor2 = Color(0xFFE8E8ED); // 分割线(浅灰)

  // 文字颜色(明度递减,和谐过渡)
  static const Color _textPrimary = Color(0xFF1D1D1F); // 主文字(深灰,不是纯黑,更柔和)
  static const Color _textSecondary = Color(0xFF86868B); // 副文字(中灰)
  static const Color _textTertiary = Color(0xFFB0B0B5); // 辅助文字(浅灰)

  // 10% 点缀色 - 碎银子橙(只用于关键元素)
  static const Color _accentColor = Color(0xFFFF9500); // 苹果系统橙(和谐)

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _baseColor,
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // 顶部标题区
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 主标题(20px,不大不小,和谐)
                    Text(
                      '碎银子',
                      style: TextStyle(
                        fontSize: 28, // 主标题(中等大小,不和副标题对比过强)
                        fontWeight: FontWeight.w600, // Semi-Bold(不是太粗)
                        color: _textPrimary,
                        letterSpacing: -0.5, // 紧凑,和谐
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 4),
                    // 副标题(15px,合理间距)
                    Text(
                      '看清套路,算对每笔账',
                      style: TextStyle(
                        fontSize: 15, // 副标题(和主标题协调)
                        fontWeight: FontWeight.w400, // Regular
                        color: _textSecondary,
                        letterSpacing: 0,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // 4个计算器卡片 - 2x2网格
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12, // 卡片间距(12,和4的倍数)
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.0, // 正方形卡片(和谐比例)
                ),
                delegate: SliverChildListDelegate([
                  _HarmoniousCard(
                    icon: Icons.compare_arrows,
                    title: '对比划算',
                    subtitle: '性价比对比',
                    onTap: () => _showValueComparison(context),
                  ),
                  _HarmoniousCard(
                    icon: Icons.percent,
                    title: '满减套路',
                    subtitle: '真实折扣',
                    onTap: () => _showDiscountTrap(context),
                  ),
                  _HarmoniousCard(
                    icon: Icons.card_giftcard,
                    title: '买赠陷阱',
                    subtitle: '买赠折扣',
                    onTap: () => _showBuyGift(context),
                  ),
                  _HarmoniousCard(
                    icon: Icons.layers,
                    title: '折上折',
                    subtitle: '多重折扣',
                    onTap: () => _showStackedDiscount(context),
                  ),
                ]),
              ),
            ),

            // 底部留白(给视觉留呼吸空间)
            const SliverPadding(padding: EdgeInsets.only(bottom: 32)),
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

/// 和谐卡片 - 比例协调,大小成比例
class _HarmoniousCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _HarmoniousCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFF5F5F7), // 30% 辅色(浅灰)
      borderRadius: BorderRadius.circular(12), // 12px圆角(和谐)
      child: InkWell(
        onTap: () {
          HapticFeedback.lightImpact(); // 轻微触觉反馈
          onTap();
        },
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16), // 16px内边距(和谐)
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // 图标容器(36x36,和卡片大小成比例)
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: const Color(0xFFFF9500).withOpacity(0.1), // 10%点缀色的10%透明
                  borderRadius: BorderRadius.circular(8), // 8px圆角
                ),
                child: Icon(
                  icon,
                  color: const Color(0xFFFF9500), // 10% 点缀色
                  size: 20, // 图标大小(和容器成比例)
                ),
              ),
              // 标题和副标题
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15, // 标题字号(和卡片大小协调)
                      fontWeight: FontWeight.w600, // Semi-Bold
                      color: Color(0xFF1D1D1F),
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12, // 副标题(和标题协调)
                      fontWeight: FontWeight.w400,
                      color: Color(0xFF86868B),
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
    final savedPercent = ((unitPrice2 - unitPrice1).abs() /
            (product1Better ? unitPrice2 : unitPrice1)) *
        100;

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
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0, // 无阴影(和谐)
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1D1D1F)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          '对比划算',
          style: TextStyle(
            fontSize: 17, // AppBar标题(标准大小)
            fontWeight: FontWeight.w600,
            color: Color(0xFF1D1D1F),
          ),
        ),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(0.5),
          child: Container(
            color: const Color(0xFFE8E8ED), // 30% 辅色(浅灰分割线)
            height: 0.5,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20), // 20px页面边距(和谐)
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 说明文字
              const Text(
                '输入两个商品的规格和价格,系统会帮你算出哪个性价比更高',
                style: TextStyle(
                  fontSize: 14,
                  color: Color(0xFF86868B),
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 24), // 24px区块间距(和谐)

              // 商品A
              _buildProductInput(
                name: '商品A',
                priceCtrl: _price1Ctrl,
                specCtrl: _spec1Ctrl,
                unit: _unit1,
                onUnitChanged: (v) => setState(() => _unit1 = v),
              ),
              const SizedBox(height: 20), // 20px间距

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
                const SizedBox(height: 24),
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
        // 商品名称(17px,Semi-Bold)
        Text(
          name,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1D1D1F),
            height: 1.3,
          ),
        ),
        const SizedBox(height: 12),
        // 规格 + 单位
        Row(
          children: [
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
                  fontSize: 16,
                  color: Color(0xFF1D1D1F),
                ),
                decoration: InputDecoration(
                  hintText: '规格',
                  hintStyle: const TextStyle(
                    color: Color(0xFFB0B0B5),
                  ),
                  filled: true,
                  fillColor: const Color(0xFFF5F5F7), // 30% 辅色
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10), // 10px圆角(和谐)
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                      color: Color(0xFFFF9500), // 10% 点缀色(聚焦)
                      width: 1.5,
                    ),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 14,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            // 单位选择
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              height: 48, // 和输入框同高(和谐)
              decoration: BoxDecoration(
                color: const Color(0xFFF5F5F7),
                borderRadius: BorderRadius.circular(10),
              ),
              child: DropdownButton<String>(
                value: unit,
                underline: const SizedBox(),
                icon: const Icon(
                  Icons.keyboard_arrow_down,
                  color: Color(0xFF86868B),
                  size: 20,
                ),
                style: const TextStyle(
                  fontSize: 16,
                  color: Color(0xFF1D1D1F),
                ),
                items: _units
                    .map((u) => DropdownMenuItem(value: u, child: Text(u)))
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
        const SizedBox(height: 8),
        // 价格
        TextField(
          controller: priceCtrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
          ],
          onChanged: (_) => _calculate(),
          style: const TextStyle(
            fontSize: 16,
            color: Color(0xFF1D1D1F),
          ),
          decoration: InputDecoration(
            hintText: '价格',
            prefixText: '¥ ',
            prefixStyle: const TextStyle(
              fontSize: 16,
              color: Color(0xFF86868B),
            ),
            hintStyle: const TextStyle(
              color: Color(0xFFB0B0B5),
            ),
            filled: true,
            fillColor: const Color(0xFFF5F5F7),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(
                color: Color(0xFFFF9500),
                width: 1.5,
              ),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 14,
            ),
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
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F7), // 30% 辅色
        borderRadius: BorderRadius.circular(12),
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
                color: const Color(0xFFE8E8ED), // 30% 辅色(浅灰分割线)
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
          const SizedBox(height: 16),
          // 结论
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFFF9500).withOpacity(0.1), // 10% 点缀色的10%透明
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.lightbulb_outline,
                  color: Color(0xFFFF9500), // 10% 点缀色
                  size: 18,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${product1Better ? "商品A" : "商品B"} 更划算,便宜 ${savedPercent.toStringAsFixed(1)}%',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFFF9500), // 10% 点缀色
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
            fontSize: 12,
            color: Color(0xFF86868B),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          '¥${unitPrice.toStringAsFixed(4)}',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: isBetter
                ? const Color(0xFFFF9500) // 10% 点缀色(更划算)
                : const Color(0xFF1D1D1F),
          ),
        ),
        if (isBetter) ...[
          const SizedBox(height: 2),
          const Text(
            '更划算',
            style: TextStyle(
              fontSize: 11,
              color: Color(0xFFFF9500),
            ),
          ),
        ],
      ],
    );
  }
}

// 其他页面占位
class _DiscountTrapPage extends StatelessWidget {
  const _DiscountTrapPage();
  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Color(0xFF1D1D1F)),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text(
            '满减套路',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1D1D1F),
            ),
          ),
          centerTitle: true,
        ),
        body: const Center(
          child: Text(
            '满减陷阱解析器\n功能开发中',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              color: Color(0xFF86868B),
              height: 1.5,
            ),
          ),
        ),
      );
}

class _BuyGiftPage extends StatelessWidget {
  const _BuyGiftPage();
  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Color(0xFF1D1D1F)),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text(
            '买赠陷阱',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1D1D1F),
            ),
          ),
          centerTitle: true,
        ),
        body: const Center(
          child: Text(
            '买赠优惠解析器\n功能开发中',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              color: Color(0xFF86868B),
              height: 1.5,
            ),
          ),
        ),
      );
}

class _StackedDiscountPage extends StatelessWidget {
  const _StackedDiscountPage();
  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Color(0xFF1D1D1F)),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text(
            '折上折',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1D1D1F),
            ),
          ),
          centerTitle: true,
        ),
        body: const Center(
          child: Text(
            '折上折计算器\n功能开发中',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              color: Color(0xFF86868B),
              height: 1.5,
            ),
          ),
        ),
      );
}
