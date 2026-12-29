import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';

/// 系统权限管理器
///
/// 统一管理所有系统级权限的请求和检查。
/// app 在 manifest 声明权限后，通过本类请求运行时权限。
class SystemPermissions {
  SystemPermissions._();
  static final SystemPermissions _instance = SystemPermissions._();
  static SystemPermissions get instance => _instance;

  final Map<String, PermissionStatus> _cache = {};

  /// 请求通知权限（Android 13+ / iOS）
  Future<bool> requestNotification() async {
    if (kIsWeb || Platform.isWindows) return true;
    final status = await Permission.notification.request();
    _cache['notification'] = status;
    return status.isGranted;
  }

  /// 请求精确闹钟权限（Android 12+）
  Future<bool> requestExactAlarm() async {
    if (kIsWeb || !Platform.isAndroid) return true;
    try {
      final status = await Permission.scheduleExactAlarm.request();
      _cache['exactAlarm'] = status;
      return status.isGranted;
    } catch (_) {
      return true;
    }
  }

  /// 请求震动权限
  ///
  /// Android: VIBRATE 权限（manifest 声明，通过通知通道实现震动）
  Future<bool> requestVibrate() async {
    if (kIsWeb || Platform.isWindows) return true;
    // 震动权限通过通知权限间接管理，Android VIBRATE 是 normal 权限自动授予
    _cache['vibrate'] = PermissionStatus.granted;
    return true;
  }

  /// 请求麦克风权限（语音输入）
  Future<bool> requestMicrophone() async {
    if (kIsWeb || Platform.isWindows) return true;
    final status = await Permission.microphone.request();
    _cache['microphone'] = status;
    return status.isGranted;
  }

  /// 请求 WiFi 状态权限（护眼提醒断 WiFi）
  ///
  /// Android: CHANGE_WIFI_STATE（manifest 声明，normal 权限自动授予）
  Future<bool> requestWifiState() async {
    if (kIsWeb || !Platform.isAndroid) return true;
    // CHANGE_WIFI_STATE 是 normal 权限，安装时自动授予
    _cache['wifiState'] = PermissionStatus.granted;
    return true;
  }

  /// 请求写入系统设置权限（屏幕调暗）
  ///
  /// Android: WRITE_SETTINGS 不是运行时权限，无法通过 Permission.request() 授予。
  /// 必须通过 ACTION_MANAGE_WRITE_SETTINGS 打开系统专门页面授权。
  /// 原生插件：WriteSettingsPlugin（permission/android）
  Future<bool> requestWriteSettings() async {
    if (kIsWeb || !Platform.isAndroid) return true;
    const channel = MethodChannel('com.qingcheng.permission/writeSettings');
    try {
      // 先检查是否已授权
      final canWrite = await channel.invokeMethod<bool>('canWrite');
      if (canWrite == true) {
        _cache['writeSettings'] = PermissionStatus.granted;
        return true;
      }
      // 未授权，打开系统专门页面
      await channel.invokeMethod('requestWriteSettings');
      // 等待用户操作后重新检查
      await Future<void>.delayed(const Duration(milliseconds: 500));
      final granted = await channel.invokeMethod<bool>('canWrite');
      _cache['writeSettings'] = granted == true
          ? PermissionStatus.granted
          : PermissionStatus.denied;
      return granted ?? false;
    } catch (e) {
      debugPrint('[SystemPermissions] WRITE_SETTINGS 请求失败: $e');
      return false;
    }
  }

  /// 请求勿扰模式访问权限
  ///
  /// Android: ACCESS_NOTIFICATION_POLICY（manifest 声明）
  /// 通过 permission_handler 请求
  Future<bool> requestDoNotDisturb() async {
    if (kIsWeb || !Platform.isAndroid) return true;
    try {
      final status = await Permission.accessNotificationPolicy.request();
      _cache['doNotDisturb'] = status;
      return status.isGranted;
    } catch (_) {
      return true;
    }
  }

  /// 一次性请求所有权限
  ///
  /// [includeWifi] 是否包含 WiFi/亮度/勿扰（护眼提醒需要）
  /// [includeMic] 是否包含麦克风（语音输入需要）
  Future<bool> requestAll({bool includeWifi = false, bool includeMic = false}) async {
    final ok = <String>[];
    ok.add('notification=${await requestNotification()}');
    ok.add('exactAlarm=${await requestExactAlarm()}');
    ok.add('vibrate=${await requestVibrate()}');
    if (includeMic) ok.add('mic=${await requestMicrophone()}');
    if (includeWifi) {
      ok.add('wifi=${await requestWifiState()}');
      ok.add('settings=${await requestWriteSettings()}');
      ok.add('dnd=${await requestDoNotDisturb()}');
    }
    debugPrint('[SystemPermissions] 权限请求结果: ${ok.join(', ')}');
    return ok.every((v) => v.endsWith('true'));
  }

  /// 检查某权限是否已授予
  bool isGranted(String key) {
    return _cache[key]?.isGranted ?? false;
  }

  /// 打开系统设置页面（用于用户手动授权 WRITE_SETTINGS 等）
  Future<bool> openSettings() async {
    return await openAppSettings();
  }
}
