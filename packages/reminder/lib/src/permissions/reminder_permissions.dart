import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:permission_handler/permission_handler.dart' as perm_handler;

/// 提醒权限管理器
///
/// 负责请求和检查提醒系统所需的各种权限
/// 包括：通知权限、精确闹钟权限、震动权限等
/// 支持Android/iOS/Windows平台
class ReminderPermissions {
  ReminderPermissions._();

  /// 单例实例
  static final ReminderPermissions _instance = ReminderPermissions._();
  
  /// 获取单例实例
  static ReminderPermissions get instance => _instance;

  /// 权限状态缓存
  final Map<String, PermissionStatus> _permissionCache = {};

  /// 请求通知权限
  ///
  /// Android: 需要POST_NOTIFICATIONS权限(Android 13+)
  /// iOS: 自动请求通知权限
  /// Windows: 不需要权限
  ///
  /// 返回是否授权成功
  Future<bool> requestNotificationPermission() async {
    if (kIsWeb) {
      // Web平台不支持通知权限请求
      return false;
    }

    if (Platform.isWindows) {
      // Windows平台不需要通知权限
      _permissionCache['notification'] = PermissionStatus.granted;
      return true;
    }

    // Android 13+ 需要通知权限
    // iOS 通过flutter_local_notifications自动处理
    final status = await Permission.notification.request();
    _permissionCache['notification'] = status;
    
    return status.isGranted;
  }

  /// 请求精确闹钟权限（仅Android）
  ///
  /// Android 12+ 需要SCHEDULE_EXACT_ALARM权限
  /// iOS和Windows不支持此权限
  ///
  /// 返回是否授权成功
  Future<bool> requestExactAlarmPermission() async {
    if (kIsWeb) {
      return false;
    }

    if (!Platform.isAndroid) {
      // iOS和Windows不需要此权限
      _permissionCache['exactAlarm'] = PermissionStatus.granted;
      return true;
    }

    // Android 12+ 需要精确闹钟权限
    try {
      final status = await Permission.scheduleExactAlarm.request();
      _permissionCache['exactAlarm'] = status;
      return status.isGranted;
    } catch (e) {
      // 如果权限不存在（Android < 12），则返回true
      debugPrint('精确闹钟权限请求失败: $e');
      return true;
    }
  }

  /// 请求震动权限
  ///
  /// Android: 需要VIBRATE权限
  /// iOS: 不需要权限
  /// Windows: 不需要权限
  ///
  /// 返回是否授权成功
  Future<bool> requestVibrationPermission() async {
    if (kIsWeb) {
      return false;
    }

    if (Platform.isIOS || Platform.isWindows) {
      // iOS和Windows不需要震动权限
      _permissionCache['vibration'] = PermissionStatus.granted;
      return true;
    }

    // Android震动权限由 manifest 声明即可（permission_handler 11.x 移除了 Permission.vibrate）
    return true;
  }

  /// 请求忽略电池优化权限（仅Android）
  ///
  /// 用于后台任务保持运行
  /// Android 6+ 支持
  ///
  /// 返回是否授权成功
  Future<bool> requestIgnoreBatteryOptimization() async {
    if (kIsWeb) {
      return false;
    }

    if (!Platform.isAndroid) {
      return true;
    }

    try {
      final status = await Permission.ignoreBatteryOptimizations.request();
      _permissionCache['ignoreBatteryOptimization'] = status;
      return status.isGranted;
    } catch (e) {
      debugPrint('忽略电池优化权限请求失败: $e');
      return false;
    }
  }

  /// 一次性请求所有必需权限
  ///
  /// 包括通知、精确闹钟、震动权限
  /// 返回所有权限是否都已授权
  Future<bool> requestAllPermissions() async {
    final results = await Future.wait([
      requestNotificationPermission(),
      requestExactAlarmPermission(),
      requestVibrationPermission(),
    ]);

    return results.every((granted) => granted);
  }

  /// 检查通知权限状态
  Future<PermissionStatus> checkNotificationPermission() async {
    if (kIsWeb) {
      return PermissionStatus.denied;
    }

    if (Platform.isWindows) {
      return PermissionStatus.granted;
    }

    final status = await Permission.notification.status;
    _permissionCache['notification'] = status;
    return status;
  }

  /// 检查精确闹钟权限状态
  Future<PermissionStatus> checkExactAlarmPermission() async {
    if (kIsWeb) {
      return PermissionStatus.denied;
    }

    if (!Platform.isAndroid) {
      return PermissionStatus.granted;
    }

    try {
      final status = await Permission.scheduleExactAlarm.status;
      _permissionCache['exactAlarm'] = status;
      return status;
    } catch (e) {
      debugPrint('检查精确闹钟权限失败: $e');
      return PermissionStatus.granted;
    }
  }

  /// 检查震动权限状态
  Future<PermissionStatus> checkVibrationPermission() async {
    if (kIsWeb) {
      return PermissionStatus.denied;
    }

    if (Platform.isIOS || Platform.isWindows) {
      return PermissionStatus.granted;
    }

    // permission_handler 11.x 移除了 Permission.vibrate
    return PermissionStatus.granted;
  }

  /// 检查忽略电池优化权限状态
  Future<PermissionStatus> checkIgnoreBatteryOptimization() async {
    if (kIsWeb) {
      return PermissionStatus.denied;
    }

    if (!Platform.isAndroid) {
      return PermissionStatus.granted;
    }

    try {
      final status = await Permission.ignoreBatteryOptimizations.status;
      _permissionCache['ignoreBatteryOptimization'] = status;
      return status;
    } catch (e) {
      debugPrint('检查忽略电池优化权限失败: $e');
      return PermissionStatus.denied;
    }
  }

  /// 检查所有权限状态
  ///
  /// 返回权限状态映射
  Future<Map<String, PermissionStatus>> checkAllPermissions() async {
    final results = await Future.wait([
      checkNotificationPermission(),
      checkExactAlarmPermission(),
      checkVibrationPermission(),
      checkIgnoreBatteryOptimization(),
    ]);

    return {
      'notification': results[0],
      'exactAlarm': results[1],
      'vibration': results[2],
      'ignoreBatteryOptimization': results[3],
    };
  }

  /// 检查所有必需权限是否已授权
  Future<bool> hasAllRequiredPermissions() async {
    final permissions = await checkAllPermissions();
    
    // 通知和震动是必需的
    final hasNotification = permissions['notification']?.isGranted ?? false;
    final hasVibration = permissions['vibration']?.isGranted ?? false;
    
    // 精确闹钟在Android上是可选的（可以降级使用不精确闹钟）
    
    return hasNotification && hasVibration;
  }

  /// 打开应用设置页面
  ///
  /// 用于引导用户手动授权
  Future<bool> openAppSettings() async {
    try {
      // 使用 perm_handler 前缀调用全局函数，避免递归调用自身
      return await perm_handler.openAppSettings();
    } catch (e) {
      debugPrint('打开应用设置失败: $e');
      return false;
    }
  }

  /// 清除权限缓存
  void clearCache() {
    _permissionCache.clear();
  }

  /// 获取权限状态描述
  String getPermissionStatusDescription(PermissionStatus status) {
    switch (status) {
      case PermissionStatus.granted:
        return '已授权';
      case PermissionStatus.denied:
        return '已拒绝';
      case PermissionStatus.restricted:
        return '受限制';
      case PermissionStatus.limited:
        return '有限制';
      case PermissionStatus.permanentlyDenied:
        return '永久拒绝';
      case PermissionStatus.provisional:
        return '临时授权';
      default:
        return '未知';
    }
  }

  /// 检查是否应该显示权限请求说明
  ///
  /// 如果用户之前拒绝了权限，则应该显示说明
  Future<bool> shouldShowRequestRationale(String permission) async {
    if (kIsWeb) {
      return false;
    }

    Permission? perm;
    switch (permission) {
      case 'notification':
        perm = Permission.notification;
        break;
      case 'exactAlarm':
        if (Platform.isAndroid) {
          perm = Permission.scheduleExactAlarm;
        }
        break;
      case 'vibration':
        // permission_handler 11.x 移除了 Permission.vibrate
        return false;
      case 'ignoreBatteryOptimization':
        if (Platform.isAndroid) {
          perm = Permission.ignoreBatteryOptimizations;
        }
        break;
    }

    if (perm == null) {
      return false;
    }

    try {
      return await perm.shouldShowRequestRationale;
    } catch (e) {
      debugPrint('检查权限说明失败: $e');
      return false;
    }
  }
}