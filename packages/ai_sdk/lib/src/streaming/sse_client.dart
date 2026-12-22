/// SSE客户端工具
///
/// 用于解析Server-Sent Events流式响应
class SseClient {
  SseClient._();

  /// 解析SSE行
  static Iterable<MapEntry<String, String>> parseSseLines(String chunk) sync* {
    final lines = chunk.split('\n');
    for (final line in lines) {
      final trimmed = line.trim();
      if (trimmed.isEmpty) continue;
      if (trimmed.startsWith('data:')) {
        final data = trimmed.substring(5).trim();
        if (data == '[DONE]') continue;
        yield MapEntry('data', data);
      } else if (trimmed.startsWith('event:')) {
        final event = trimmed.substring(6).trim();
        yield MapEntry('event', event);
      }
    }
  }
}
