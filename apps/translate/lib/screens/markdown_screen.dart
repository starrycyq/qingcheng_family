import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:design/design.dart';

/// 智能排版页面
class MarkdownScreen extends StatefulWidget {
  const MarkdownScreen({super.key});

  @override
  State<MarkdownScreen> createState() => _MarkdownScreenState();
}

class _MarkdownScreenState extends State<MarkdownScreen> {
  static const _accentColor = Color(0xFF2196F3);

  String _input = '';
  String _output = '';

  void _format() {
    final lines = _input.split('\n');
    final result = StringBuffer();
    int i = 0;
    while (i < lines.length) {
      final line = lines[i].trim();
      if (line.isEmpty) {
        result.write('\n');
        i++;
        continue;
      }
      // 数字列表：1. 2. 3. 或 1、 2．等
      final numberMatch = RegExp(r'^(\d+)[\.、．]\s*(.*)').firstMatch(line);
      if (numberMatch != null) {
        result.write('${numberMatch.group(1)}. ${numberMatch.group(2)}\n');
        i++;
        continue;
      }
      // 短横线/点号列表
      if (line.startsWith('-') || line.startsWith('•') || line.startsWith('·')) {
        final content = line
            .replaceFirst(RegExp(r'^[-•·]\s*'), '');
        result.write('- $content\n');
        i++;
        continue;
      }
      // 短行（<20字符，前后有空行）→ 标题
      if (line.length < 20 &&
          i > 0 &&
          lines[i - 1].trim().isEmpty &&
          i + 1 < lines.length &&
          lines[i + 1].trim().isEmpty) {
        result.write('## $line\n\n');
        i++;
        continue;
      }
      // 其他行保持不变
      result.write('$line\n');
      i++;
    }
    setState(() {
      _output = result.toString().trimRight();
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

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);

    return Scaffold(
      backgroundColor: theme.backgroundColor,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: QAppHeader.gradient(
              icon: Icons.article,
              title: '智能排版',
              subtitle: '乱文→整洁Markdown',
              showBackButton: true,
              iconGradient: const [_accentColor, Color(0xFF64B5F6)],
              backgroundGradient: [
                _accentColor.withValues(alpha: 0.06),
                theme.backgroundColor,
              ],
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 8)),

          // 输入区域
          SliverToBoxAdapter(
            child: _buildInputArea(theme),
          ),

          // 输出区域
          SliverToBoxAdapter(
            child: _buildOutputArea(theme),
          ),

          const SliverPadding(padding: EdgeInsets.only(bottom: 32)),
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
                '输入文本',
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
                    setState(() {
                      _input = data.text!;
                    });
                    _format();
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
            hint: '输入乱乱的文本...',
            maxLines: 8,
            onChanged: (value) {
              _input = value;
              _format();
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
                '格式化结果',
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
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: theme.surfaceColor,
              borderRadius: theme.borderRadius,
              border: Border.all(
                color: _accentColor.withValues(alpha: 0.15),
              ),
            ),
            child: _output.isEmpty
                ? Text(
                    '格式化结果将显示在这里',
                    style: QTextStyles.bodyMedium.copyWith(
                      color: theme.textHint,
                    ),
                  )
                : SelectableText(
                    _output,
                    style: QTextStyles.bodyMedium.copyWith(
                      color: theme.textPrimary,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}