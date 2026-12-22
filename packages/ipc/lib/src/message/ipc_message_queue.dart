/// SharedPreferences 消息队列
///
/// 核心机制：利用 SharedUserId 让所有家族应用共享同一 SharedPreferences 文件，
/// 通过约定好的 key 格式实现请求/响应的消息传递。
///
/// 存储结构：
/// - `ipc_req_{targetApp}` → JSON数组，存放发给该应用的请求
/// - `ipc_resp_{requestId}` → JSON字符串，存放单个请求的响应
/// - `ipc_evt_{type}` → JSON数组，存放该类型的事件
/// - `ipc_reg_{appId}` → JSON字符串，应用注册信息
/// - `ipc_cursor_{targetApp}` → int，该应用最后消费的请求时间戳
library;

import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// SharedPreferences 消息队列
class IpcMessageQueue {
  IpcMessageQueue();

  static SharedPreferences? _prefs;

  /// 请求过期时间（5分钟）
  static const _requestExpiryMs = 5 * 60 * 1000;

  /// 响应过期时间（10分钟）
  static const _responseExpiryMs = 10 * 60 * 1000;

  /// 事件过期时间（5分钟）
  static const _eventExpiryMs = 5 * 60 * 1000;

  /// 获取共享 SharedPreferences 实例
  ///
  /// 使用 SharedUserId 后，所有应用可以读写同一 SharedPreferences 文件。
  /// 这里直接使用默认实例，因为 Flutter shared_preferences 插件
  /// 在 SharedUserId 环境下自动共享数据。
  Future<SharedPreferences> _getPrefs() async {
    return _prefs ??= await SharedPreferences.getInstance();
  }

  // ============================================================
  // 请求队列
  // ============================================================

  /// 发送请求到目标应用的队列
  Future<void> pushRequest(
    String targetApp,
    Map<String, dynamic> requestJson,
  ) async {
    final prefs = await _getPrefs();
    final key = 'ipc_req_$targetApp';
    final queue = _readJsonList(prefs, key);
    queue.add(requestJson);
    // 清理过期请求
    _cleanExpiredRequests(queue);
    await prefs.setString(key, jsonEncode(queue));
  }

  /// 读取目标应用的请求队列（游标式，无竞态条件）
  ///
  /// 使用时间戳游标 `ipc_cursor_{targetApp}` 追踪已消费位置，
  /// 只返回游标之后的新请求。不再删除已消费请求，由过期清理负责回收。
  /// 彻底消除"读取后清空"的跨进程并发窗口。
  Future<List<Map<String, dynamic>>> pollRequests(String targetApp) async {
    final prefs = await _getPrefs();
    final key = 'ipc_req_$targetApp';
    final cursorKey = 'ipc_cursor_$targetApp';
    final queue = _readJsonList(prefs, key);
    if (queue.isEmpty) return [];

    // 获取游标：上次消费到的最大时间戳
    final lastCursor = prefs.getInt(cursorKey) ?? 0;

    // 过滤出游标之后的新请求
    var maxSeen = lastCursor;
    final newRequests = <Map<String, dynamic>>[];
    for (final req in queue) {
      final createdAt = req['createdAt'] as int? ?? 0;
      if (createdAt > lastCursor) {
        newRequests.add(req);
        if (createdAt > maxSeen) maxSeen = createdAt;
      }
    }

    // 更新游标，确保下次不会重复消费
    if (newRequests.isNotEmpty) {
      await prefs.setInt(cursorKey, maxSeen);
    }

    // 清理过期请求（独立于消费逻辑，不影响并发安全）
    _cleanExpiredRequests(queue);
    if (queue.length != _readJsonList(prefs, key).length) {
      await prefs.setString(key, jsonEncode(queue));
    }

    return newRequests;
  }

  /// 读取但不清空请求队列（窥视模式，用于检查是否有新请求）
  Future<List<Map<String, dynamic>>> peekRequests(String targetApp) async {
    final prefs = await _getPrefs();
    final key = 'ipc_req_$targetApp';
    return _readJsonList(prefs, key).cast<Map<String, dynamic>>();
  }

  // ============================================================
  // 响应存储
  // ============================================================

  /// 写入响应
  Future<void> setResponse(
    String requestId,
    Map<String, dynamic> responseJson,
  ) async {
    final prefs = await _getPrefs();
    final key = 'ipc_resp_$requestId';
    await prefs.setString(key, jsonEncode(responseJson));
  }

  /// 读取响应（消费式，读取后删除）
  Future<Map<String, dynamic>?> consumeResponse(String requestId) async {
    final prefs = await _getPrefs();
    final key = 'ipc_resp_$requestId';
    final raw = prefs.getString(key);
    if (raw == null) return null;
    // 消费后删除
    await prefs.remove(key);
    try {
      return Map<String, dynamic>.from(jsonDecode(raw) as Map);
    } catch (e) {
      debugPrint('[IpcMessageQueue] 解析响应JSON失败: $e');
      return null;
    }
  }

  /// 检查响应是否存在（不消费）
  Future<bool> hasResponse(String requestId) async {
    final prefs = await _getPrefs();
    return prefs.containsKey('ipc_resp_$requestId');
  }

  // ============================================================
  // 事件存储
  // ============================================================

  /// 发布事件
  Future<void> pushEvent(
    String eventType,
    Map<String, dynamic> eventJson,
  ) async {
    final prefs = await _getPrefs();
    final key = 'ipc_evt_$eventType';
    final queue = _readJsonList(prefs, key);
    queue.add(eventJson);
    // 保留最近 100 条事件，清理过期的
    _cleanExpiredEvents(queue);
    if (queue.length > 100) {
      queue.removeRange(0, queue.length - 100);
    }
    await prefs.setString(key, jsonEncode(queue));
  }

  /// 读取事件（消费式）
  Future<List<Map<String, dynamic>>> pollEvents(
    String eventType, {
    int? afterTimestamp,
  }) async {
    final prefs = await _getPrefs();
    final key = 'ipc_evt_$eventType';
    final queue = _readJsonList(prefs, key);

    if (afterTimestamp != null) {
      return queue
          .where((e) => (e['timestamp_ms'] as int? ?? 0) > afterTimestamp)
          .cast<Map<String, dynamic>>()
          .toList();
    }

    // 消费后清空
    await prefs.remove(key);
    return queue.cast<Map<String, dynamic>>();
  }

  // ============================================================
  // 应用注册信息
  // ============================================================

  /// 注册应用信息
  Future<void> registerApp(String appId, Map<String, dynamic> appInfo) async {
    final prefs = await _getPrefs();
    final key = 'ipc_reg_$appId';
    await prefs.setString(key, jsonEncode(appInfo));
  }

  /// 注销应用
  Future<void> unregisterApp(String appId) async {
    final prefs = await _getPrefs();
    await prefs.remove('ipc_reg_$appId');
  }

  /// 获取所有已注册应用
  Future<Map<String, Map<String, dynamic>>> getAllRegistrations() async {
    final prefs = await _getPrefs();
    final result = <String, Map<String, dynamic>>{};

    for (final key in prefs.getKeys()) {
      if (!key.startsWith('ipc_reg_')) continue;
      final appId = key.substring(8); // 去掉 'ipc_reg_'
      final raw = prefs.getString(key);
      if (raw == null) continue;
      try {
        result[appId] = Map<String, dynamic>.from(jsonDecode(raw) as Map);
      } catch (e) {
        debugPrint('[IpcMessageQueue] 跳过损坏的注册数据 $appId: $e');
      }
    }
    return result;
  }

  // ============================================================
  // 清理
  // ============================================================

  /// 清理所有过期的 IPC 数据
  Future<void> cleanExpired() async {
    final prefs = await _getPrefs();
    final now = DateTime.now().millisecondsSinceEpoch;

    for (final key in prefs.getKeys().toList()) {
      if (key.startsWith('ipc_resp_')) {
        // 检查响应是否过期
        final raw = prefs.getString(key);
        if (raw == null) continue;
        try {
          final map = jsonDecode(raw) as Map<String, dynamic>;
          final createdAt = map['createdAt'] as int? ?? 0;
          if (now - createdAt > _responseExpiryMs) {
            await prefs.remove(key);
          }
        } catch (e) {
          debugPrint('[IpcMessageQueue] 清理过期响应 $key 时解析失败: $e');
          await prefs.remove(key);
        }
      }
    }
  }

  /// 清理所有 IPC 数据（调试用）
  Future<void> cleanAll() async {
    final prefs = await _getPrefs();
    for (final key in prefs.getKeys().toList()) {
      if (key.startsWith('ipc_')) {
        await prefs.remove(key);
      }
    }
  }

  /// 重置指定应用的消费游标（调试/测试用）
  Future<void> resetCursor(String targetApp) async {
    final prefs = await _getPrefs();
    await prefs.remove('ipc_cursor_$targetApp');
  }

  // ============================================================
  // 工具方法
  // ============================================================

  List<Map<String, dynamic>> _readJsonList(
    SharedPreferences prefs,
    String key,
  ) {
    final raw = prefs.getString(key);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List;
      return list.cast<Map<String, dynamic>>();
    } catch (e) {
      debugPrint('[IpcMessageQueue] 解析队列 $key 失败: $e');
      return [];
    }
  }

  void _cleanExpiredRequests(List<Map<String, dynamic>> queue) {
    final now = DateTime.now().millisecondsSinceEpoch;
    queue.removeWhere((item) {
      final createdAt = item['createdAt'] as int? ?? 0;
      return now - createdAt > _requestExpiryMs;
    });
  }

  void _cleanExpiredEvents(List<Map<String, dynamic>> queue) {
    final now = DateTime.now().millisecondsSinceEpoch;
    queue.removeWhere((item) {
      final ts = item['timestamp_ms'] as int? ?? 0;
      return now - ts > _eventExpiryMs;
    });
  }

  /// 生成唯一请求ID
  static String generateId() {
    final ts = DateTime.now().millisecondsSinceEpoch;
    final random = Random();
    final suffix = random.nextInt(999999).toString().padLeft(6, '0');
    return 'req_${ts}_$suffix';
  }
}
