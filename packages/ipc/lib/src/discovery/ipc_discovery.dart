/// 应用发现 - 检测家族内已安装的应用和可用能力
///
/// 基于 SharedPreferences 中 `ipc_reg_{appId}` 的注册信息，
/// 查询哪些家族应用已启动及其提供的能力。
library;

import 'package:flutter/foundation.dart';
import '../message/ipc_message_queue.dart';

/// 应用能力描述
class AppCapability {
  const AppCapability({
    required this.method,
    required this.description,
    this.paramSchema,
  });

  final String method;
  final String description;
  final Map<String, dynamic>? paramSchema;

  Map<String, dynamic> toJson() => {
    'method': method,
    'description': description,
    if (paramSchema != null) 'paramSchema': paramSchema,
  };

  factory AppCapability.fromJson(Map<String, dynamic> json) => AppCapability(
    method: json['method'] as String,
    description: json['description'] as String,
    paramSchema: json['paramSchema'] != null
        ? Map<String, dynamic>.from(json['paramSchema'] as Map)
        : null,
  );
}

/// 家族应用注册信息
class FamilyAppInfo {
  const FamilyAppInfo({
    required this.appId,
    required this.packageName,
    required this.version,
    required this.capabilities,
    this.displayName,
  });

  final String appId;
  final String packageName;
  final String version;
  final String? displayName;
  final List<AppCapability> capabilities;

  String get displayLabel => displayName ?? appId;

  Map<String, dynamic> toJson() => {
    'appId': appId,
    'packageName': packageName,
    'version': version,
    'displayName': displayName,
    'capabilities': capabilities.map((c) => c.toJson()).toList(),
  };

  factory FamilyAppInfo.fromJson(Map<String, dynamic> json) => FamilyAppInfo(
    appId: json['appId'] as String,
    packageName: json['packageName'] as String,
    version: json['version'] as String,
    displayName: json['displayName'] as String?,
    capabilities: (json['capabilities'] as List)
        .map((c) => AppCapability.fromJson(c as Map<String, dynamic>))
        .toList(),
  );
}

/// 家族应用发现服务
///
/// ```dart
/// final discovery = IpcDiscovery(appId: 'quicksearch');
///
/// // 注册本应用
/// await discovery.register(FamilyAppInfo(
///   appId: 'quicksearch',
///   packageName: 'com.qingcheng.quicksearch',
///   version: '1.0.0',
///   capabilities: [
///     AppCapability(method: 'search', description: '搜索互联网'),
///     AppCapability(method: 'summarize', description: 'AI总结文本'),
///   ],
/// ));
///
/// // 发现已安装的家族应用
/// final apps = await discovery.discoverAll();
/// ```
class IpcDiscovery {
  IpcDiscovery({required this.appId, this.packageName = ''});

  final String appId;
  final String packageName;
  final _queue = IpcMessageQueue();

  /// 注册本应用到家族
  Future<void> register(FamilyAppInfo info) async {
    await _queue.init();
    if (packageName.isNotEmpty) {
      _queue.registerAppPackage(info.appId, packageName);
    }
    await _queue.registerApp(info.appId, info.toJson());
  }

  /// 注销本应用
  Future<void> unregister() async {
    await _queue.unregisterApp(appId);
  }

  /// 发现所有已注册的家族应用
  Future<List<FamilyAppInfo>> discoverAll() async {
    final registrations = await _queue.getAllRegistrations();
    final apps = <FamilyAppInfo>[];

    for (final entry in registrations.entries) {
      try {
        apps.add(FamilyAppInfo.fromJson(entry.value));
      } catch (e) {
        debugPrint('[IpcDiscovery] 跳过损坏的注册信息 ${entry.key}: $e');
      }
    }
    return apps;
  }

  /// 查询指定应用是否已注册
  Future<bool> isInstalled(String targetAppId) async {
    final registrations = await _queue.getAllRegistrations();
    return registrations.containsKey(targetAppId);
  }

  /// 获取指定应用的注册信息
  Future<FamilyAppInfo?> getInfo(String targetAppId) async {
    final registrations = await _queue.getAllRegistrations();
    final raw = registrations[targetAppId];
    if (raw == null) return null;
    try {
      return FamilyAppInfo.fromJson(raw);
    } catch (e) {
      debugPrint('[IpcDiscovery] 解析应用 $targetAppId 注册信息失败: $e');
      return null;
    }
  }

  /// 获取所有已注册应用的能力标识符列表
  ///
  /// 用于 AI 中枢生成能力提示词。
  Future<List<String>> getAllCapabilityIds() async {
    final apps = await discoverAll();
    return [
      for (final app in apps)
        for (final cap in app.capabilities) '[${app.appId}:${cap.method}]',
    ];
  }

  /// 生成 AI 可读的能力描述
  ///
  /// 供 AI 中枢构建 system prompt 使用。
  Future<String> generateCapabilityPrompt() async {
    final apps = await discoverAll();
    if (apps.isEmpty) return '暂无可用能力。';

    final buffer = StringBuffer('可用能力列表：\n');
    for (final app in apps) {
      buffer.writeln('\n【${app.displayLabel}】');
      for (final cap in app.capabilities) {
        buffer.writeln('  [${app.appId}:${cap.method}] - ${cap.description}');
      }
    }
    return buffer.toString();
  }
}
