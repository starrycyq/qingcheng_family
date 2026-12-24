/// IPC 客户端 - 向其他应用发起跨进程调用
///
/// 通过 IpcMessageQueue（SharedPreferences）向目标应用发送请求，
/// 轮询等待响应结果。
library;

import 'dart:async';

import 'package:flutter/foundation.dart';

import '../message/ipc_exception.dart';
import '../message/ipc_message.dart';
import '../message/ipc_message_queue.dart';

/// IPC 客户端
///
/// 每个应用持有一个 IpcClient 实例，用于向家族内其他应用发起能力调用。
///
/// 通信流程：
/// 1. 构造 IpcRequest → 写入 SharedPreferences `ipc_req_{targetApp}` 队列
/// 2. 轮询 SharedPreferences `ipc_resp_{requestId}` 等待响应
/// 3. 目标应用的 IpcServer 读取请求 → 执行 → 写入响应
///
/// ```dart
/// final client = IpcClient(appId: 'brain');
/// final response = await client.call('quicksearch', 'search', params: {'query': '天气'});
/// ```
class IpcClient {
  IpcClient({required this.appId, required this.packageName});

  /// 当前应用ID
  final String appId;

  /// 当前应用 packageName
  final String packageName;

  final _queue = IpcMessageQueue();

  /// 轮询退避参数
  static const _initialPollMs = 50;
  static const _maxPollMs = 1000;
  static const _backoffFactor = 1.5;

  /// 发起跨进程能力调用
  ///
  /// [targetApp] 目标应用ID
  /// [method] 能力方法名
  /// [params] 调用参数
  /// [timeout] 超时时间，默认30秒
  Future<IpcResponse> call(
    String targetApp,
    String method, {
    Map<String, dynamic> params = const {},
    Duration timeout = const Duration(seconds: 30),
  }) async {
    // 初始化 ContentProvider 通信
    await _queue.init();
    _queue.registerAppPackage(appId, packageName);

    final request = IpcRequest(
      id: IpcMessageQueue.generateId(),
      targetApp: targetApp,
      method: method,
      callerApp: appId,
      params: params,
    );

    // 1. 写入请求队列
    await _queue.pushRequest(targetApp, {
      'id': request.id,
      'targetApp': targetApp,
      'method': method,
      'callerApp': appId,
      'params': request.params,
      'createdAt': request.createdAt,
    });
    debugPrint('[IpcClient] 请求已写入: $targetApp.$method id=${request.id}');

    // 2. 指数退避轮询等待响应
    final deadline = DateTime.now().add(timeout);
    var delayMs = _initialPollMs;
    while (DateTime.now().isBefore(deadline)) {
      final responseJson = await _queue.consumeResponse(request.id);
      if (responseJson != null) {
        return IpcResponse(
          requestId: responseJson['requestId'] as String? ?? request.id,
          success: responseJson['success'] as bool? ?? false,
          data: responseJson['data'],
          error: responseJson['error'] as String?,
        );
      }
      await Future<void>.delayed(Duration(milliseconds: delayMs));
      delayMs = (delayMs * _backoffFactor).round().clamp(0, _maxPollMs);
    }

    // 3. 超时
    throw IpcTimeoutException(targetApp, method);
  }

  /// 批量链式调用（顺序执行，前一个结果可注入后一个）
  ///
  /// 参数中使用 `$previous` 标记需要注入上一次调用结果的字段。
  Future<List<IpcResponse>> callChain(
    List<({String targetApp, String method, Map<String, dynamic> params})>
    calls, {
    Duration timeout = const Duration(seconds: 30),
  }) async {
    final results = <IpcResponse>[];
    var previousData = <String, dynamic>{};

    for (final call in calls) {
      final mergedParams = {...call.params};
      if (mergedParams.containsKey('\$previous')) {
        mergedParams['previousResult'] = previousData;
        mergedParams.remove('\$previous');
      }

      final response = await this.call(
        call.targetApp,
        call.method,
        params: mergedParams,
        timeout: timeout,
      );
      results.add(response);

      if (!response.success) break;
      if (response.data is Map) {
        previousData = Map<String, dynamic>.from(response.data as Map);
      } else if (response.data != null) {
        previousData = {'result': response.data};
      }
    }
    return results;
  }

  /// 检查目标应用是否已注册
  Future<bool> isAppInstalled(String targetApp) async {
    final registrations = await _queue.getAllRegistrations();
    return registrations.containsKey(targetApp);
  }

  /// 获取目标应用注册信息
  Future<Map<String, dynamic>?> getAppInfo(String targetApp) async {
    final registrations = await _queue.getAllRegistrations();
    return registrations[targetApp];
  }
}
