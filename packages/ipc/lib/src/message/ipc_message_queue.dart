/// 共享文件消息队列
///
/// 核心机制：所有家族应用读写同一个共享 JSON 文件（app external storage 下），
/// 通过约定好的 key 格式实现请求/响应的消息传递。
///
/// 解决 SharedPreferences 按 package 分文件、跨 app 读不到的问题。
///
/// 存储结构（单个 JSON 文件）：
/// - `ipc_req_{targetApp}` → JSON数组，存放发给该应用的请求
/// - `ipc_resp_{requestId}` → JSON字符串，存放单个请求的响应
/// - `ipc_evt_{type}` → JSON数组，存放该类型的事件
/// - `ipc_reg_{appId}` → JSON字符串，应用注册信息
/// - `ipc_cursor_{targetApp}` → int，该应用最后消费的请求时间戳
library;

import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:flutter/foundation.dart';

/// 共享文件消息队列
class IpcMessageQueue {
  IpcMessageQueue();

  static File? _file;

  /// 请求过期时间（5分钟）
  static const _requestExpiryMs = 5 * 60 * 1000;

  /// 响应过期时间（10分钟）
  static const _responseExpiryMs = 10 * 60 * 1000;

  /// 事件过期时间（5分钟）
  static const _eventExpiryMs = 5 * 60 * 1000;

  /// 共享 JSON 文件（sharedUserId 内部数据目录，所有 app 读写同一个绝对路径）
  ///
  /// sharedUserId="com.qingcheng.shared"，所有 app 的数据目录都是
  /// /data/data/com.qingcheng.shared/，同 UID 可直接读写。
  /// 不用 external storage（scoped storage 限制），不用 MANAGE_EXTERNAL_STORAGE。
  static const _filePath = '/data/data/com.qingcheng.shared/qingcheng_ipc.json';

  /// 获取共享文件
  ///
  /// 用公共外部存储绝对路径（/storage/emulated/0/），所有 app 同 UID 可读写。
  /// 不用 getExternalStorageDirectory()——它返回各 app 自己的 Android/data/<package>/ 路径。
  Future<File> _getFile() async {
    if (_file != null) return _file!;
    _file = File(_filePath);
    // 确保文件存在
    if (!_file!.existsSync()) {
      await _file!.writeAsString('{}');
    }
    return _file!;
  }

  /// 读取整个 JSON map
  Future<Map<String, dynamic>> _readAll() async {
    final f = await _getFile();
    try {
      final raw = await f.readAsString();
      if (raw.isEmpty) return {};
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return {};
    }
  }

  /// 写回整个 JSON map
  Future<void> _writeAll(Map<String, dynamic> data) async {
    final f = await _getFile();
    await f.writeAsString(jsonEncode(data), flush: true);
  }

  // ============================================================
  // 请求队列
  // ============================================================

  /// 发送请求到目标应用的队列
  Future<void> pushRequest(
    String targetApp,
    Map<String, dynamic> requestJson,
  ) async {
    final all = await _readAll();
    final key = 'ipc_req_$targetApp';
    final queue = (all[key] as List?)?.map((e) => e as Map<String, dynamic>).toList() ?? [];
    queue.add(requestJson);
    _cleanExpiredRequests(queue);
    all[key] = queue;
    await _writeAll(all);
  }

  /// 读取并消费目标应用的请求
  Future<List<Map<String, dynamic>>> pollRequests(
    String targetApp, {
    int? afterTimestamp,
  }) async {
    final all = await _readAll();
    final key = 'ipc_req_$targetApp';
    final queue = (all[key] as List?)?.map((e) => e as Map<String, dynamic>).toList() ?? [];
    if (queue.isEmpty) return [];

    final consumed = queue.where((r) {
      final ts = r['timestamp'] as int? ?? 0;
      return afterTimestamp != null ? ts > afterTimestamp : true;
    }).toList();

    // 从队列移除已消费的
    final remaining = queue.where((r) {
      final ts = r['timestamp'] as int? ?? 0;
      return afterTimestamp != null && ts <= afterTimestamp;
    }).toList();
    all[key] = remaining;
    await _writeAll(all);

    return consumed;
  }

  /// 写入响应
  Future<void> pushResponse(Map<String, dynamic> responseJson) async {
    final all = await _readAll();
    final key = 'ipc_resp_${responseJson['requestId']}';
    all[key] = responseJson;
    await _writeAll(all);
  }

  /// 写入响应（按 requestId + response map）
  Future<void> setResponse(String requestId, Map<String, dynamic> response) async {
    final all = await _readAll();
    all['ipc_resp_$requestId'] = response;
    await _writeAll(all);
  }

  /// 读取响应
  Future<Map<String, dynamic>?> pollResponse(String requestId) async {
    final all = await _readAll();
    final key = 'ipc_resp_$requestId';
    final raw = all[key];
    if (raw == null) return null;
    // 读取后删除
    all.remove(key);
    await _writeAll(all);
    return Map<String, dynamic>.from(raw as Map);
  }

  // ============================================================
  // 事件
  // ============================================================

  /// 推送事件
  Future<void> pushEvent(String type, Map<String, dynamic> eventJson) async {
    final all = await _readAll();
    final key = 'ipc_evt_$type';
    final queue = (all[key] as List?)?.map((e) => e as Map<String, dynamic>).toList() ?? [];
    queue.add(eventJson);
    _cleanExpiredEvents(queue);
    all[key] = queue;
    await _writeAll(all);
  }

  /// 轮询事件
  Future<List<Map<String, dynamic>>> pollEvents(
    String type, {
    int? afterTimestamp,
  }) async {
    final all = await _readAll();
    final key = 'ipc_evt_$type';
    final queue = (all[key] as List?)?.map((e) => e as Map<String, dynamic>).toList() ?? [];
    if (queue.isEmpty) return [];

    final consumed = queue.where((e) {
      final ts = e['timestamp_ms'] as int? ?? 0;
      return afterTimestamp != null ? ts > afterTimestamp : true;
    }).toList();

    final remaining = queue.where((e) {
      final ts = e['timestamp_ms'] as int? ?? 0;
      return afterTimestamp != null && ts <= afterTimestamp;
    }).toList();
    all[key] = remaining;
    await _writeAll(all);

    return consumed;
  }

  // ============================================================
  // 应用注册
  // ============================================================

  /// 生成唯一请求 ID
  static String generateId() {
    final ts = DateTime.now().millisecondsSinceEpoch;
    final r = Random();
    return '${ts}_${r.nextInt(999999)}';
  }

  /// 读取并消费响应（读后删除）
  Future<Map<String, dynamic>?> consumeResponse(String requestId) async {
    return pollResponse(requestId);
  }

  /// 注册应用信息
  Future<void> registerApp(String appId, Map<String, dynamic> appInfo) async {
    final all = await _readAll();
    all['ipc_reg_$appId'] = appInfo;
    await _writeAll(all);
  }

  /// 注销应用
  Future<void> unregisterApp(String appId) async {
    final all = await _readAll();
    all.remove('ipc_reg_$appId');
    await _writeAll(all);
  }

  /// 获取所有已注册应用
  Future<Map<String, Map<String, dynamic>>> getAllRegistrations() async {
    final all = await _readAll();
    final result = <String, Map<String, dynamic>>{};
    for (final key in all.keys) {
      if (!key.startsWith('ipc_reg_')) continue;
      final appId = key.substring(8);
      final raw = all[key];
      if (raw == null) continue;
      try {
        result[appId] = Map<String, dynamic>.from(raw as Map);
      } catch (e) {
        debugPrint('[IpcMessageQueue] 跳过损坏的注册数据 $appId: $e');
      }
    }
    return result;
  }

  // ============================================================
  // 清理过期数据
  // ============================================================

  void _cleanExpiredRequests(List<Map<String, dynamic>> queue) {
    final now = DateTime.now().millisecondsSinceEpoch;
    queue.removeWhere((r) => now - (r['timestamp'] as int? ?? 0) > _requestExpiryMs);
  }

  void _cleanExpiredEvents(List<Map<String, dynamic>> queue) {
    final now = DateTime.now().millisecondsSinceEpoch;
    queue.removeWhere((e) => now - (e['timestamp_ms'] as int? ?? 0) > _eventExpiryMs);
  }
}
