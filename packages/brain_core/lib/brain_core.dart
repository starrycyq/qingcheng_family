/// 清诚家族 BrainCore - BrainPage 全流程装配
///
/// 各 app 的 AI 页面创建一个 BrainPageController，提供 appId、systemPrompt、context、capabilities，
/// 不再重复写 IPC 连接、消息历史持久化、能力标签解析执行。
library brain_core;

export 'src/brain_page_controller.dart';
export 'src/brain_config.dart';
