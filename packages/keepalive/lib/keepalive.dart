/// 清诚家族进程保活
///
/// 通过 Android 前台服务防止 brain/reminder 进程被系统 Doze/待机杀掉。
/// brain 的 main() 启动时调用 Keepalive.start()，进程常驻 IPC 轮询。
library keepalive;

export 'src/keepalive_service.dart';
