/// AI响应模型 - 统一定义
class AIResponse {
  final bool success;
  final String content;
  final String? error;
  final int? tokenCount;
  final bool isStream;
  
  const AIResponse({
    required this.success,
    required this.content,
    this.error,
    this.tokenCount,
    this.isStream = false,
  });
  
  /// 创建成功响应
  factory AIResponse.success(String content, {int? tokenCount, bool isStream = false}) {
    return AIResponse(
      success: true,
      content: content,
      tokenCount: tokenCount,
      isStream: isStream,
    );
  }
  
  /// 创建失败响应
  factory AIResponse.error(String error) {
    return AIResponse(
      success: false,
      content: '',
      error: error,
      isStream: false,
    );
  }
}
