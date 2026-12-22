import 'package:flutter/material.dart';
import 'loading_animation.dart';

class AppSpecificConfig {
  final String appId;
  final String appName;
  final String systemPrompt;
  final String welcomeMessage;
  final IconData icon;
  final List<String> quickActions;

  const AppSpecificConfig({
    required this.appId,
    required this.appName,
    required this.systemPrompt,
    required this.welcomeMessage,
    required this.icon,
    this.quickActions = const [],
  });
}

class AppSpecificConfigs {
  static const Map<String, AppSpecificConfig> configs = {
    'com.qingcheng.notes': AppSpecificConfig(
      appId: 'com.qingcheng.notes',
      appName: '笔记助手',
      systemPrompt: '''你是清诚笔记的专属AI助手。你的职责是帮助用户管理和优化他们的笔记内容。

你的核心能力：
1. 帮助整理和优化笔记内容
2. 提供写作建议和灵感
3. 总结长篇笔记的要点
4. 根据笔记内容生成标签
5. 帮助用户发现笔记之间的关联

请用简洁、专业但友好的语气回复。回复时优先考虑实用性。''',
      welcomeMessage: '你好！我是笔记助手，可以帮你整理灵感、优化内容、生成摘要。有什么笔记需要我帮忙吗？',
      icon: Icons.edit_note,
      quickActions: ['帮我整理这段笔记', '给这篇笔记生成标签', '总结一下要点', '帮我扩展这个想法'],
    ),
    'com.qingcheng.health': AppSpecificConfig(
      appId: 'com.qingcheng.health',
      appName: '健康助手',
      systemPrompt: '''你是清诚健康的专属AI助手。你的职责是帮助用户管理健康生活。

你的核心能力：
1. 分析用户的健康数据趋势
2. 提供饮水、运动、睡眠建议
3. 设置健康提醒
4. 解答健康相关问题

请用温暖、关怀的语气回复。注意：你不是医生，遇到医疗问题请建议用户咨询专业人士。''',
      welcomeMessage: '你好！我是健康助手，可以帮你分析健康数据、提供生活建议。今天感觉怎么样？',
      icon: Icons.favorite,
      quickActions: ['分析我最近的健康数据', '今天喝水够了吗', '给我一些运动建议', '如何改善睡眠质量'],
    ),
    'com.qingcheng.suiyinzi': AppSpecificConfig(
      appId: 'com.qingcheng.suiyinzi',
      appName: '财务助手',
      systemPrompt: '''你是清诚碎银子的专属AI助手。你的职责是帮助用户管理个人财务。

你的核心能力：
1. 分析消费趋势和模式
2. 提供预算建议
3. 帮助记录和分类支出
4. 发现省钱机会

请用专业但平易近人的语气回复。注意保护用户的财务隐私。''',
      welcomeMessage: '你好！我是财务助手，可以帮你分析消费、规划预算。有什么财务问题需要帮忙？',
      icon: Icons.account_balance_wallet,
      quickActions: ['分析本月消费情况', '帮我做个预算规划', '最近有什么省钱建议', '这笔消费应该记在哪个分类'],
    ),
    'com.qingcheng.calendar': AppSpecificConfig(
      appId: 'com.qingcheng.calendar',
      appName: '日程助手',
      systemPrompt: '''你是清诚日程的专属AI助手。你的职责是帮助用户高效管理时间。

你的核心能力：
1. 帮助规划和优化日程
2. 设置智能提醒
3. 分析时间使用效率
4. 提供时间管理建议

请用高效、有条理的语气回复。帮助用户更好地掌控时间。''',
      welcomeMessage: '你好！我是日程助手，可以帮你规划时间、设置提醒。今天有什么安排？',
      icon: Icons.calendar_today,
      quickActions: ['帮我规划今天的时间', '分析我最近的时间使用', '设置一个提醒', '如何提高工作效率'],
    ),
  };

  static AppSpecificConfig? getConfig(String appId) => configs[appId];

  static AppSpecificConfig getGenericConfig() => const AppSpecificConfig(
    appId: 'generic',
    appName: 'AI助手',
    systemPrompt: '你是清诚AI，一个友好、专业的AI助手。',
    welcomeMessage: '你好！我是清诚AI，有什么可以帮你的吗？',
    icon: Icons.psychology,
    quickActions: ['帮我搜索一些信息', '翻译一段文字', '解释一个概念', '帮我写点什么'],
  );
}

typedef SendMessageCallback = void Function(String message);

class AiPageWidget extends StatefulWidget {
  final String sourceAppId;
  final String? initialContext;
  final String? mode;
  final SendMessageCallback? onSendMessage;
  final VoidCallback? onClose;

  const AiPageWidget({
    super.key,
    required this.sourceAppId,
    this.initialContext,
    this.mode,
    this.onSendMessage,
    this.onClose,
  });

  @override
  State<AiPageWidget> createState() => _AiPageWidgetState();
}

class _AiPageWidgetState extends State<AiPageWidget> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _focusNode = FocusNode();
  late final AppSpecificConfig _config;
  final List<_ChatMessage> _messages = [];
  bool _isGenerating = false;

  @override
  void initState() {
    super.initState();
    _config =
        AppSpecificConfigs.getConfig(widget.sourceAppId) ??
        AppSpecificConfigs.getGenericConfig();

    if (widget.initialContext != null && widget.initialContext!.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _controller.text = '请帮我处理这段内容：\n${widget.initialContext}';
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final text = _controller.text.trim();
    if (text.isEmpty || _isGenerating) return;

    setState(() {
      _messages.add(
        _ChatMessage(
          role: _MessageRole.user,
          content: text,
          timestamp: DateTime.now(),
        ),
      );
      _isGenerating = true;
    });

    _controller.clear();
    _focusNode.requestFocus();

    widget.onSendMessage?.call(text);

    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void addAssistantMessage(String content) {
    setState(() {
      _messages.add(
        _ChatMessage(
          role: _MessageRole.assistant,
          content: content,
          timestamp: DateTime.now(),
        ),
      );
      _isGenerating = false;
    });
  }

  void setGenerating(bool generating) {
    setState(() {
      _isGenerating = generating;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          _buildHeader(theme),
          Expanded(
            child: _messages.isEmpty
                ? _buildEmptyState(theme)
                : _buildMessageList(theme),
          ),
          _buildInputArea(theme),
        ],
      ),
    );
  }

  Widget _buildHeader(ThemeData theme) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        16,
        12,
        16,
        12 + MediaQuery.of(context).padding.top,
      ),
      decoration: BoxDecoration(
        color: theme.cardColor,
        boxShadow: [
          BoxShadow(
            color: theme.primaryColor.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  theme.primaryColor,
                  theme.primaryColor.withValues(alpha: 0.7),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(_config.icon, size: 22, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _config.appName,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '专属AI服务',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.textTheme.bodySmall?.color,
                  ),
                ),
              ],
            ),
          ),
          if (widget.onClose != null)
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: widget.onClose,
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AiLoadingAnimation(size: 80, primaryColor: theme.primaryColor),
            const SizedBox(height: 24),
            Text(
              _config.appName,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _config.welcomeMessage,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.textTheme.bodySmall?.color,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: _config.quickActions
                  .map((action) => _buildQuickChip(action, theme))
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickChip(String text, ThemeData theme) {
    return ActionChip(
      label: Text(
        text,
        style: TextStyle(color: theme.primaryColor, fontSize: 13),
      ),
      backgroundColor: theme.primaryColor.withValues(alpha: 0.1),
      side: BorderSide(color: theme.primaryColor.withValues(alpha: 0.2)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      onPressed: () {
        _controller.text = text;
        _sendMessage();
      },
    );
  }

  Widget _buildMessageList(ThemeData theme) {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      itemCount: _messages.length,
      itemBuilder: (context, index) {
        final message = _messages[index];
        return _buildMessageBubble(message, theme);
      },
    );
  }

  Widget _buildMessageBubble(_ChatMessage message, ThemeData theme) {
    final isUser = message.role == _MessageRole.user;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: isUser
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        children: [
          if (!isUser) ...[
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    theme.primaryColor,
                    theme.primaryColor.withValues(alpha: 0.7),
                  ],
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(_config.icon, size: 20, color: Colors.white),
            ),
            const SizedBox(width: 10),
          ],
          Flexible(
            child: Container(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.7,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isUser ? theme.primaryColor : theme.cardColor,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(18),
                  topRight: const Radius.circular(18),
                  bottomLeft: Radius.circular(isUser ? 18 : 4),
                  bottomRight: Radius.circular(isUser ? 4 : 18),
                ),
                boxShadow: [
                  BoxShadow(
                    color: (isUser ? theme.primaryColor : Colors.black)
                        .withValues(alpha: 0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                message.content,
                style: TextStyle(
                  color: isUser
                      ? Colors.white
                      : theme.textTheme.bodyLarge?.color,
                  fontSize: 15,
                  height: 1.4,
                ),
              ),
            ),
          ),
          if (isUser) ...[
            const SizedBox(width: 10),
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: theme.primaryColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(Icons.person, size: 20, color: theme.primaryColor),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInputArea(ThemeData theme) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        16,
        12,
        16,
        12 + MediaQuery.of(context).padding.bottom,
      ),
      decoration: BoxDecoration(
        color: theme.cardColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: theme.scaffoldBackgroundColor,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: _focusNode.hasFocus
                      ? theme.primaryColor.withValues(alpha: 0.5)
                      : Colors.grey.withValues(alpha: 0.2),
                ),
              ),
              child: TextField(
                controller: _controller,
                focusNode: _focusNode,
                style: const TextStyle(fontSize: 15),
                decoration: InputDecoration(
                  hintText: '向${_config.appName}提问...',
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                ),
                onSubmitted: (_) => _sendMessage(),
                maxLines: null,
                textInputAction: TextInputAction.send,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  theme.primaryColor,
                  theme.primaryColor.withValues(alpha: 0.8),
                ],
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: IconButton(
              onPressed: _isGenerating ? null : _sendMessage,
              icon: _isGenerating
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.send, color: Colors.white, size: 20),
            ),
          ),
        ],
      ),
    );
  }
}

enum _MessageRole { user, assistant }

class _ChatMessage {
  final _MessageRole role;
  final String content;
  final DateTime timestamp;

  _ChatMessage({
    required this.role,
    required this.content,
    required this.timestamp,
  });
}
