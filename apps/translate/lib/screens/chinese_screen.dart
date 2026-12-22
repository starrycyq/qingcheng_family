import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:design/design.dart';
import 'package:lpinyin/lpinyin.dart';

/// 简繁转换页面
class ChineseScreen extends StatefulWidget {
  const ChineseScreen({super.key});

  @override
  State<ChineseScreen> createState() => _ChineseScreenState();
}

class _ChineseScreenState extends State<ChineseScreen> {
  static const _accentColor = Color(0xFF9C27B0);

  final _inputController = TextEditingController();
  String _output = '';
  bool _isSimplifiedToTraditional = true;

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  void _convert() {
    final input = _inputController.text;
    if (input.isEmpty) {
      setState(() => _output = '');
      return;
    }

    setState(() {
      _output = _isSimplifiedToTraditional
          ? ChineseHelper.convertToTraditionalChinese(input)
          : ChineseHelper.convertToSimplifiedChinese(input);
    });
  }

  void _copyOutput() {
    if (_output.isNotEmpty) {
      Clipboard.setData(ClipboardData(text: _output));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('已复制到剪贴板'),
          duration: Duration(seconds: 1),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _pasteInput() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (data?.text != null && data!.text!.isNotEmpty) {
      _inputController.text = data.text!;
      _convert();
    }
  }

  void _clearInput() {
    _inputController.clear();
    _convert();
  }

  void _swapMode() {
    setState(() {
      _isSimplifiedToTraditional = !_isSimplifiedToTraditional;
    });
    _convert();
  }

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);

    return Scaffold(
      backgroundColor: theme.backgroundColor,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: QAppHeader.gradient(
              icon: Icons.translate,
              title: '简繁转换',
              subtitle: '简体中文 ↔ 繁体中文',
              showBackButton: true,
              iconGradient: const [_accentColor, Color(0xFFCE93D8)],
              backgroundGradient: [
                _accentColor.withValues(alpha: 0.06),
                theme.backgroundColor,
              ],
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 8)),

          // 模式切换
          SliverToBoxAdapter(child: _buildModeSelector(theme)),

          // 输入区域
          SliverToBoxAdapter(child: _buildInputArea(theme)),

          // 转换按钮
          SliverToBoxAdapter(child: _buildConvertButton(theme)),

          // 输出区域
          SliverToBoxAdapter(child: _buildOutputArea(theme)),

          const SliverPadding(padding: EdgeInsets.only(bottom: 32)),
        ],
      ),
    );
  }

  Widget _buildModeSelector(QThemeData theme) {
    return Padding(
      padding: QSpacing.pagePadding.copyWith(top: 0, bottom: 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '转换模式',
            style: QTextStyles.bodyMedium.copyWith(
              color: theme.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    if (!_isSimplifiedToTraditional) _swapMode();
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: _isSimplifiedToTraditional
                          ? _accentColor
                          : theme.cardColor,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: _isSimplifiedToTraditional
                            ? _accentColor
                            : theme.textHint.withValues(alpha: 0.1),
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.arrow_forward,
                          size: 16,
                          color: _isSimplifiedToTraditional
                              ? QColors.pureWhite
                              : _accentColor,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '简体 → 繁体',
                          style: QTextStyles.labelMedium.copyWith(
                            color: _isSimplifiedToTraditional
                                ? QColors.pureWhite
                                : theme.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    if (_isSimplifiedToTraditional) _swapMode();
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: !_isSimplifiedToTraditional
                          ? _accentColor
                          : theme.cardColor,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: !_isSimplifiedToTraditional
                            ? _accentColor
                            : theme.textHint.withValues(alpha: 0.1),
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.arrow_back,
                          size: 16,
                          color: !_isSimplifiedToTraditional
                              ? QColors.pureWhite
                              : _accentColor,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '繁体 → 简体',
                          style: QTextStyles.labelMedium.copyWith(
                            color: !_isSimplifiedToTraditional
                                ? QColors.pureWhite
                                : theme.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInputArea(QThemeData theme) {
    return Padding(
      padding: QSpacing.pagePadding.copyWith(top: 16, bottom: 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                '输入文本',
                style: QTextStyles.bodyMedium.copyWith(
                  color: theme.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: _pasteInput,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.paste, size: 16, color: _accentColor),
                      const SizedBox(width: 4),
                      Text(
                        '粘贴',
                        style: QTextStyles.labelSmall.copyWith(
                          color: _accentColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (_inputController.text.isNotEmpty)
                GestureDetector(
                  onTap: _clearInput,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.clear, size: 16, color: theme.textHint),
                        const SizedBox(width: 4),
                        Text(
                          '清空',
                          style: QTextStyles.labelSmall.copyWith(
                            color: theme.textHint,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          QTextField(
            label: '',
            hint: '输入中文文本...',
            maxLines: 5,
            controller: _inputController,
            onChanged: (_) => _convert(),
          ),
        ],
      ),
    );
  }

  Widget _buildConvertButton(QThemeData theme) {
    return Padding(
      padding: QSpacing.pagePadding.copyWith(top: 12, bottom: 0),
      child: Center(
        child: QGradientButton(
          label: '转换',
          icon: Icons.swap_vert,
          gradient: const LinearGradient(
            colors: [_accentColor, Color(0xFFCE93D8)],
          ),
          onPressed: _inputController.text.isEmpty ? null : _convert,
        ),
      ),
    );
  }

  Widget _buildOutputArea(QThemeData theme) {
    return Padding(
      padding: QSpacing.pagePadding.copyWith(top: 16, bottom: 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                '转换结果',
                style: QTextStyles.bodyMedium.copyWith(
                  color: theme.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              if (_output.isNotEmpty)
                GestureDetector(
                  onTap: _copyOutput,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.copy, size: 16, color: _accentColor),
                        const SizedBox(width: 4),
                        Text(
                          '复制',
                          style: QTextStyles.labelSmall.copyWith(
                            color: _accentColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: _accentColor.withValues(alpha: 0.1)),
            ),
            child: SelectableText(
              _output.isEmpty ? '转换结果将显示在这里' : _output,
              style: QTextStyles.bodyLarge.copyWith(
                color: _output.isEmpty ? theme.textHint : theme.textPrimary,
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
