import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:design/design.dart';

/// 解码工具页面 - 解码/编码各种格式
class EncodeScreen extends StatefulWidget {
  const EncodeScreen({super.key});

  @override
  State<EncodeScreen> createState() => _EncodeScreenState();
}

class _EncodeScreenState extends State<EncodeScreen> {
  static const _accentColor = Color(0xFFFF9800);

  static const _modes = [
    ('链接解码', '解码 URL 中的 %E4%B8%AD%E6%96%87 等乱码'),
    ('链接编码', '编码文字为 URL 格式'),
    ('Base64解码', '解码邮件附件名、隐藏信息'),
    ('Base64编码', '编码文字为 Base64'),
    ('十六进制解码', '如颜色代码、调试信息'),
    ('十六进制编码', '将文字转为十六进制'),
    ('摩斯解码', '解码摩斯密码 (.-格式)'),
    ('摩斯编码', '将文字转为摩斯密码'),
  ];

  static const _morseCode = <String, String>{
    'A': '.-',
    'B': '-...',
    'C': '-.-.',
    'D': '-..',
    'E': '.',
    'F': '..-.',
    'G': '--.',
    'H': '....',
    'I': '..',
    'J': '.---',
    'K': '-.-',
    'L': '.-..',
    'M': '--',
    'N': '-.',
    'O': '---',
    'P': '.--.',
    'Q': '--.-',
    'R': '.-.',
    'S': '...',
    'T': '-',
    'U': '..-',
    'V': '...-',
    'W': '.--',
    'X': '-..-',
    'Y': '-.--',
    'Z': '--..',
    '0': '-----',
    '1': '.----',
    '2': '..---',
    '3': '...--',
    '4': '....-',
    '5': '.....',
    '6': '-....',
    '7': '--...',
    '8': '---..',
    '9': '----.',
    ' ': '/',
  };

  static final _morseReverse = _morseCode.map(
    (key, value) => MapEntry(value, key),
  );

  String _input = '';
  String _output = '';
  String _selectedMode = '链接解码';

  String get _modeDescription => _modes
      .firstWhere((m) => m.$1 == _selectedMode, orElse: () => _modes[0])
      .$2;

  void _convert() {
    setState(() {
      _output = _doConvert(_input, _selectedMode);
    });
  }

  String _doConvert(String input, String mode) {
    if (input.isEmpty) return '';
    try {
      switch (mode) {
        case '链接解码':
          return Uri.decodeComponent(input);
        case '链接编码':
          return Uri.encodeComponent(input);
        case 'Base64编码':
          return base64Encode(utf8.encode(input));
        case 'Base64解码':
          return utf8.decode(base64Decode(input));
        case '十六进制解码':
          final hexStr = input.replaceAll(' ', '');
          final bytes = List<int>.generate(hexStr.length ~/ 2, (i) {
            return int.parse(hexStr.substring(i * 2, i * 2 + 2), radix: 16);
          });
          return utf8.decode(bytes);
        case '十六进制编码':
          return utf8
              .encode(input)
              .map((b) => b.toRadixString(16).padLeft(2, '0').toUpperCase())
              .join(' ');
        case '摩斯编码':
          return input
              .toUpperCase()
              .split('')
              .map((c) => _morseCode[c] ?? c)
              .join(' ');
        case '摩斯解码':
          return input
              .split(' ')
              .where((s) => s.isNotEmpty)
              .map((code) => _morseReverse[code] ?? '?')
              .join('');
        default:
          return input;
      }
    } catch (e) {
      return '错误: $e';
    }
  }

  void _showModePicker(QThemeData theme) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        final sheetTheme = QThemeProvider.of(ctx);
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
                    color: sheetTheme.textHint.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                '选择功能',
                style: QTextStyles.titleLarge.copyWith(
                  color: sheetTheme.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              ..._modes.map((mode) {
                final isSelected = mode.$1 == _selectedMode;
                return GestureDetector(
                  onTap: () {
                    setState(() => _selectedMode = mode.$1);
                    Navigator.pop(ctx);
                    _convert();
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
                          : sheetTheme.cardColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected
                            ? _accentColor.withValues(alpha: 0.3)
                            : sheetTheme.textHint.withValues(alpha: 0.08),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                mode.$1,
                                style: QTextStyles.bodyMedium.copyWith(
                                  color: isSelected
                                      ? _accentColor
                                      : sheetTheme.textPrimary,
                                  fontWeight: isSelected
                                      ? FontWeight.w700
                                      : FontWeight.w400,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                mode.$2,
                                style: QTextStyles.labelSmall.copyWith(
                                  color: sheetTheme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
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
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);

    return Scaffold(
      backgroundColor: theme.backgroundColor,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: QAppHeader.gradient(
              icon: Icons.lock_open,
              title: '解码工具',
              subtitle: 'Base64/URL/摩斯密码',
              showBackButton: true,
              iconGradient: const [_accentColor, Color(0xFFFFB74D)],
              backgroundGradient: [
                _accentColor.withValues(alpha: 0.06),
                theme.backgroundColor,
              ],
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 8)),

          // 模式选择
          SliverToBoxAdapter(child: _buildModeSelector(theme)),

          // 提示卡片
          SliverToBoxAdapter(child: _buildHintCard(theme)),

          // 输入区域
          SliverToBoxAdapter(child: _buildInputArea(theme)),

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
            '选择功能',
            style: QTextStyles.bodyMedium.copyWith(
              color: theme.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          GestureDetector(
            onTap: () => _showModePicker(theme),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: theme.surfaceColor,
                borderRadius: QRadii.mdRadius,
                border: Border.all(
                  color: QColors.mediumGray.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      _selectedMode,
                      style: QTextStyles.bodyLarge.copyWith(
                        color: theme.textPrimary,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.expand_more_rounded,
                    color: theme.textSecondary,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHintCard(QThemeData theme) {
    return Padding(
      padding: QSpacing.pagePadding.copyWith(top: 12, bottom: 0),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: _accentColor.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _accentColor.withValues(alpha: 0.12)),
        ),
        child: Text(
          '\u{1F4A1} $_modeDescription',
          style: QTextStyles.bodySmall.copyWith(color: theme.textPrimary),
        ),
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
                '输入',
                style: QTextStyles.bodyMedium.copyWith(
                  color: theme.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () async {
                  final data = await Clipboard.getData(Clipboard.kTextPlain);
                  if (data?.text != null && data!.text!.isNotEmpty) {
                    setState(() => _input = data.text!);
                    _convert();
                  }
                },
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
              if (_input.isNotEmpty)
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _input = '';
                      _output = '';
                    });
                  },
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
            hint: '粘贴要解码/编码的内容',
            maxLines: 5,
            onChanged: (value) {
              _input = value;
              _convert();
            },
          ),
        ],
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
                '结果',
                style: QTextStyles.bodyMedium.copyWith(
                  color: theme.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              if (_output.isNotEmpty)
                GestureDetector(
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: _output));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('已复制到剪贴板'),
                        duration: Duration(seconds: 1),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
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
