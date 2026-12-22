import '../identifier/capability_identifier.dart';

/// 能力调用结果
class CapabilityResult {
  final bool success;
  final dynamic data;
  final String? error;

  const CapabilityResult.success([this.data]) : success = true, error = null;
  const CapabilityResult.error(this.error) : success = false, data = null;

  factory CapabilityResult.fromMap(Map<String, dynamic> map) =>
      map['success'] == true
          ? CapabilityResult.success(map['data'])
          : CapabilityResult.error(map['error'] as String?);
}

/// 能力处理器抽象
abstract class CapabilityHandler {
  /// 所属应用ID
  String get app;

  /// 能力标识符
  CapabilityIdentifier get identifier;

  /// 能力描述
  String get description;

  /// 处理能力调用
  Future<CapabilityResult> handle(Map<String, dynamic> params);
}

/// 能力注册中心
///
/// 单例模式，管理所有应用注册的能力处理器
class CapabilityRegistry {
  CapabilityRegistry._();
  static CapabilityRegistry? _instance;
  static CapabilityRegistry get instance => _instance ??= CapabilityRegistry._();

  final Map<String, CapabilityHandler> _handlers = {};

  /// 注册能力处理器
  void register(CapabilityHandler handler) {
    _handlers[handler.identifier.registryKey] = handler;
  }

  /// 批量注册
  void registerAll(List<CapabilityHandler> handlers) {
    for (final handler in handlers) {
      register(handler);
    }
  }

  /// 注销能力
  void unregister(String registryKey) {
    _handlers.remove(registryKey);
  }

  /// 调用能力
  Future<CapabilityResult> invoke(String registryKey, Map<String, dynamic> params) async {
    final handler = _handlers[registryKey];
    if (handler == null) {
      return CapabilityResult.error('未注册的能力: $registryKey');
    }
    try {
      return await handler.handle(params);
    } catch (e) {
      return CapabilityResult.error('能力执行失败: $e');
    }
  }

  /// 通过标识符调用
  Future<CapabilityResult> invokeCapability(
    CapabilityIdentifier identifier,
    Map<String, dynamic> params,
  ) {
    return invoke(identifier.registryKey, params);
  }

  /// 检查能力是否已注册
  bool hasCapability(String registryKey) => _handlers.containsKey(registryKey);

  /// 获取所有已注册的能力
  List<CapabilityHandler> get allHandlers => _handlers.values.toList();

  /// 获取指定应用的所有能力
  List<CapabilityHandler> getByApp(String app) =>
      _handlers.values.where((h) => h.app == app).toList();

  /// 获取所有能力标识符
  List<CapabilityIdentifier> get allIdentifiers =>
      _handlers.values.map((h) => h.identifier).toList();

  /// 清空注册表
  void clear() => _handlers.clear();
}
