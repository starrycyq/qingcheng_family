/// IPC 消息协议定义
///
/// 纯 Dart 序列化，基于 SharedPreferences 存储的 JSON 字符串格式。
/// 所有消息通过 SharedUserId 共享的 SharedPreferences 文件传递。
library;

import 'dart:convert';

// ============================================================
// 请求 / 响应
// ============================================================

/// 跨进程能力调用请求
class IpcRequest {
  IpcRequest({
    required this.id,
    required this.targetApp,
    required this.method,
    required this.callerApp,
    this.params = const {},
  });

  /// 请求唯一ID
  final String id;

  /// 目标应用ID，如 "brain", "quicksearch"
  final String targetApp;

  /// 调用方法名，如 "ask", "search"
  final String method;

  /// 调用方应用ID
  final String callerApp;

  /// 调用参数
  final Map<String, dynamic> params;

  /// 标准能力标识符 [app:method]
  String get capabilityId => '[$targetApp:$method]';

  /// 创建时间戳（毫秒）
  final int createdAt = DateTime.now().millisecondsSinceEpoch;

  /// 序列化为 JSON 字符串（存入 SharedPreferences）
  String toJson() => jsonEncode({
    'id': id,
    'targetApp': targetApp,
    'method': method,
    'callerApp': callerApp,
    'params': params,
    'createdAt': createdAt,
  });

  /// 从 JSON 字符串反序列化
  factory IpcRequest.fromJson(String jsonStr) {
    final map = jsonDecode(jsonStr) as Map<String, dynamic>;
    return IpcRequest(
      id: map['id'] as String,
      targetApp: map['targetApp'] as String,
      method: map['method'] as String,
      callerApp: map['callerApp'] as String,
      params: Map<String, dynamic>.from(map['params'] as Map? ?? {}),
    );
  }
}

/// 跨进程能力调用响应
class IpcResponse {
  const IpcResponse({
    required this.requestId,
    required this.success,
    this.data,
    this.error,
  });

  final String requestId;
  final bool success;
  final dynamic data;
  final String? error;

  const IpcResponse.ok(this.requestId, [this.data])
    : success = true,
      error = null;

  const IpcResponse.fail(this.requestId, this.error)
    : success = false,
      data = null;

  /// 序列化为 JSON 字符串
  String toJson() => jsonEncode({
    'requestId': requestId,
    'success': success,
    'data': data,
    'error': error,
  });

  /// 从 JSON 字符串反序列化
  factory IpcResponse.fromJson(String jsonStr) {
    final map = jsonDecode(jsonStr) as Map<String, dynamic>;
    return IpcResponse(
      requestId: map['requestId'] as String,
      success: map['success'] as bool,
      data: map['data'],
      error: map['error'] as String?,
    );
  }

  @override
  String toString() => success
      ? 'IpcResponse.ok($requestId)'
      : 'IpcResponse.fail($requestId, $error)';
}

// ============================================================
// 事件
// ============================================================

/// 跨进程事件消息
class IpcEvent {
  IpcEvent({
    required this.type,
    required this.sourceApp,
    this.data = const {},
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  /// 事件类型，如 "water_recorded", "expense_added"
  final String type;

  /// 发送方应用ID
  final String sourceApp;

  /// 事件数据
  final Map<String, dynamic> data;

  /// 事件时间戳
  final DateTime timestamp;

  /// 序列化为 JSON 字符串
  String toJson() => jsonEncode({
    'type': type,
    'sourceApp': sourceApp,
    'data': data,
    'timestamp': timestamp.toIso8601String(),
  });

  /// 从 JSON 字符串反序列化
  factory IpcEvent.fromJson(String jsonStr) {
    final map = jsonDecode(jsonStr) as Map<String, dynamic>;
    return IpcEvent(
      type: map['type'] as String,
      sourceApp: map['sourceApp'] as String,
      data: Map<String, dynamic>.from(map['data'] as Map? ?? {}),
      timestamp: map['timestamp'] != null
          ? DateTime.parse(map['timestamp'] as String)
          : DateTime.now(),
    );
  }
}
