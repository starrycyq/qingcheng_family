import 'native_channel.dart';

/// 系统操作
///
/// 封装各种 Android 系统 Intent 操作。
class SystemActions {
  SystemActions._();

  /// 打开系统设置主页
  static Future<bool> openSettings() async {
    final result = await NativeChannel.invoke<bool>('openSettings');
    return result ?? false;
  }

  /// 打开应用详情页
  static Future<bool> openAppDetails(String packageName) async {
    final result = await NativeChannel.invoke<bool>('openAppDetails', {
      'packageName': packageName,
    });
    return result ?? false;
  }

  /// 打开 WiFi 设置
  static Future<bool> openWifiSettings() async {
    final result = await NativeChannel.invoke<bool>('openWifiSettings');
    return result ?? false;
  }

  /// 打开蓝牙设置
  static Future<bool> openBluetoothSettings() async {
    final result = await NativeChannel.invoke<bool>('openBluetoothSettings');
    return result ?? false;
  }

  /// 打开显示设置
  static Future<bool> openDisplaySettings() async {
    final result = await NativeChannel.invoke<bool>('openDisplaySettings');
    return result ?? false;
  }

  /// 打开开发者选项
  static Future<bool> openDevelopmentSettings() async {
    final result = await NativeChannel.invoke<bool>('openDevelopmentSettings');
    return result ?? false;
  }

  /// 打开无障碍设置
  static Future<bool> openAccessibilitySettings() async {
    final result = await NativeChannel.invoke<bool>(
      'openAccessibilitySettings',
    );
    return result ?? false;
  }

  /// 打开通知设置
  static Future<bool> openNotificationSettings({String? packageName}) async {
    final result = await NativeChannel.invoke<bool>(
      'openNotificationSettings',
      {if (packageName != null) 'packageName': packageName},
    );
    return result ?? false;
  }

  /// 打开存储设置
  static Future<bool> openStorageSettings() async {
    final result = await NativeChannel.invoke<bool>('openStorageSettings');
    return result ?? false;
  }

  /// 打开电池设置
  static Future<bool> openBatterySettings() async {
    final result = await NativeChannel.invoke<bool>('openBatterySettings');
    return result ?? false;
  }

  /// 打开应用权限设置
  static Future<bool> openAppPermissions(String packageName) async {
    final result = await NativeChannel.invoke<bool>('openAppPermissions', {
      'packageName': packageName,
    });
    return result ?? false;
  }

  /// 打开安装未知来源设置
  static Future<bool> openInstallUnknownApps() async {
    final result = await NativeChannel.invoke<bool>('openInstallUnknownApps');
    return result ?? false;
  }

  /// 通过 Deep Link 打开（通用方法）
  static Future<bool> openDeepLink(String uri) async {
    final result = await NativeChannel.invoke<bool>('openDeepLink', {
      'uri': uri,
    });
    return result ?? false;
  }

  /// 打开特定系统设置页面（通过 Android Settings Action 常量）
  /// 如 ACTION_APPLICATION_DEVELOPMENT_SETTINGS 等
  static Future<bool> openSettingAction(String action) async {
    final result = await NativeChannel.invoke<bool>('openSettingAction', {
      'action': action,
    });
    return result ?? false;
  }
}
