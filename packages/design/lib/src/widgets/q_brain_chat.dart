import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/core.dart';
import '../manager/q_theme_provider.dart';
import '../theme/theme.dart';

/// AI 对话消息
class QBrainChatMessage {
  const QBrainChatMessage({
    required this.content,
    required this.isUser,
    this.timestamp,
    this.isStreaming = false,
  });

  final String content;
  final bool isUser;
  final DateTime? timestamp;
  final bool isStreaming;
}

/// AI 对话组件
///
/// 内嵌在各应用专属页面中的 AI 对话界面。
/// 不负责实际的 LLM 调用，由调用方通过 [onSendMessage] 回调处理。
///
/// ```dart
/// QBrainChat(
///   messages: state.messages,
///   onSendMessage: (text) => ipcClient.call('brain', 'ask', params: {'prompt': text}),
///   suggestedActions: ['分析我的健康数据', '今日饮水建议'],
/// )
/// ```
class QBrainChat extends StatefulWidget {
  const QBrainChat({
    super.key,
    required this.messages,
    required this.onSendMessage,
    this.suggestedActions = const [],
    this.placeholder = '问AI助手...',
    this.onVoiceInput,
  });

  /// 消息列表
  final List<QBrainChatMessage> messages;

  /// 发送消息回调
  final Future<String> Function(String message) onSendMessage;

  /// 建议操作标签
  final List<String> suggestedActions;

  /// 输入框占位文本
  final String placeholder;

  /// 语音输入回调（可选）
  final VoidCallback? onVoiceInput;

  @override
  State<QBrainChat> createState() => _QBrainChatState();
}

class _QBrainChatState extends State<QBrainChat> {
  final _inputController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _send(String text) async {
    if (text.trim().isEmpty) return;
    _inputController.clear();
    await widget.onSendMessage(text.trim());
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);

    return Column(
      children: [
        // 消息区域
        Expanded(child: _buildChatArea(theme)),
        // 建议操作（仅消息为空时显示）
        if (widget.messages.isEmpty && widget.suggestedActions.isNotEmpty)
          _buildSuggestions(theme),
        // 输入区
        _buildInputBar(theme),
      ],
    );
  }

  Widget _buildChatArea(QThemeData theme) {
    if (widget.messages.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                gradient: theme.gradient,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.psychology, size: 32, color: QColors.pureWhite),
            ),
            SizedBox(height: QSpacing.md),
            Text(
              'AI助手已就绪',
              style: QTextStyles.titleMedium.copyWith(color: theme.textPrimary),
            ),
            SizedBox(height: QSpacing.xs),
            Text(
              '有什么可以帮你的？',
              style: QTextStyles.bodySmall.copyWith(color: theme.textHint),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      controller: _scrollController,
      padding: EdgeInsets.all(QSpacing.md),
      itemCount: widget.messages.length,
      separatorBuilder: (_, __) => SizedBox(height: QSpacing.sm),
      itemBuilder: (context, index) {
        return _buildBubble(widget.messages[index], theme);
      },
    );
  }

  Widget _buildBubble(QBrainChatMessage msg, QThemeData theme) {
    final isUser = msg.isUser;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        padding: EdgeInsets.symmetric(
          horizontal: QSpacing.md,
          vertical: QSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: isUser ? theme.primaryColor : theme.surfaceColor,
          borderRadius: isUser
              ? const BorderRadius.only(
                  topLeft: Radius.circular(QRadii.md),
                  topRight: Radius.circular(QRadii.md),
                  bottomLeft: Radius.circular(QRadii.md),
                  bottomRight: Radius.zero,
                )
              : const BorderRadius.only(
                  topLeft: Radius.circular(QRadii.md),
                  topRight: Radius.circular(QRadii.md),
                  bottomLeft: Radius.zero,
                  bottomRight: Radius.circular(QRadii.md),
                ),
          border: isUser
              ? null
              : Border.all(color: theme.textHint.withValues(alpha: 0.15)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              msg.content,
              style: QTextStyles.bodyMedium.copyWith(
                color: isUser ? QColors.pureWhite : theme.textPrimary,
              ),
            ),
            if (msg.isStreaming)
              Padding(
                padding: const EdgeInsets.only(top: QSpacing.xxs),
                child: SizedBox(
                  width: 12,
                  height: 12,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: isUser ? QColors.pureWhite : theme.primaryColor,
                  ),
                ),
              ),
            if (!msg.isStreaming)
              Padding(
                padding: const EdgeInsets.only(top: QSpacing.xxs),
                child: InkWell(
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: msg.content));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('已复制'),
                        duration: Duration(seconds: 1),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Icon(
                    Icons.copy,
                    size: 12,
                    color: isUser
                        ? QColors.pureWhite.withValues(alpha: 0.6)
                        : theme.textHint,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSuggestions(QThemeData theme) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: QSpacing.md,
        vertical: QSpacing.sm,
      ),
      child: Wrap(
        spacing: QSpacing.xs,
        runSpacing: QSpacing.xs,
        children: widget.suggestedActions.map((action) {
          return ActionChip(
            label: Text(
              action,
              style: QTextStyles.labelSmall.copyWith(color: theme.primaryColor),
            ),
            backgroundColor: theme.primaryColor.withValues(alpha: 0.08),
            side: BorderSide(color: theme.primaryColor.withValues(alpha: 0.2)),
            shape: const RoundedRectangleBorder(borderRadius: QRadii.xsRadius),
            onPressed: () => _send(action),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildInputBar(QThemeData theme) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        QSpacing.md,
        QSpacing.sm,
        QSpacing.sm,
        QSpacing.sm + MediaQuery.of(context).padding.bottom,
      ),
      decoration: BoxDecoration(
        color: theme.surfaceColor,
        border: Border(
          top: BorderSide(color: theme.textHint.withValues(alpha: 0.15)),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _inputController,
              onSubmitted: (_) => _sendFromInput(),
              style: QTextStyles.bodyMedium.copyWith(color: theme.textPrimary),
              decoration: InputDecoration(
                hintText: widget.placeholder,
                hintStyle: QTextStyles.bodyMedium.copyWith(
                  color: theme.textHint,
                ),
                filled: true,
                fillColor: theme.cardColor,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: QSpacing.md,
                  vertical: QSpacing.sm,
                ),
                border: OutlineInputBorder(
                  borderRadius: QRadii.mdRadius,
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          SizedBox(width: QSpacing.xs),
          // 语音输入按钮
          if (widget.onVoiceInput != null)
            Container(
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: QRadii.mdRadius,
                border: Border.all(color: theme.textHint.withValues(alpha: 0.15)),
              ),
              child: IconButton(
                icon: Icon(Icons.mic, color: theme.primaryColor, size: 20),
                onPressed: widget.onVoiceInput,
              ),
            ),
          if (widget.onVoiceInput != null) SizedBox(width: QSpacing.xs),
          Container(
            decoration: BoxDecoration(
              gradient: theme.gradient,
              borderRadius: QRadii.mdRadius,
            ),
            child: IconButton(
              icon: Icon(Icons.send, color: QColors.pureWhite, size: 20),
              onPressed: _sendFromInput,
            ),
          ),
        ],
      ),
    );
  }

  void _sendFromInput() {
    final text = _inputController.text.trim();
    if (text.isEmpty) return;
    _send(text);
  }
}
