/// 文本格式化工具类
class TextFormatter {
  /// 将文本转为粗体 Markdown
  static String bold(String text) => '**$text**';

  /// 将文本转为斜体 Markdown
  static String italic(String text) => '*$text*';

  /// 将文本转为代码 Markdown
  static String code(String text) => '`$text`';

  /// 将文本转为标题 Markdown
  static String heading(String text, {int level = 2}) => '${'#' * level} $text';

  /// 将文本转为引用 Markdown
  static String quote(String text) => '> $text';

  /// 将文本转为列表项 Markdown
  static String bulletList(String text) => '- $text';

  /// 将文本转为编号列表 Markdown
  static String numberedList(String text, int number) => '$number. $text';

  /// 清除 Markdown 格式
  static String clearFormatting(String text) {
    return text
        .replaceAll(RegExp(r'\*\*(.*?)\*\*'), r'$1')
        .replaceAll(RegExp(r'\*(.*?)\*'), r'$1')
        .replaceAll(RegExp(r'`(.*?)`'), r'$1')
        .replaceAll(RegExp(r'^#{1,6}\s*', multiLine: true), '')
        .replaceAll(RegExp(r'^>\s*', multiLine: true), '')
        .replaceAll(RegExp(r'^[-*]\s*', multiLine: true), '')
        .replaceAll(RegExp(r'^\d+\.\s*', multiLine: true), '');
  }

  /// 在光标位置插入文本
  static TextEditResult insertAtCursor(
    String text,
    CursorSelection selection,
    String insert, {
    String? suffix,
  }) {
    final newText =
        text.substring(0, selection.start) +
        insert +
        (suffix ?? '') +
        text.substring(selection.end);

    final newCursorPosition = selection.start + insert.length;

    return TextEditResult(
      text: newText,
      selection: CursorSelection.collapsed(offset: newCursorPosition),
    );
  }

  /// 包裹选中的文本
  static TextEditResult wrapSelection(
    String text,
    CursorSelection selection,
    String prefix, {
    String? suffix,
    String defaultText = '',
  }) {
    final selectedText = selection.isCollapsed
        ? defaultText
        : text.substring(selection.start, selection.end);

    final newText =
        text.substring(0, selection.start) +
        prefix +
        selectedText +
        (suffix ?? prefix) +
        text.substring(selection.end);

    final newCursorPosition =
        selection.start +
        prefix.length +
        (selection.isCollapsed ? 0 : selectedText.length);

    return TextEditResult(
      text: newText,
      selection: CursorSelection.collapsed(offset: newCursorPosition),
    );
  }

  /// 在行首插入前缀
  static TextEditResult insertAtLineStart(
    String text,
    CursorSelection selection,
    String prefix,
  ) {
    final lineStart = text.lastIndexOf('\n', selection.start - 1) + 1;
    final newText =
        text.substring(0, lineStart) + prefix + text.substring(lineStart);

    return TextEditResult(
      text: newText,
      selection: CursorSelection.collapsed(
        offset: selection.start + prefix.length,
      ),
    );
  }

  /// 转换选中文本大小写
  static TextEditResult transformSelection(
    String text,
    CursorSelection selection,
    String Function(String) transformer,
  ) {
    if (selection.isCollapsed) {
      return TextEditResult(text: text, selection: selection);
    }

    final selectedText = text.substring(selection.start, selection.end);
    final newText =
        text.substring(0, selection.start) +
        transformer(selectedText) +
        text.substring(selection.end);

    return TextEditResult(text: newText, selection: selection);
  }
}

/// 文本编辑结果
class TextEditResult {
  final String text;
  final CursorSelection selection;

  const TextEditResult({required this.text, required this.selection});
}

/// 光标选择范围
class CursorSelection {
  final int start;
  final int end;
  final bool isCollapsed;

  const CursorSelection({
    required this.start,
    required this.end,
    this.isCollapsed = false,
  });

  const CursorSelection.collapsed({required int offset})
    : start = offset,
      end = offset,
      isCollapsed = true;

  CursorSelection copyWith({int? start, int? end}) {
    return CursorSelection(
      start: start ?? this.start,
      end: end ?? this.end,
      isCollapsed: (start ?? this.start) == (end ?? this.end),
    );
  }
}
