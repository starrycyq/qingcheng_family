import 'native_channel.dart';

/// 应用管理
class PackageManager {
  PackageManager._();

  /// 获取已安装应用列表
  static Future<List<AppInfo>> getInstalledApps() async {
    final result = await NativeChannel.invoke<List<dynamic>>('getInstalledApps');
    if (result != null) {
      return result
          .map((e) => AppInfo.fromMap((e as Map<dynamic, dynamic>).cast<String, dynamic>()))
          .toList();
    }
    return [];
  }

  /// 检查应用是否已安装
  static Future<bool> isAppInstalled(String packageName) async {
    final result = await NativeChannel.invoke<bool>('isAppInstalled', {
      'packageName': packageName,
    });
    return result ?? false;
  }

  /// 打开应用详情页
  static Future<bool> openAppDetails(String packageName) async {
    final result = await NativeChannel.invoke<bool>('openAppDetails', {
      'packageName': packageName,
    });
    return result ?? false;
  }
}

/// 应用信息
class AppInfo {
  final String name;
  final String packageName;
  final int versionCode;
  final String versionName;
  final int sizeBytes;       // 应用大小
  final int cacheSizeBytes;  // 缓存大小
  final int dataSizeBytes;   // 数据大小
  final bool isSystemApp;

  const AppInfo({
    required this.name,
    required this.packageName,
    this.versionCode = 0,
    this.versionName = '',
    this.sizeBytes = 0,
    this.cacheSizeBytes = 0,
    this.dataSizeBytes = 0,
    this.isSystemApp = false,
  });

  factory AppInfo.fromMap(Map<String, dynamic> map) {
    return AppInfo(
      name: map['name'] as String? ?? '',
      packageName: map['packageName'] as String? ?? '',
      versionCode: (map['versionCode'] as num?)?.toInt() ?? 0,
      versionName: map['versionName'] as String? ?? '',
      sizeBytes: (map['sizeBytes'] as num?)?.toInt() ?? 0,
      cacheSizeBytes: (map['cacheSizeBytes'] as num?)?.toInt() ?? 0,
      dataSizeBytes: (map['dataSizeBytes'] as num?)?.toInt() ?? 0,
      isSystemApp: map['isSystemApp'] as bool? ?? false,
    );
  }
}