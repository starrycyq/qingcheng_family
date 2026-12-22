/// 清诚商业 错误类型
enum BusinessErrorType {
  network,
  api,
  authentication,
  rateLimit,
  timeout,
  unknown,
}

/// 清诚商业 自定义错误
class BusinessError implements Exception {
  final String message;
  final BusinessErrorType type;
  final String? details;
  final int? statusCode;

  BusinessError({
    required this.message,
    required this.type,
    this.details,
    this.statusCode,
  });

  @override
  String toString() {
    final buffer = StringBuffer(message);
    if (details != null) {
      buffer.write('\n\n详情: $details');
    }
    if (statusCode != null) {
      buffer.write('\n状态码: $statusCode');
    }
    return buffer.toString();
  }

  /// 从通用异常创建
  factory BusinessError.fromException(Exception exception) {
    return BusinessError(
      message: exception.toString().replaceAll('Exception: ', ''),
      type: BusinessErrorType.unknown,
      details: exception.runtimeType.toString(),
    );
  }
}