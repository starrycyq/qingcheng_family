import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import 'package:ai_sdk/ai_sdk.dart';
import '../state/brain_state.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _inputController = TextEditingController();
  final _scrollController = ScrollController();
  final _focusNode = FocusNode();
  bool _useLoopMode = false;

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _sendMessage(BrainState state) {
    final content = _inputController.text.trim();
    if (content.isEmpty || state.isGenerating) return;

    // 未配置 API Key 时给出明确反馈，不清空输入
    if (state.currentConfig == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('请先在「设置」中配置 API Key 后再发送消息'),
          duration: Duration(seconds: 2),
        ),
      );
      _focusNode.requestFocus();
      return;
    }

    _inputController.clear();
    _focusNode.requestFocus();
    if (_useLoopMode) {
      state.sendMessageWithLoop(content);
    } else {
      state.sendMessage(content);
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _showSessionSheet(BrainState state, QThemeData theme) {
    showModalBottomSheet(
      context: context,
      backgroundColor: theme.cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) {
        return StatefulBuilder(
          builder: (ctx, _) => SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // 标题行
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 12, 8),
                  child: Row(
                    children: [
                      Text(
                        '会话历史',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: theme.textPrimary,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        icon: Icon(
                          Icons.close,
                          size: 20,
                          color: theme.textHint,
                        ),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                // 会话列表
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: state.sessions.length,
                    itemBuilder: (_, i) {
                      final s = state.sessions[i];
                      final id = s['id'] as String;
                      final title = s['title'] as String? ?? '未命名';
                      final isCurrent = id == state.currentSessionId;
                      return ListTile(
                        leading: Icon(
                          isCurrent
                              ? Icons.chat_bubble
                              : Icons.chat_bubble_outline,
                          size: 20,
                          color: isCurrent
                              ? theme.primaryColor
                              : theme.textHint,
                        ),
                        title: Text(
                          title,
                          style: TextStyle(
                            fontSize: 14,
                            color: isCurrent
                                ? theme.primaryColor
                                : theme.textPrimary,
                            fontWeight: isCurrent
                                ? FontWeight.w500
                                : FontWeight.normal,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: Icon(
                                Icons.edit_outlined,
                                size: 18,
                                color: theme.textHint,
                              ),
                              tooltip: '重命名',
                              onPressed: () {
                                Navigator.pop(ctx);
                                _showRenameDialog(state, id, title, theme);
                              },
                            ),
                            IconButton(
                              icon: Icon(
                                Icons.delete_outline,
                                size: 18,
                                color: Colors.red.shade400,
                              ),
                              tooltip: '删除',
                              onPressed: () {
                                Navigator.pop(ctx);
                                _confirmDelete(state, id, title);
                              },
                            ),
                          ],
                        ),
                        onTap: () {
                          if (!isCurrent) {
                            state.loadSession(id);
                          }
                          Navigator.pop(ctx);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showRenameDialog(
    BrainState state,
    String sessionId,
    String currentTitle,
    QThemeData theme,
  ) {
    final controller = TextEditingController(text: currentTitle);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('重命名会话'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: '输入新名称'),
          onSubmitted: (v) {
            if (v.trim().isNotEmpty && v.trim() != currentTitle) {
              state.renameSession(sessionId, v.trim());
            }
            Navigator.pop(context);
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              final v = controller.text.trim();
              if (v.isNotEmpty && v != currentTitle) {
                state.renameSession(sessionId, v);
              }
              Navigator.pop(context);
            },
            child: const Text('确定'),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BrainState state, String sessionId, String title) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('删除会话'),
        content: Text('确定要删除「$title」吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              state.deleteSession(sessionId);
              Navigator.pop(context);
            },
            child: Text('删除', style: TextStyle(color: Colors.red.shade400)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final state = context.watch<BrainState>();
    final messages = state.messages;
    final hasConfig = state.currentConfig != null;

    if (messages.isNotEmpty) {
      _scrollToBottom();
    }

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('AI大脑'),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: theme.primaryColor.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(9999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.auto_awesome, size: 12, color: theme.primaryColor),
                  const SizedBox(width: 4),
                  Text(
                    state.currentConfig?.provider.displayName ?? '未配置',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: theme.primaryColor,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        centerTitle: true,
        backgroundColor: theme.backgroundColor,
        surfaceTintColor: theme.backgroundColor,
        actions: [
          // 执行闭环模式切换
          Tooltip(
            message: _useLoopMode ? '执行闭环模式（开）' : '普通对话模式',
            child: IconButton(
              icon: Icon(
                _useLoopMode ? Icons.loop : Icons.loop_outlined,
                color: _useLoopMode ? theme.primaryColor : theme.textSecondary,
                size: 22,
              ),
              onPressed: () => setState(() => _useLoopMode = !_useLoopMode),
            ),
          ),
          if (state.sessions.length > 1)
            IconButton(
              icon: Icon(Icons.history, color: theme.textSecondary),
              tooltip: '会话历史',
              onPressed: () => _showSessionSheet(state, theme),
            ),
          IconButton(
            icon: Icon(Icons.add, color: theme.textSecondary),
            tooltip: '新建对话',
            onPressed: () {
              if (state.currentConfig == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('请先在「设置」中配置 API Key'),
                    duration: Duration(seconds: 2),
                  ),
                );
                return;
              }
              state.createNewSession();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // 消息列表
          Expanded(
            child: messages.isEmpty
                ? _buildEmptyState(theme, hasConfig)
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    itemCount: messages.length,
                    itemBuilder: (_, i) =>
                        _buildMessageBubble(theme, messages[i]),
                  ),
          ),
          // 分隔线
          Divider(
            height: 1,
            thickness: 1,
            color: theme.textHint.withValues(alpha: 0.1),
          ),
          // 执行闭环模式提示
          if (_useLoopMode)
            Container(
              width: double.infinity,
              color: theme.primaryColor.withValues(alpha: 0.06),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Row(
                children: [
                  Icon(Icons.loop, size: 14, color: theme.primaryColor),
                  const SizedBox(width: 6),
                  Text(
                    '执行闭环 - AI 将自动调用能力完成复杂任务',
                    style: TextStyle(fontSize: 12, color: theme.primaryColor),
                  ),
                ],
              ),
            ),
          // 输入区域
          _buildInputBar(theme, state),
        ],
      ),
    );
  }

  Widget _buildEmptyState(QThemeData theme, bool hasConfig) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: theme.primaryColor.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                hasConfig ? Icons.chat_bubble_outline : Icons.psychology,
                size: 36,
                color: theme.primaryColor,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              hasConfig ? '开始新的对话' : '尚未配置 API Key',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: theme.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              hasConfig ? '在下方输入消息开始与 AI 对话' : '请前往「设置」Tab 配置 API 提供商',
              style: TextStyle(fontSize: 13, color: theme.textHint, height: 1.5),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageBubble(QThemeData theme, AiMessage message) {
    final isUser = message.role == AiRole.user;
    final hasContent = message.content.isNotEmpty;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: isUser
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        children: [
          if (!isUser) ...[
            Container(
              width: 32,
              height: 32,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: theme.primaryColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.psychology,
                size: 18,
                color: theme.primaryColor,
              ),
            ),
            const SizedBox(width: 10),
          ] else
            const SizedBox(width: 42),
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: isUser ? theme.primaryColor : theme.cardColor,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: isUser
                      ? const Radius.circular(16)
                      : const Radius.circular(4),
                  bottomRight: isUser
                      ? const Radius.circular(4)
                      : const Radius.circular(16),
                ),
                border: isUser
                    ? null
                    : Border.all(color: theme.textHint.withValues(alpha: 0.08)),
                boxShadow: isUser ? null : QShadows.warmSm,
              ),
              child: hasContent
                  ? Text(
                      message.content,
                      style: TextStyle(
                        fontSize: 14,
                        color: isUser ? Colors.white : theme.textPrimary,
                        height: 1.55,
                      ),
                    )
                  : Text(
                      '思考中...',
                      style: TextStyle(
                        fontSize: 14,
                        color: isUser ? Colors.white70 : theme.textHint,
                      ),
                    ),
            ),
          ),
          if (isUser) const SizedBox(width: 42),
        ],
      ),
    );
  }

  Widget _buildInputBar(QThemeData theme, BrainState state) {
    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        border: Border(
          top: BorderSide(color: theme.textHint.withValues(alpha: 0.08), width: 1),
        ),
        boxShadow: QShadows.warmMd,
      ),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      child: SafeArea(
        bottom: false,
        child: Row(
          children: [
            Expanded(
              child: Container(
                height: 44,
                decoration: BoxDecoration(
                  color: theme.backgroundColor,
                  borderRadius: BorderRadius.circular(9999),
                  border: Border.all(
                    color: theme.textHint.withValues(alpha: 0.12),
                  ),
                ),
                child: TextField(
                  controller: _inputController,
                  focusNode: _focusNode,
                  style: TextStyle(fontSize: 14, color: theme.textPrimary),
                  decoration: InputDecoration(
                    hintText: '输入消息...',
                    hintStyle: TextStyle(fontSize: 14, color: theme.textHint),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                  ),
                  onSubmitted: (_) => _sendMessage(state),
                  textInputAction: TextInputAction.send,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Material(
              color: state.isGenerating
                  ? theme.textHint.withValues(alpha: 0.3)
                  : theme.primaryColor,
              borderRadius: BorderRadius.circular(9999),
              child: InkWell(
                borderRadius: BorderRadius.circular(9999),
                onTap: state.isGenerating ? null : () => _sendMessage(state),
                child: SizedBox(
                  width: 44,
                  height: 44,
                  child: const Icon(
                    Icons.send_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
