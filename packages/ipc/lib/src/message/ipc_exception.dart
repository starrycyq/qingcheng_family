/// IPC 异常定义
library;

/// IPC 通信异常基类
class IpcException implements Exception {
  const IpcException(this.message, {this.code, this.originalError});

  final String message;
  final String? code;
  final Object? originalError;

  @override
  String toString() => 'IpcException(${code ?? "UNKNOWN"}): $message';
}

/// 目标应用未安装
class IpcTargetNotInstalledException extends IpcException {
  const IpcTargetNotInstalledException(String appId)
    : super('目标应用未安装: $appId', code: 'TARGET_NOT_INSTALLED');
}

/// 调用超时
class IpcTimeoutException extends IpcException {
  const IpcTimeoutException(String appId, String method)
    : super('调用超时: [$appId:$method]', code: 'TIMEOUT');
}

/// 目标能力不存在
class IpcCapabilityNotFoundException extends IpcException {
  const IpcCapabilityNotFoundException(String capabilityId)
    : super('能力不存在: $capabilityId', code: 'CAPABILITY_NOT_FOUND');
}

/// 目标应用拒绝访问
class IpcAccessException extends IpcException {
  const IpcAccessException(String appId, String reason)
    : super('访问被拒绝: $appId - $reason', code: 'ACCESS_DENIED');
}

/// 序列化/反序列化失败
class IpcSerializationException extends IpcException {
  const IpcSerializationException(String detail, {Object? cause})
    : super(
        '序列化错误: $detail',
        code: 'SERIALIZATION_ERROR',
        originalError: cause,
      );
}
