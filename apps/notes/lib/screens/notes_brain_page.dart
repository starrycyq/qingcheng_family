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
      systemPrompt: '',
      capabilities: [
        BrainCapabilityConfig(action: 'write', description: '创建笔记'),
        BrainCapabilityConfig(action: 'search', description: '搜索笔记'),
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
