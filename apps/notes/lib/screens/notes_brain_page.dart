import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:brain_core/brain_core.dart';
import '../state/notes_state.dart';
import '../main.dart';

/// 笔记AI大脑面板
class NotesBrainPage extends StatefulWidget {
  const NotesBrainPage({super.key});

  @override
  State<NotesBrainPage> createState() => _NotesBrainPageState();
}

class _NotesBrainPageState extends State<NotesBrainPage> {
  late final BrainPageController<NotesState> _controller;

  @override
  void initState() {
    super.initState();
    _controller = BrainPageController<NotesState>(this);
    _controller.configure(const BrainConfig(
      appId: 'notes',
      packageName: 'com.qingcheng.notes',
      displayName: '清诚笔记',
      systemPrompt: '你是清诚笔记的专属AI助手。你的职责是帮助用户管理和优化他们的笔记内容。\n\n你的核心能力：\n1. 帮助整理和优化笔记内容\n2. 提供写作建议和灵感\n3. 总结长篇笔记的要点\n4. 根据笔记内容生成标签\n5. 帮助用户发现笔记之间的关联\n\n请用简洁、专业但友好的语气回复。回复时优先考虑实用性。',
      profileKey: 'notes_brain_profile',
      capabilities: [
        BrainCapabilityConfig(action: 'write', description: '创建笔记', paramHint: '标题|内容（如 灵感|今天想到一个点子）'),
        BrainCapabilityConfig(action: 'search', description: '搜索笔记', paramHint: '关键词'),
      ],
      suggestedActions: [
        '帮我创建一条笔记',
        '搜索关于工作的笔记',
        '帮我整理最近的笔记',
        '帮我扩展这个想法',
      ],
      chatPlaceholder: '问笔记助手...',
    ));
    _controller.setAppState(context.read<NotesState>());
    _controller.buildContext = (state) => {
          'total_notes': state.notes.length,
          'pinned_notes': state.pinnedCount,
          'archived_notes': state.archivedCount,
          'recent_titles': state.notes.take(3).map((n) => n.title).toList(),
        };
    _controller.registerCapabilities = (state) => [
          NotesCreateCapability(),
          NotesSearchCapability(),
        ];
    _controller.init();
  }

  @override
  Widget build(BuildContext context) {
    return _controller.buildBrainPage(context);
  }
}
