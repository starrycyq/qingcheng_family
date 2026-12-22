import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import '../state/search_state.dart';

/// AI 对话页面
///
/// 有大脑时：选择历史记录 → 基于搜索结果与AI继续对话
/// 无大脑时：友好提示安装清诚大脑
class AiChatScreen extends StatefulWidget {
  const AiChatScreen({super.key});

  @override
  State<AiChatScreen> createState() => _AiChatScreenState();
}

class _AiChatScreenState extends State<AiChatScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();

  /// 当前选中的历史查询（作为对话上下文）
  String? _selectedQuery;

  /// 对话消息列表
  final List<_ChatMessage> _messages = [];

  /// 是否正在等待AI回复
  bool _isWaiting = false;

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final state = context.watch<SearchState>();

    // 无大脑 → 提示页
    if (!state.brainAvailable) {
      return _buildUnavailablePage(theme);
    }

    // 有大脑但未选上下文 → 历史选择页
    if (_selectedQuery == null && _messages.isEmpty) {
      return _buildHistoryPicker(theme, state);
    }

    // 对话中
    return _buildChatPage(theme, state);
  }

  // ==================== 无大脑提示页 ====================

  Widget _buildUnavailablePage(QThemeData theme) {
    return Scaffold(
      backgroundColor: theme.backgroundColor,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 36),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 80, height: 80,
                  decoration: BoxDecoration(
                    color: theme.primaryColor.withAlpha(20),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Icon(Icons.psychology_rounded, size: 40, color: theme.primaryColor),
                ),
                const SizedBox(height: 24),
                Text('AI对话', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: theme.textPrimary)),
                const SizedBox(height: 12),
                Text(
                  '需要安装「清诚大脑」才能使用AI对话功能',
                  style: TextStyle(fontSize: 14, color: theme.textSecondary, height: 1.6),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  '安装后可针对任意搜索结果继续追问、深入探讨',
                  style: TextStyle(fontSize: 12.5, color: theme.textHint, height: 1.5),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 28),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: theme.cardColor,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: theme.textHint.withAlpha(15)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.auto_awesome_rounded, size: 18, color: theme.primaryColor),
                          const SizedBox(width: 6),
                          Text('AI能力预览', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: theme.textPrimary)),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ...[
                        ('基于搜索结果智能总结', '自动提炼核心要点'),
                        ('追问式深入探讨', '在已有基础上继续提问'),
                        ('多轮对话记忆', '理解上下文连续交流'),
                      ].map((item) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(Icons.check_circle_rounded, size: 16, color: theme.successColor.withAlpha(180)),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(item.$1, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: theme.textPrimary)),
                                      Text(item.$2, style: TextStyle(fontSize: 11.5, color: theme.textHint)),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          )),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ==================== 历史选择页（有大脑）====================

  Widget _buildHistoryPicker(QThemeData theme, SearchState state) {
    if (state.history.isEmpty) {
      return Scaffold(
        backgroundColor: theme.backgroundColor,
        body: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.chat_bubble_outline_rounded, size: 48, color: theme.textHint.withAlpha(100)),
                const SizedBox(height: 12),
                Text('先去搜索一些内容吧', style: TextStyle(fontSize: 14.5, color: theme.textSecondary)),
                const SizedBox(height: 6),
                Text('搜索后的记录会出现在这里，点击即可开启AI对话', style: TextStyle(fontSize: 12, color: theme.textHint), textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: theme.backgroundColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
              child: Text('选择一条搜索记录开始对话', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: theme.textPrimary)),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                itemCount: state.history.length,
                itemBuilder: (context, index) {
                  final item = state.history[index];
                  return _HistoryItemCard(
                    query: item.query,
                    index: index,
                    theme: theme,
                    onTap: () => _startChat(item.query, context.read<SearchState>()),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _startChat(String query, SearchState state) {
    setState(() {
      _selectedQuery = query;
      _messages.clear();
    });
    _sendMessageToAI('我之前搜索了「$query」，请帮我回顾一下这个话题的关键信息。', state);
  }

  // ==================== 对话页面 ====================

  Widget _buildChatPage(QThemeData theme, SearchState state) {
    return Scaffold(
      backgroundColor: theme.backgroundColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildChatHeader(theme),
            Expanded(
              child: _messages.isEmpty && !_isWaiting
                  ? Center(child: CircularProgressIndicator(strokeWidth: 2, color: theme.primaryColor))
                  : _buildMessageList(theme),
            ),
            _buildInputStack(theme, state),
          ],
        ),
      ),
    );
  }

  /// 对话页顶部栏：返回 + AI助手(在线状态) + 新对话
  Widget _buildChatHeader(QThemeData theme) {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: theme.cardColor,
        border: Border(bottom: BorderSide(color: theme.textHint.withAlpha(20))),
        boxShadow: [BoxShadow(color: theme.textPrimary.withAlpha(4), blurRadius: 2, offset: const Offset(0, 1))],
      ),
      child: Row(
        children: [
          IconButton(
            icon: Icon(Icons.arrow_back_ios_new, size: 20, color: theme.textPrimary),
            onPressed: () => setState(() {
              _selectedQuery = null;
              _messages.clear();
            }),
          ),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('AI 助手', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: theme.textPrimary)),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(width: 6, height: 6, decoration: BoxDecoration(color: theme.successColor, shape: BoxShape.circle)),
                    const SizedBox(width: 4),
                    Text('在线', style: TextStyle(fontSize: 11.5, color: theme.textSecondary)),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(Icons.edit_note_outlined, size: 22, color: theme.textPrimary),
            tooltip: '新对话',
            onPressed: () => setState(() {
              _selectedQuery = null;
              _messages.clear();
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageList(QThemeData theme) {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      itemCount: _messages.length + (_isWaiting ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == _messages.length && _isWaiting) {
          return _TypingIndicator(theme: theme);
        }
        return _MessageBubble(message: _messages[index], theme: theme);
      },
    );
  }

  /// 底部固定区：快捷 chips + 输入栏
  Widget _buildInputStack(QThemeData theme, SearchState state) {
    const chips = ['翻译', '写文章', '代码助手', '数学题'];
    return SafeArea(
      top: false,
      child: Container(
        decoration: BoxDecoration(
          color: theme.cardColor,
          border: Border(top: BorderSide(color: theme.textHint.withAlpha(20))),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 快捷 chips
            SizedBox(
              height: 38,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                itemCount: chips.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, i) => _actionChip(chips[i], theme, () {
                  _controller.text = chips[i];
                }),
              ),
            ),
            // 输入栏
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
              child: Row(
                children: [
                  IconButton(
                    icon: Icon(Icons.mic_none_rounded, size: 22, color: theme.textSecondary),
                    onPressed: () => _toast('语音输入功能开发中', theme),
                    tooltip: '语音输入',
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Container(
                      height: 40,
                      decoration: BoxDecoration(
                        color: theme.textHint.withAlpha(15),
                        borderRadius: BorderRadius.circular(9999),
                      ),
                      child: TextField(
                        controller: _controller,
                        style: TextStyle(fontSize: 14, color: theme.textPrimary),
                        decoration: InputDecoration(
                          hintText: '给 AI 助手发消息...',
                          hintStyle: TextStyle(fontSize: 14, color: theme.textHint),
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        ),
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _onSend(state),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: _isWaiting ? null : () => _onSend(state),
                    child: Container(
                      width: 40, height: 40,
                      decoration: BoxDecoration(
                        color: _isWaiting ? theme.textHint.withAlpha(60) : theme.primaryColor,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.arrow_upward_rounded,
                        color: _isWaiting ? theme.textHint : Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _actionChip(String label, QThemeData theme, VoidCallback onTap) {
    return Material(
      color: theme.primaryColor.withAlpha(18),
      borderRadius: BorderRadius.circular(9999),
      child: InkWell(
        borderRadius: BorderRadius.circular(9999),
        onTap: onTap,
        child: Container(
          height: 26,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          alignment: Alignment.center,
          child: Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: theme.primaryColor)),
        ),
      ),
    );
  }

  void _onSend(SearchState state) {
    final text = _controller.text.trim();
    if (text.isEmpty || _isWaiting) return;
    _controller.clear();
    _sendMessageToAI(text, state);
  }

  Future<void> _sendMessageToAI(String userText, SearchState state) async {
    setState(() {
      _messages.add(_ChatMessage(role: 'user', content: userText));
      _isWaiting = true;
    });
    _scrollToBottom();

    try {
      final recentMessages = _messages
          .skip(_messages.length > 6 ? _messages.length - 6 : 0)
          .map((m) => '${m.role == "user" ? "用户" : "AI"}: ${m.content}')
          .join('\n');

      final response = await state.askAI(
        question: userText,
        context: '当前讨论主题：「$_selectedQuery」\n$recentMessages',
      );

      setState(() {
        _messages.add(_ChatMessage(role: 'ai', content: response));
        _isWaiting = false;
      });
      _scrollToBottom();
    } catch (e) {
      setState(() {
        _messages.add(_ChatMessage(role: 'ai', content: '抱歉，AI暂时无法回复。请稍后再试。'));
        _isWaiting = false;
      });
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  void _toast(String msg, QThemeData theme) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        duration: const Duration(milliseconds: 1200),
        behavior: SnackBarBehavior.floating,
        backgroundColor: theme.primaryColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }
}

// ==================== 子组件 ====================

/// 历史条目卡片
class _HistoryItemCard extends StatefulWidget {
  const _HistoryItemCard({required this.query, required this.index, required this.theme, required this.onTap});
  final String query;
  final int index;
  final QThemeData theme;
  final VoidCallback onTap;

  @override
  State<_HistoryItemCard> createState() => _HistoryItemCardState();
}

class _HistoryItemCardState extends State<_HistoryItemCard> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(duration: Duration(milliseconds: 250 + widget.index * 30), vsync: this);
    _anim = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _anim,
      child: SlideTransition(
        position: Tween<Offset>(begin: const Offset(0.04, 0), end: Offset.zero).animate(_anim),
        child: Material(
          color: widget.theme.cardColor,
          borderRadius: BorderRadius.circular(11),
          child: InkWell(
            borderRadius: BorderRadius.circular(11),
            onTap: widget.onTap,
            child: Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(11),
                border: Border.all(color: widget.theme.textHint.withAlpha(15)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 34, height: 34,
                    decoration: BoxDecoration(
                      color: widget.theme.primaryColor.withAlpha(14),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Icon(Icons.chat_rounded, size: 17, color: widget.theme.primaryColor),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Text(widget.query, style: TextStyle(fontSize: 13.5, color: widget.theme.textPrimary), maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
                  Icon(Icons.arrow_forward_ios_rounded, size: 13, color: widget.theme.textHint.withAlpha(100)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 消息气泡
class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message, required this.theme});
  final _ChatMessage message;
  final QThemeData theme;

  @override
  Widget build(BuildContext context) {
    final isUser = message.role == 'user';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isUser) ...[
            Container(
              width: 32, height: 32,
              decoration: BoxDecoration(color: theme.primaryColor, shape: BoxShape.circle),
              child: Icon(Icons.auto_awesome_rounded, size: 16, color: Colors.white),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.78),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: isUser ? theme.primaryColor : theme.cardColor,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: Radius.circular(isUser ? 16 : 4),
                  bottomRight: Radius.circular(isUser ? 4 : 16),
                ),
                border: isUser ? null : Border.all(color: theme.textHint.withAlpha(20)),
              ),
              child: SelectableText(
                message.content,
                style: TextStyle(fontSize: 13.5, color: isUser ? Colors.white : theme.textPrimary, height: 1.55),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 打字指示器（3点跳动动画）
class _TypingIndicator extends StatefulWidget {
  const _TypingIndicator({required this.theme});
  final QThemeData theme;

  @override
  State<_TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<_TypingIndicator> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(duration: const Duration(milliseconds: 1200), vsync: this)..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.theme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Container(
            width: 32, height: 32,
            decoration: BoxDecoration(color: theme.primaryColor, shape: BoxShape.circle),
            child: Icon(Icons.auto_awesome_rounded, size: 16, color: Colors.white),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
                bottomLeft: Radius.circular(4),
                bottomRight: Radius.circular(16),
              ),
              border: Border.all(color: theme.textHint.withAlpha(20)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(3, (i) => _Dot(controller: _ctrl, index: i, color: theme.textSecondary)),
            ),
          ),
        ],
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.controller, required this.index, required this.color});
  final AnimationController controller;
  final int index;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (_, _) {
        // 每个点错开延迟
        final t = (controller.value * 3 - index * 0.3) % 1.0;
        final scale = t < 0.4 ? 0.5 + (t / 0.4) * 0.5 : 0.5 + (1 - (t - 0.4) / 0.6) * 0.5;
        return Container(
          width: 6, height: 6,
          margin: const EdgeInsets.symmetric(horizontal: 2),
          decoration: BoxDecoration(
            color: color.withAlpha((scale * 255).round()),
            shape: BoxShape.circle,
          ),
          transform: Matrix4.identity()..scale(scale.clamp(0.5, 1.0)),
          transformAlignment: Alignment.center,
        );
      },
    );
  }
}

/// 聊天消息
class _ChatMessage {
  const _ChatMessage({required this.role, required this.content});
  final String role; // 'user' | 'ai'
  final String content;
}
