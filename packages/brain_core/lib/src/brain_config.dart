import 'package:flutter/material.dart';

/// Brain 配置 - 每个 app 的 system prompt 和能力列表
///
/// app 通过实现 BrainConfig 提供自己的配置，BrainPageMixin 负责装配
class BrainConfig {
  const BrainConfig({
    required this.appId,
    required this.packageName,
    required this.systemPrompt,
    this.displayName = '',
    this.capabilities = const [],
    this.suggestedActions = const [],
    this.chatPlaceholder = '问AI助手...',
    this.profileKey,
  });

  /// IPC appId（如 'health'、'notes'）
  final String appId;

  /// 包名（如 'com.qingcheng.health'）
  final String packageName;

  /// system prompt（传给 brain 的 AI 人设）
  final String systemPrompt;

  /// 显示名称
  final String displayName;

  /// AI 能力列表（展示在顶部标签栏）
  final List<BrainCapabilityConfig> capabilities;

  /// 建议操作标签
  final List<String> suggestedActions;

  /// 输入框占位文本
  final String chatPlaceholder;

  /// 长期记忆（用户画像）storage key——每个 app 自己维护的画像 JSON
  /// brain_core 读取拼进 system prompt；AI 通过 [appId:memory:内容] 标签写入
  final String? profileKey;
}

/// 能力配置
class BrainCapabilityConfig {
  const BrainCapabilityConfig({
    required this.action,
    required this.description,
    this.icon,
    this.paramHint,
  });

  /// 能力 action（如 'record_water'）
  final String action;

  /// 能力描述（如 '记录饮水'）
  final String description;

  /// 图标（可选）
  final IconData? icon;

  /// 参数格式说明（如 '毫升数（用户说500ml就写500）'）——
  /// 共享包据此自动生成能力机制段，app 不用手写样板文字
  final String? paramHint;
}
