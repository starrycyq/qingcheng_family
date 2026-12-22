import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:design/design.dart';
import 'package:lpinyin/lpinyin.dart';
import '../data/pinyin_data.dart';
import '../data/hanzi_data.dart';

/// 拼音工具页面
class PinyinScreen extends StatefulWidget {
  const PinyinScreen({super.key});

  @override
  State<PinyinScreen> createState() => _PinyinScreenState();
}

class _PinyinScreenState extends State<PinyinScreen> {
  static const _accentColor = Color(0xFF009688);

  int _mode = 0; // 0=拼音→汉字, 1=汉字→读音
  String _input = '';

  List<String> get _pinyinResults {
    if (_mode == 0 && _input.trim().isNotEmpty) {
      return pinyinToHanzi(_input);
    }
    return const [];
  }

  String get _fullPinyin {
    if (_mode == 1 && _input.trim().isNotEmpty) {
      return PinyinHelper.getPinyin(_input, separator: ' ');
    }
    return '';
  }

  List<MapEntry<String, String>> get _charPinyinList {
    if (_mode == 1 && _input.trim().isNotEmpty) {
      return _getCharPinyinWithLpinyin(_input);
    }
    return const [];
  }

  List<MapEntry<String, String>> _getCharPinyinWithLpinyin(String text) {
    final result = <MapEntry<String, String>>[];
    for (int i = 0; i < text.length; i++) {
      final char = text[i];
      final pinyinList = PinyinHelper.convertCharToPinyinArray(char);
      final pinyin = pinyinList.isNotEmpty ? pinyinList.first : '';
      if (RegExp(r'[\u4e00-\u9fff]').hasMatch(char)) {
        result.add(MapEntry(char, pinyin));
      }
    }
    return result;
  }

  int get _hanziFoundCount {
    return _charPinyinList.length;
  }

  void _copyToClipboard(String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('已复制到剪贴板'),
        duration: Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
      ),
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
              icon: Icons.auto_fix_high,
              title: '拼音工具',
              subtitle: '拼音↔汉字双向转换',
              showBackButton: true,
              iconGradient: const [_accentColor, Color(0xFF4DB6AC)],
              backgroundGradient: [
                _accentColor.withValues(alpha: 0.06),
                theme.backgroundColor,
              ],
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 8)),

          // 模式切换
          SliverToBoxAdapter(child: _buildModeSwitch(theme)),

          // 输入框
          SliverToBoxAdapter(child: _buildInputArea(theme)),

          // 结果区域
          if (_mode == 0)
            ..._buildPinyinMode(theme)
          else
            ..._buildHanziMode(theme),

          const SliverPadding(padding: EdgeInsets.only(bottom: 32)),
        ],
      ),
    );
  }

  Widget _buildModeSwitch(QThemeData theme) {
    return Padding(
      padding: QSpacing.pagePadding.copyWith(top: 0, bottom: 12),
      child: Row(
        children: [
          Expanded(
            child: _FilterChipButton(
              label: '拼音 → 汉字',
              selected: _mode == 0,
              onTap: () => setState(() {
                _mode = 0;
                _input = '';
              }),
              theme: theme,
              accentColor: _accentColor,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _FilterChipButton(
              label: '汉字 → 读音',
              selected: _mode == 1,
              onTap: () => setState(() {
                _mode = 1;
                _input = '';
              }),
              theme: theme,
              accentColor: _accentColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputArea(QThemeData theme) {
    return Padding(
      padding: QSpacing.pagePadding.copyWith(top: 0, bottom: 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                _mode == 0 ? '输入拼音' : '输入/粘贴汉字',
                style: QTextStyles.bodyMedium.copyWith(
                  color: theme.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              if (_input.isNotEmpty)
                GestureDetector(
                  onTap: () => setState(() => _input = ''),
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
            hint: _mode == 0 ? '如: nihao, woaini' : '粘贴或手写输入要查的字',
            maxLines: 3,
            onChanged: (value) {
              if (_mode == 0) {
                value = value.toLowerCase().replaceAll(RegExp(r'[^a-z\s]'), '');
              }
              setState(() => _input = value);
            },
          ),
        ],
      ),
    );
  }

  List<Widget> _buildPinyinMode(QThemeData theme) {
    if (_input.trim().isNotEmpty) {
      final results = _pinyinResults;
      if (results.isNotEmpty) {
        return [
          const SliverToBoxAdapter(child: SizedBox(height: 16)),
          SliverToBoxAdapter(child: _buildSectionTitle('转换结果', theme)),
          const SliverToBoxAdapter(child: SizedBox(height: 8)),
          SliverPadding(
            padding: QSpacing.pagePadding,
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) =>
                    _buildPinyinResultCard(results[index], theme),
                childCount: results.length,
              ),
            ),
          ),
        ];
      }
    }

    // 示例词条
    return [
      const SliverToBoxAdapter(child: SizedBox(height: 16)),
      SliverToBoxAdapter(child: _buildSectionTitle('试试这些', theme)),
      const SliverToBoxAdapter(child: SizedBox(height: 8)),
      SliverPadding(
        padding: QSpacing.pagePadding,
        sliver: _buildPinyinExamples(theme),
      ),
    ];
  }

  Widget _buildPinyinResultCard(String result, QThemeData theme) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.textHint.withValues(alpha: 0.06)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              result,
              style: QTextStyles.headlineSmall.copyWith(
                color: _accentColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          GestureDetector(
            onTap: () => _copyToClipboard(result),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Icon(Icons.copy, size: 20, color: theme.textSecondary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPinyinExamples(QThemeData theme) {
    const examples = [
      ('nihao', '你好'),
      ('woaini', '我爱你'),
      ('zhuangb', '装逼'),
      ('chifanlema', '吃饭了吗'),
      ('wanan', '晚安'),
    ];

    return SliverList(
      delegate: SliverChildBuilderDelegate((context, index) {
        final (py, han) = examples[index];
        return GestureDetector(
          onTap: () => setState(() => _input = py),
          child: Container(
            margin: const EdgeInsets.only(bottom: 4),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: theme.textHint.withValues(alpha: 0.06)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    py,
                    style: QTextStyles.bodyLarge.copyWith(
                      color: theme.textSecondary,
                    ),
                  ),
                ),
                Text(
                  '→',
                  style: QTextStyles.bodyLarge.copyWith(
                    color: theme.textSecondary,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  han,
                  style: QTextStyles.bodyLarge.copyWith(
                    color: _accentColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        );
      }, childCount: examples.length),
    );
  }

  List<Widget> _buildHanziMode(QThemeData theme) {
    if (_input.trim().isNotEmpty) {
      final results = _charPinyinList;
      return [
        const SliverToBoxAdapter(child: SizedBox(height: 16)),
        // 全文本拼音
        SliverToBoxAdapter(
          child: Padding(
            padding: QSpacing.pagePadding.copyWith(bottom: 0),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: _accentColor.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _accentColor.withValues(alpha: 0.15)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.record_voice_over,
                        size: 16,
                        color: _accentColor,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '完整拼音',
                        style: QTextStyles.labelSmall.copyWith(
                          color: _accentColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: () => _copyToClipboard(_fullPinyin),
                        child: Icon(
                          Icons.copy,
                          size: 16,
                          color: theme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SelectableText(
                    _fullPinyin,
                    style: QTextStyles.titleMedium.copyWith(
                      color: _accentColor,
                      fontWeight: FontWeight.w600,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 16)),
        SliverToBoxAdapter(
          child: Padding(
            padding: QSpacing.pagePadding.copyWith(bottom: 0),
            child: Row(
              children: [
                Text(
                  '逐字拼音',
                  style: QTextStyles.bodyMedium.copyWith(
                    color: theme.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                Text(
                  '${results.length} 个汉字',
                  style: QTextStyles.bodySmall.copyWith(
                    color: theme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 8)),
        SliverPadding(
          padding: QSpacing.pagePadding,
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) => _buildHanziResultCard(results[index], theme),
              childCount: results.length,
            ),
          ),
        ),
      ];
    }

    // 难读字示例
    return [
      const SliverToBoxAdapter(child: SizedBox(height: 16)),
      SliverToBoxAdapter(child: _buildSectionTitle('试试这些难读字', theme)),
      const SliverToBoxAdapter(child: SizedBox(height: 8)),
      SliverPadding(
        padding: QSpacing.pagePadding,
        sliver: _buildHanziExamples(theme),
      ),
    ];
  }

  Widget _buildHanziResultCard(
    MapEntry<String, String> entry,
    QThemeData theme,
  ) {
    final char = entry.key;
    final pinyin = entry.value;
    final hanziInfo = hanziDict[char];

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.textHint.withValues(alpha: 0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                char,
                style: QTextStyles.headlineMedium.copyWith(
                  color: _accentColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: _accentColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  pinyin.isNotEmpty ? pinyin : '?',
                  style: QTextStyles.titleMedium.copyWith(
                    color: _accentColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () => _copyToClipboard(pinyin),
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Icon(Icons.copy, size: 20, color: theme.textSecondary),
                ),
              ),
            ],
          ),
          if (hanziInfo != null) ...[
            const SizedBox(height: 8),
            Text(
              hanziInfo.meaning,
              style: QTextStyles.bodyMedium.copyWith(color: theme.textPrimary),
            ),
            if (hanziInfo.example.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                '例：${hanziInfo.example}',
                style: QTextStyles.bodySmall.copyWith(
                  color: theme.textSecondary,
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildHanziExamples(QThemeData theme) {
    const examples = [
      ('饕餮', 'tāo tiè - 贪吃怪兽'),
      ('耄耋', 'mào dié - 八九十岁'),
      ('魑魅魍魉', 'chī mèi wǎng liǎng'),
      ('蚌埠', 'bèng bù - 安徽地名'),
    ];

    return SliverList(
      delegate: SliverChildBuilderDelegate((context, index) {
        final (chars, pinyin) = examples[index];
        return GestureDetector(
          onTap: () => setState(() => _input = chars),
          child: Container(
            margin: const EdgeInsets.only(bottom: 4),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: theme.textHint.withValues(alpha: 0.06)),
            ),
            child: Row(
              children: [
                Text(
                  chars,
                  style: QTextStyles.titleMedium.copyWith(
                    color: theme.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    pinyin,
                    style: QTextStyles.bodyMedium.copyWith(
                      color: theme.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }, childCount: examples.length),
    );
  }

  Widget _buildSectionTitle(String title, QThemeData theme) {
    return Padding(
      padding: QSpacing.pagePadding.copyWith(bottom: 0),
      child: Text(
        title,
        style: QTextStyles.bodyMedium.copyWith(
          color: theme.textPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// 类似 Material FilterChip 的切换按钮
class _FilterChipButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final QThemeData theme;
  final Color accentColor;

  const _FilterChipButton({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.theme,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected
              ? accentColor.withValues(alpha: 0.12)
              : theme.cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected
                ? accentColor
                : theme.textHint.withValues(alpha: 0.15),
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: QTextStyles.labelLarge.copyWith(
            color: selected ? accentColor : theme.textSecondary,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}
