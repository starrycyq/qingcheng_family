/// 清诚家族统一原生桥接层
///
/// 提供跨平台原生能力访问：
/// - [SystemInfo] 系统信息（内存、存储、电池）
/// - [PackageManager] 应用管理（已安装应用、应用详情）
/// - [StorageCleaner] 存储清理（缓存、大文件、临时文件）
/// - [SystemActions] 系统操作（打开系统设置、Deep Link）
library qingcheng_native;

export 'src/system_info.dart';
export 'src/package_manager.dart';
export 'src/storage_cleaner.dart';
export 'src/system_actions.dart';
export 'src/native_channel.dart';