import 'native_channel.dart';

/// 系统信息
class SystemInfo {
  SystemInfo._();

  /// 获取系统信息
  static Future<SystemInfoData> get() async {
    final result = await NativeChannel.invoke<Map<dynamic, dynamic>>('getSystemInfo');
    if (result != null) {
      return SystemInfoData.fromMap(result.cast<String, dynamic>());
    }
    return SystemInfoData.fallback();
  }
}

/// 系统信息数据
class SystemInfoData {
  final double memoryPercent;   // 0-100
  final double storagePercent;  // 0-100
  final int batteryLevel;       // 0-100
  final int appCount;
  final String deviceModel;
  final String androidVersion;
  final bool isCharging;

  const SystemInfoData({
    required this.memoryPercent,
    required this.storagePercent,
    required this.batteryLevel,
    required this.appCount,
    required this.deviceModel,
    required this.androidVersion,
    required this.isCharging,
  });

  factory SystemInfoData.fromMap(Map<String, dynamic> map) {
    return SystemInfoData(
      memoryPercent: (map['memoryPercent'] as num?)?.toDouble() ?? 0,
      storagePercent: (map['storagePercent'] as num?)?.toDouble() ?? 0,
      batteryLevel: (map['batteryLevel'] as num?)?.toInt() ?? 0,
      appCount: (map['appCount'] as num?)?.toInt() ?? 0,
      deviceModel: map['deviceModel'] as String? ?? '',
      androidVersion: map['androidVersion'] as String? ?? '',
      isCharging: map['isCharging'] as bool? ?? false,
    );
  }

  /// 桌面端 fallback
  factory SystemInfoData.fallback() {
    return const SystemInfoData(
      memoryPercent: 0,
      storagePercent: 0,
      batteryLevel: 0,
      appCount: 0,
      deviceModel: '',
      androidVersion: '',
      isCharging: false,
    );
  }

  /// 是否有真实数据
  bool get hasData => memoryPercent + storagePercent + batteryLevel > 0;
}