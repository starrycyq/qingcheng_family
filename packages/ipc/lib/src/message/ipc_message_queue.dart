/// ContentProvider 消息队列
///
/// 核心机制：所有家族 app 各自声明一个 ContentProvider（authority = {packageName}.ipc），
/// 通过 ContentResolver 跨进程读写 IPC 数据。
/// Google 官方推荐的跨 app 数据共享方式，不依赖 sharedUserId。
///
/// 存储结构（每个 app 的 ContentProvider 内部 SQLite）：
/// - `ipc_req_{targetApp}` → JSON数组，存放发给该应用的请求
/// - `ipc_resp_{requestId}` → JSON字符串，存放单个请求的响应
/// - `ipc_evt_{type}` → JSON数组，存放该类型的事件
/// - `ipc_reg_{appId}` → JSON字符串，应用注册信息
library;

import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// ContentProvider 消息队列
class IpcMessageQueue {
  IpcMessageQueue();

  static const _channel = MethodChannel('com.qingcheng.ipc/provider');

  /// 当前 app 的 packageName（初始化时获取）
  String? _ownPackageName;

  /// 全局 appId → packageName 映射（所有家族 app，写死在 ipc 包里）
  ///
  /// brain 等 app 启动时不需要逐个注册，IpcDiscovery.discoverAll() 直接遍历这个表
  /// 查每个 app 的 ContentProvider。
  static final Map<String, String> _appIdToPackage = {
    'brain': 'com.qingcheng.brain',
    'probe': 'com.qingcheng.probe',
    'aiya': 'com.qingcheng.aiya',
    'business': 'com.preboot.preboot',
    'calendar': 'com.qingcheng.calendar',
    'health': 'com.qingcheng.health',
    'myphone': 'com.qingcheng.myphone',
    'notes': 'com.qingcheng.notes',
    'quick_search': 'com.qingcheng.quicksearch',
    'shisheng': 'com.qingcheng.shisheng',
    'snow_white': 'com.qingcheng.snowwhite',
    'suiyinzi': 'com.qingcheng.suiyinzi',
    'super_executor': 'com.qingcheng.superexecutor',
    'translate': 'com.qingcheng.translate',
    'work_timer': 'com.qingcheng.worktimer',
    'zipshare': 'com.qingcheng.zipshare',
  };

  /// 请求过期时间（5分钟）
  static const _requestExpiryMs = 5 * 60 * 1000;

  /// 响应过期时间（10分钟）—— 响应为读后即删，过期清理由请求队列间接保障
  // 保留常量供未来扩展清理逻辑
  // ignore: unused_field
  static const _responseExpiryMs = 10 * 60 * 1000;

  /// 事件过期时间（5分钟）
  static const _eventExpiryMs = 5 * 60 * 1000;

  /// 初始化：获取当前 app 的 packageName
  Future<void> init() async {
    try {
      _ownPackageName = await _channel.invokeMethod<String>('getPackageName');
    } catch (e) {
      debugPrint('[IpcMessageQueue] 获取 packageName 失败: $e');
    }
  }

  /// 注册 appId → packageName 映射（每个 app 启动时调用）
  void registerAppPackage(String appId, String packageName) {
    _appIdToPackage[appId] = packageName;
  }

  /// 获取目标 app 的 packageName
  String? _targetPackage(String targetAppId) {
    return _appIdToPackage[targetAppId];
  }

  // ============================================================
  // 请求队列
  // ============================================================

  /// 发送请求到目标应用的队列（带防丢校验——并发写入丢失时重试）
  Future<void> pushRequest(
    String targetApp,
    Map<String, dynamic> requestJson,
  ) async {
    final targetPkg = _targetPackage(targetApp);
    if (targetPkg == null) {
      debugPrint('[IpcMessageQueue] 未知目标 app: $targetApp');
      return;
    }
    final key = 'ipc_req_$targetApp';
    // 读-改-写 + 写后校验：并发写入时后写的会覆盖先写的（丢请求），
    // 写后重读校验长度，丢失则重试（最多 3 次）。
    for (var attempt = 0; attempt < 3; attempt++) {
      final queue = await _readJsonListAsync(targetPkg, key);
      queue.add(requestJson);
      _cleanExpiredRequests(queue);
      await _writeJsonList(targetPkg, key, queue);
      // 写后校验：重读，如果长度 < 预期（有并发写入丢失），重试
      final verify = await _readJsonListAsync(targetPkg, key);
      if (verify.length >= queue.length) break; // 没丢
      debugPrint('[IpcMessageQueue] pushRequest 并发丢失，重试 $attempt');
    }
  }

  /// 读取并消费目标应用的请求
  Future<List<Map<String, dynamic>>> pollRequests(
    String targetApp, {
    int? afterTimestamp,
  }) async {
    final ownPkg = _ownPackageName;
    if (ownPkg == null) return [];
    final key = 'ipc_req_$targetApp';
    final queue = await _readJsonListAsync(ownPkg, key);
    if (queue.isEmpty) return [];

    final consumed = queue.where((r) {
      final ts = r['createdAt'] as int? ?? r['timestamp'] as int? ?? 0;
      return afterTimestamp != null ? ts > afterTimestamp : true;
    }).toList();

    final remaining = queue.where((r) {
      final ts = r['createdAt'] as int? ?? r['timestamp'] as int? ?? 0;
      return afterTimestamp != null && ts <= afterTimestamp;
    }).toList();
    await _writeJsonList(ownPkg, key, remaining);

    return consumed;
  }

  /// 写入响应
  Future<void> pushResponse(Map<String, dynamic> responseJson) async {
    final requestId = responseJson['requestId'] as String;
    // 响应写回调用方（callerApp）
    final callerApp = responseJson['callerApp'] as String?;
    final targetPkg = callerApp != null ? _targetPackage(callerApp) : _ownPackageName;
    if (targetPkg == null) return;
    final key = 'ipc_resp_$requestId';
    await _invoke('writeKey', {
      'targetPackage': targetPkg,
      'key': key,
      'value': jsonEncode(responseJson),
    });
  }

  /// 读取响应
  Future<Map<String, dynamic>?> pollResponse(String requestId) async {
    final ownPkg = _ownPackageName;
    if (ownPkg == null) return null;
    final key = 'ipc_resp_$requestId';
    final raw = await _invoke('readKey', {
      'targetPackage': ownPkg,
      'key': key,
    });
    if (raw == null) return null;
    // 读取后删除
    await _invoke('deleteKey', {
      'targetPackage': ownPkg,
      'key': key,
    });
    return Map<String, dynamic>.from(jsonDecode(raw as String) as Map);
  }

  /// 写入响应（按 requestId + response map）
  ///
  /// 响应必须路由回**调用方**的 ContentProvider（而非本应用），
  /// 否则调用方轮询自己的 Provider 永远读不到，导致跨进程调用必然超时。
  Future<void> setResponse(String requestId, Map<String, dynamic> response) async {
    final callerApp = response['callerApp'] as String?;
    final targetPkg = callerApp != null ? _targetPackage(callerApp) : _ownPackageName;
    if (targetPkg == null) {
      debugPrint('[IpcMessageQueue] setResponse 无法路由响应: callerApp=$callerApp');
      return;
    }
    final key = 'ipc_resp_$requestId';
    await _channel.invokeMethod('writeKey', {
      'targetPackage': targetPkg,
      'key': key,
      'value': jsonEncode(response),
    });
  }

  // ============================================================
  // 事件
  // ============================================================

  /// 推送事件（写入本应用 Provider，仅供本应用消费）
  Future<void> pushEvent(String type, Map<String, dynamic> eventJson) async {
    final ownPkg = _ownPackageName;
    if (ownPkg == null) return;
    final key = 'ipc_evt_$type';
    final queue = await _readJsonListAsync(ownPkg, key);
    queue.add(eventJson);
    _cleanExpiredEvents(queue);
    await _writeJsonList(ownPkg, key, queue);
  }

  /// 广播事件到所有家族应用
  ///
  /// 事件订阅方各自轮询自己的 ContentProvider，
  /// 因此 emit 方必须把事件写入**每个**家族应用的 Provider，
  /// 否则订阅方读自己的 Provider 永远收不到事件。
  /// 未安装应用的写入会失败并静默跳过（try/catch）。
  Future<void> broadcastEvent(String type, Map<String, dynamic> eventJson) async {
    for (final entry in _appIdToPackage.entries) {
      final pkg = entry.value;
      final key = 'ipc_evt_$type';
      try {
        final queue = await _readJsonListAsync(pkg, key);
        queue.add(eventJson);
        _cleanExpiredEvents(queue);
        await _writeJsonList(pkg, key, queue);
      } catch (e) {
        debugPrint('[IpcMessageQueue] 广播事件到 $pkg 失败: $e');
      }
    }
  }

  /// 轮询事件
  Future<List<Map<String, dynamic>>> pollEvents(
    String type, {
    int? afterTimestamp,
  }) async {
    final ownPkg = _ownPackageName;
    if (ownPkg == null) return [];
    final key = 'ipc_evt_$type';
    final queue = await _readJsonListAsync(ownPkg, key);
    if (queue.isEmpty) return [];

    final consumed = queue.where((e) {
      final ts = e['timestamp_ms'] as int? ?? 0;
      return afterTimestamp != null ? ts > afterTimestamp : true;
    }).toList();

    final remaining = queue.where((e) {
      final ts = e['timestamp_ms'] as int? ?? 0;
      return afterTimestamp != null && ts <= afterTimestamp;
    }).toList();
    await _writeJsonList(ownPkg, key, remaining);

    return consumed;
  }

  // ============================================================
  // 应用注册
  // ============================================================

  /// 注册应用信息（写入自己的 ContentProvider）
  Future<void> registerApp(String appId, Map<String, dynamic> appInfo) async {
    final ownPkg = _ownPackageName;
    if (ownPkg == null) return;
    final key = 'ipc_reg_$appId';
    await _invoke('writeKey', {
      'targetPackage': ownPkg,
      'key': key,
      'value': jsonEncode(appInfo),
    });
  }

  /// 注销应用
  Future<void> unregisterApp(String appId) async {
    final ownPkg = _ownPackageName;
    if (ownPkg == null) return;
    await _invoke('deleteKey', {
      'targetPackage': ownPkg,
      'key': 'ipc_reg_$appId',
    });
  }

  /// 获取所有已注册应用（查询所有已知 app 的 ContentProvider）
  Future<Map<String, Map<String, dynamic>>> getAllRegistrations() async {
    final result = <String, Map<String, dynamic>>{};
    for (final entry in _appIdToPackage.entries) {
      final appId = entry.key;
      final pkg = entry.value;
      final key = 'ipc_reg_$appId';
      final raw = await _invoke('readKey', {
        'targetPackage': pkg,
        'key': key,
      });
      if (raw != null) {
        try {
          result[appId] = Map<String, dynamic>.from(jsonDecode(raw as String) as Map);
        } catch (e) {
          debugPrint('[IpcMessageQueue] 跳过损坏的注册数据 $appId: $e');
        }
      }
    }
    return result;
  }

  // ============================================================
  // 内部读写
  // ============================================================

  /// 带重试的 MethodChannel 调用
  ///
  /// 真机实测：跨进程 ContentProvider 访问在部分华为机型上是 flaky 的
  /// （AMS 偶发 resolveContentProvider null / Unknown URL），单次失败不代表
  /// 传输不可用。重试 3 次、间隔 200ms，把瞬时失败消化掉。
  Future<dynamic> _invoke(String method, Map<String, dynamic> args,
      {int attempts = 3}) async {
    for (var i = 0; i < attempts; i++) {
      try {
        return await _channel.invokeMethod(method, args);
      } catch (e) {
        if (i == attempts - 1) rethrow;
        await Future<void>.delayed(const Duration(milliseconds: 200));
      }
    }
    throw StateError('重试 $attempts 次后仍失败: $method');
  }

  Future<List<Map<String, dynamic>>> _readJsonListAsync(
    String targetPackage,
    String key,
  ) async {
    final raw = await _invoke('readKey', {
      'targetPackage': targetPackage,
      'key': key,
    });
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw as String) as List;
      return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> _writeJsonList(
    String targetPackage,
    String key,
    List<Map<String, dynamic>> list,
  ) async {
    await _invoke('writeKey', {
      'targetPackage': targetPackage,
      'key': key,
      'value': jsonEncode(list),
    });
  }

  // ============================================================
  // 清理过期数据
  // ============================================================

  void _cleanExpiredRequests(List<Map<String, dynamic>> queue) {
    final now = DateTime.now().millisecondsSinceEpoch;
    queue.removeWhere((r) => now - (r['createdAt'] as int? ?? 0) > _requestExpiryMs);
  }

  void _cleanExpiredEvents(List<Map<String, dynamic>> queue) {
    final now = DateTime.now().millisecondsSinceEpoch;
    queue.removeWhere((e) => now - (e['timestamp_ms'] as int? ?? 0) > _eventExpiryMs);
  }

  /// 生成唯一请求 ID（带 req_ 前缀，便于日志与 key 识别）
  static String generateId() {
    final ts = DateTime.now().millisecondsSinceEpoch;
    final r = Random();
    return 'req_${ts}_${r.nextInt(999999)}';
  }

  /// 读取并消费响应（读后删除）
  Future<Map<String, dynamic>?> consumeResponse(String requestId) async {
    return pollResponse(requestId);
  }
}
