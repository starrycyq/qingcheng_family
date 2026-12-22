/// 清诚家族跨进程通信层 - 统一导出
///
/// 基于SharedUserId共享SharedPreferences实现纯Flutter跨进程通信，无需Android原生代码。
///
/// 提供以下能力：
/// - [IpcClient] 向其他应用发起跨进程调用
/// - [IpcServer] 接收并处理来自其他应用的调用
/// - [CapabilityIpcBridge] 进程内能力到跨进程能力的桥接层
/// - [IpcEventBus] 跨进程事件总线（发布/订阅）
/// - [IpcDiscovery] 家族应用发现与能力查询
/// - [IpcMessageQueue] 底层消息队列（SharedPreferences）
/// - 消息协议: [IpcRequest], [IpcResponse], [IpcEvent]
/// - 异常体系: [IpcException] 及其子类
library;

export 'src/message/ipc_message.dart';
export 'src/message/ipc_exception.dart';
export 'src/message/ipc_message_queue.dart';
export 'src/client/ipc_client.dart';
export 'src/server/ipc_server.dart';
export 'src/event/ipc_event_bus.dart';
export 'src/discovery/ipc_discovery.dart';
