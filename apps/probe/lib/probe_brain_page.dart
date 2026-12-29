import 'package:flutter/material.dart';

import 'package:brain_core/brain_core.dart';
import 'probe_log.dart';

/// 最简应用状态（BrainPageController 需要一个 ChangeNotifier）
class ProbeAppState extends ChangeNotifier {}

/// brain_core 完整装配测试页
///
/// 用 BrainPageController 装配一个完整 AI 页面（IPC 连接、历史持久化、
/// 能力标签解析执行全自动），验证各 app 嵌入 brain_core 的链路。
class ProbeBrainPage extends StatefulWidget {
  const ProbeBrainPage({super.key});

  @override
  State<ProbeBrainPage> createState() => _ProbeBrainPageState();
}

class _ProbeBrainPageState extends State<ProbeBrainPage> {
  late final BrainPageController<ProbeAppState> _controller;
  final _log = ProbeLog.instance;

  @override
  void initState() {
    super.initState();
    _log.log('BRAIN_CORE', '▶ 开始装配 BrainPageController');

    _controller = BrainPageController<ProbeAppState>(this);
    _controller.configure(const BrainConfig(
      appId: 'probe',
      packageName: 'com.qingcheng.probe',
      displayName: '探针 AI',
      systemPrompt: '',
      capabilities: [
        BrainCapabilityConfig(action: 'ping', description: '探针 ping'),
      ],
      suggestedActions: ['你好', '介绍一下你自己'],
      chatPlaceholder: '探针 AI 测试...',
    ));
    _controller.setAppState(ProbeAppState());
    _controller.buildContext = (state) {
      return {'source': 'probe_brain_page'};
    };
    _controller.registerCapabilities = (state) => [];
    _controller.init();
    _log.log('BRAIN_CORE', '✅ BrainPageController 装配完成，进入 AI 页面');
  }

  @override
  Widget build(BuildContext context) {
    return _controller.buildBrainPage(context);
  }
}
