import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import 'package:capability/capability.dart';
import 'package:ipc/ipc.dart';
import '../state/notes_state.dart';

/// 笔记AI大脑面板 - 通过 IPC 调用清诚AI大脑
class NotesBrainPage extends StatefulWidget {
  const NotesBrainPage({super.key, this.onClose});

  final VoidCallback? onClose;

  @override
  State<NotesBrainPage> createState() => _NotesBrainPageState();
}

class _NotesBrainPageState extends State<NotesBrainPage> {
  final List<QBrainChatMessage> _messages = [];
  bool _isThinking = false;
  late final IpcClient _ipcClient;

  @override
  void initState() {
    super.initState();
    _ipcClient = IpcClient(appId: 'notes', packageName: 'com.qingcheng.notes');
  }

  List<QBrainCapability> get _capabilities {
    final handlers = CapabilityRegistry.instance.getByApp('notes');
    final caps = <QBrainCapability>[];

    const iconMap = <String, IconData>{
      'write': Icons.edit_note,
      'search': Icons.search,
    };

    for (final handler in handlers) {
      caps.add(QBrainCapability(
        name: handler.description,
        description: handler.identifier.description,
        icon: iconMap[handler.identifier.action],
      ));
    }

    caps.addAll([
      const QBrainCapability(
        name: '整理笔记',
        description: 'AI帮你整理和优化笔记',
        icon: Icons.auto_fix_high,
      ),
      const QBrainCapability(
        name: '灵感扩展',
        description: '基于笔记扩展想法',
        icon: Icons.lightbulb,
      ),
    ]);

    return caps;
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<NotesState>();

    return QBrainPage(
      appTitle: '清诚笔记',
      onClose: () => widget.onClose?.call(),
      capabilities: _capabilities,
      chatMessages: _messages,
      onSendMessage: (msg) => _handleMessage(msg, state),
      suggestedActions: const [
        '帮我创建一条笔记',
        '搜索关于工作的笔记',
        '帮我整理最近的笔记',
        '帮我扩展这个想法',
      ],
      chatPlaceholder: '问笔记助手...',
      isThinking: _isThinking,
    );
  }

  Future<String> _handleMessage(String msg, NotesState state) async {
    final userMsg = QBrainChatMessage(content: msg, isUser: true);
    setState(() {
      _messages.add(userMsg);
      _isThinking = true;
    });

    String response;
    try {
      final notesContext = _buildNotesContext(state);
      final ipcResponse = await _ipcClient.call(
        'brain',
        'ask',
        params: {
          'question': msg,
          'app_id': 'com.qingcheng.notes',
          'context': notesContext,
        },
        timeout: const Duration(seconds: 30),
      );

      if (ipcResponse.success && ipcResponse.data is Map) {
        response = ipcResponse.data['answer'] as String? ?? 'AI大脑返回了空结果';
      } else {
        response = ipcResponse.error ?? 'AI大脑调用失败，请确保已配置API Key。';
      }
    } catch (e) {
      response = await _localFallback(msg, state);
    }

    setState(() {
      _isThinking = false;
      _messages.add(QBrainChatMessage(content: response, isUser: false));
    });

    return response;
  }

  /// 构建笔记上下文数据
  Map<String, dynamic> _buildNotesContext(NotesState state) {
    final context = <String, dynamic>{
      'total_notes': state.notes.length,
      'pinned_notes': state.pinnedCount,
      'archived_notes': state.archivedCount,
      'recent_titles': state.notes.take(3).map((n) => n.title).toList(),
    };

    return context;
  }

  /// 本地降级 - IPC调用失败时
  Future<String> _localFallback(String msg, NotesState state) async {
    await Future.delayed(const Duration(milliseconds: 300));

    if (msg.contains('创建') || msg.contains('添加') || msg.contains('新建')) {
      return _handleCreateNote(msg, state);
    }
    if (msg.contains('搜索') || msg.contains('查找')) {
      return _handleSearchNote(msg, state);
    }
    if (msg.contains('整理') || msg.contains('总结')) {
      return _handleOrganizeNotes(state);
    }
    if (msg.contains('扩展') || msg.contains('灵感')) {
      return _handleExpandIdea(msg, state);
    }
    if (msg.contains('有多少') || msg.contains('统计')) {
      return '你共有${state.notes.length}条笔记，其中${state.pinnedCount}条置顶，${state.archivedCount}条已归档。';
    }

    return 'AI大脑暂不可用，请打开清诚AI应用并配置API Key。配置后即可使用智能分析功能。';
  }

  String _handleCreateNote(String msg, NotesState state) {
    final quoteMatch = RegExp(r'[""「」『』](.+)[""「」『』]').firstMatch(msg);
    if (quoteMatch != null) {
      final title = quoteMatch.group(1)!;
      state.addNote(title, title);
      return '已为你创建笔记「$title」，可以在列表中找到并编辑。';
    }

    final aboutMatch = RegExp(r'关于(.+)的?笔记').firstMatch(msg);
    if (aboutMatch != null) {
      final title = aboutMatch.group(1)!;
      state.addNote(title, title);
      return '已为你创建笔记「$title」';
    }

    return '请告诉我你想记录的内容，比如：\n- "创建一条关于项目规划的笔记"\n- "帮我记下今天的会议要点"';
  }

  String _handleSearchNote(String msg, NotesState state) {
    final keyword = msg
        .replaceAll(RegExp(r'(搜索|查找|关于|的笔记|笔记)'), '')
        .trim();

    if (keyword.isEmpty) {
      return '请告诉我你想搜索什么，比如"搜索关于工作的笔记"';
    }

    final results = state.notes.where((n) {
      final q = keyword.toLowerCase();
      return n.title.toLowerCase().contains(q) ||
          n.content.toLowerCase().contains(q) ||
          n.tags.any((t) => t.toLowerCase().contains(q));
    }).toList();

    if (results.isEmpty) return '没有找到包含「$keyword」的笔记。';
    if (results.length == 1) return '找到1条相关笔记：${results.first.title}';

    final lines = <String>['找到${results.length}条相关笔记：'];
    for (final n in results.take(5)) {
      lines.add('- ${n.title}');
    }
    if (results.length > 5) lines.add('...还有${results.length - 5}条');
    return lines.join('\n');
  }

  String _handleOrganizeNotes(NotesState state) {
    final recent = state.notes.take(5).toList();
    if (recent.isEmpty) return '还没有笔记可以整理。';

    final lines = <String>['最近的${recent.length}条笔记：'];
    for (final n in recent) {
      final preview = n.content.isEmpty ? n.title : n.content;
      final short = preview.length > 30 ? '${preview.substring(0, 30)}...' : preview;
      lines.add('- $short');
    }

    lines.add('\n你可以选择某条笔记，让AI帮你总结、提取要点或润色。');
    return lines.join('\n');
  }

  String _handleExpandIdea(String msg, NotesState state) {
    final content = msg
        .replaceAll(RegExp(r'(帮我|请|扩展|灵感|想法|一下|这个)'), '')
        .trim();

    if (content.isEmpty) {
      return '请告诉我你想扩展的想法，比如"帮我扩展关于用户增长的想法"';
    }

    return '关于「$content」的扩展思路：\n\n'
        '1. 核心目标：明确想要达成的结果\n'
        '2. 关键路径：列出实现的主要步骤\n'
        '3. 潜在风险：思考可能遇到的障碍\n'
        '4. 资源需求：确定需要哪些支持\n\n'
        '你可以把这些思路记录到笔记中，随时补充完善。';
  }
}