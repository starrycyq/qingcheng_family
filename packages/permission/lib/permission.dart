/// 清诚家族统一系统权限层
///
/// 覆盖所有系统级权限：通知、震动、精确闹钟、WiFi、屏幕亮度、勿扰模式、麦克风
/// 每个 app 在 manifest 声明权限后，通过本包统一请求和检查
library permission;

export 'src/system_permissions.dart';
