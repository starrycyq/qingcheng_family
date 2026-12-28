import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import 'package:ai_sdk/ai_sdk.dart';
import '../state/brain_state.dart';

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

class QAppConfigs {
  static const Map<String, AppSpecificConfig> configs = {
    'com.qingcheng.notes': AppSpecificConfig(
      appId: 'com.qingcheng.notes',
      appName: '笔记助手',
      systemPrompt: '你是清诚笔记的专属AI助手。你的职责是帮助用户管理和优化他们的笔记内容。\n\n你的核心能力：\n1. 帮助整理和优化笔记内容\n2. 提供写作建议和灵感\n3. 总结长篇笔记的要点\n4. 根据笔记内容生成标签\n5. 帮助用户发现笔记之间的关联\n\n请用简洁、专业但友好的语气回复。回复时优先考虑实用性。',
      welcomeMessage: '你好！我是笔记助手，可以帮你整理灵感、优化内容、生成摘要。有什么笔记需要我帮忙吗？',
      icon: Icons.edit_note,
      quickActions: ['帮我整理这段笔记', '给这篇笔记生成标签', '总结一下要点', '帮我扩展这个想法'],
    ),
    'com.qingcheng.health': AppSpecificConfig(
      appId: 'com.qingcheng.health',
      appName: '健康助手',
      systemPrompt: '你是清诚健康的专属AI助手。你的职责是帮助用户管理健康生活。\n\n你的核心能力：\n1. 分析用户的健康数据趋势\n2. 提供饮水、运动、睡眠建议\n3. 设置健康提醒\n4. 解答健康相关问题\n\n【重要】你可以直接帮用户记录数据。当你需要帮用户记录时，在回复末尾加上能力标记（带参数），系统会自动执行：\n- 记录饮水：[health:record_water:250]（参数为ml）\n- 记录体重：[health:record_weight:65]（参数为kg）\n- 记录吃药：[health:record_medicine]（打卡吃药）\n- 记录经期：[health:record_period]（记录经期开始）\n- 分析健康数据：[health:analyze]\n\n例如用户说"帮我记录250ml饮水"，你回复"已为你记录250ml饮水！"然后在末尾加上 [health:record_water:250]。\n\n请用温暖、关怀的语气回复。注意：你不是医生，遇到医疗问题请建议用户咨询专业人士。',
      welcomeMessage: '你好！我是健康助手，可以帮你分析健康数据、提供生活建议。今天感觉怎么样？',
      icon: Icons.favorite,
      quickActions: ['分析我最近的健康数据', '今天喝水够了吗', '给我一些运动建议', '如何改善睡眠质量'],
    ),
    'com.qingcheng.suiyinzi': AppSpecificConfig(
      appId: 'com.qingcheng.suiyinzi',
      appName: '财务助手',
      systemPrompt: '你是清诚碎银子的专属AI助手。你的职责是帮助用户管理个人财务。\n\n你的核心能力：\n1. 分析消费趋势和模式\n2. 提供预算建议\n3. 帮助记录和分类支出\n4. 发现省钱机会\n\n请用专业但平易近人的语气回复。注意保护用户的财务隐私。',
      welcomeMessage: '你好！我是财务助手，可以帮你分析消费、规划预算。有什么财务问题需要帮忙？',
      icon: Icons.account_balance_wallet,
      quickActions: ['分析本月消费情况', '帮我做个预算规划', '最近有什么省钱建议', '这笔消费应该记在哪个分类'],
    ),
    'com.qingcheng.calendar': AppSpecificConfig(
      appId: 'com.qingcheng.calendar',
      appName: '日程助手',
      systemPrompt: '你是清诚日程的专属AI助手。你的职责是帮助用户高效管理时间。\n\n你的核心能力：\n1. 帮助规划和优化日程\n2. 设置智能提醒\n3. 分析时间使用效率\n4. 提供时间管理建议\n\n请用高效、有条理的语气回复。帮助用户更好地掌控时间。',
      welcomeMessage: '你好！我是日程助手，可以帮你规划时间、设置提醒。今天有什么安排？',
      icon: Icons.calendar_today,
      quickActions: ['帮我规划今天的时间', '分析我最近的时间使用', '设置一个提醒', '如何提高工作效率'],
    ),
  };

  static AppSpecificConfig? getConfig(String appId) => configs[appId];

  static AppSpecificConfig getGenericConfig() => const AppSpecificConfig(
    appId: 'generic',
    appName: 'AI助手',
    systemPrompt: '你是AI 助手，一个友好、专业的AI助手。',
    welcomeMessage: '你好！我是AI 助手，有什么可以帮你的吗？',
    icon: Icons.psychology,
    quickActions: ['帮我搜索一些信息', '翻译一段文字', '解释一个概念', '帮我写点什么'],
  );
}

class AppSpecificChatScreen extends StatefulWidget {
  final String sourceAppId;
  final String? initialContext;
  final String? mode;

  const AppSpecificChatScreen({
    super.key,
    required this.sourceAppId,
    this.initialContext,
    this.mode,
  });

  @override
  State<AppSpecificChatScreen> createState() => _AppSpecificChatScreenState();
}

class _AppSpecificChatScreenState extends State<AppSpecificChatScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  final _focusNode = FocusNode();
  late final AppSpecificConfig _config;
  late final BrainState _brainState;

  @override
  void initState() {
    super.initState();
    _config =
        QAppConfigs.getConfig(widget.sourceAppId) ??
        QAppConfigs.getGenericConfig();

    final mainState = context.read<BrainState>();
    _brainState = BrainState(mainState.ai, mainState.registry);
    _initializeSession();

    if (widget.initialContext != null && widget.initialContext!.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _controller.text = '请帮我处理这段内容：\n${widget.initialContext}';
      });
    }
  }

  Future<void> _initializeSession() async {
    await _brainState.initialize();
    final existingConfig = _brainState.currentConfig;
    if (existingConfig != null && existingConfig.apiKey.isNotEmpty) {
      final config = existingConfig.copyWith(
        systemPrompt: _config.systemPrompt,
      );
      _brainState.setConfig(config);
      await _brainState.createNewSession(title: _config.appName);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    _brainState.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    _brainState.sendMessage(text);
    _controller.clear();
    _focusNode.requestFocus();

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

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);

    return ChangeNotifierProvider.value(
      value: _brainState,
      child: Scaffold(
        backgroundColor: theme.backgroundColor,
        appBar: _buildAppBar(theme),
        body: Column(
          children: [
            Expanded(
              child: Consumer<BrainState>(
                builder: (context, state, _) {
                  return state.messages.isEmpty
                      ? _buildEmptyState(theme, state)
                      : _buildMessageList(state, theme);
                },
              ),
            ),
            Divider(height: 1, color: theme.textHint.withValues(alpha: 0.1)),
            _buildInputBar(theme),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(QThemeData theme) {
    return AppBar(
      backgroundColor: theme.backgroundColor,
      surfaceTintColor: theme.backgroundColor,
      leading: IconButton(
        icon: Icon(Icons.arrow_back, color: theme.textPrimary),
        onPressed: () => Navigator.of(context).pop(),
      ),
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: theme.primaryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(7),
            ),
            child: Icon(_config.icon, size: 16, color: theme.primaryColor),
          ),
          const SizedBox(width: 8),
          Text(
            _config.appName,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: theme.textPrimary,
            ),
          ),
        ],
      ),
      centerTitle: true,
      actions: [
        Consumer<BrainState>(
          builder: (context, state, _) {
            if (state.messages.isEmpty) return const SizedBox.shrink();
            return IconButton(
              icon: Icon(Icons.delete_outline, color: theme.textSecondary),
              onPressed: () => _showClearDialog(context, state),
            );
          },
        ),
      ],
    );
  }

  Widget _buildEmptyState(QThemeData theme, BrainState state) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 72,
              height: 72,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: theme.primaryColor.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(_config.icon, size: 36, color: theme.primaryColor),
            ),
            const SizedBox(height: 20),
            Text(
              _config.appName,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: theme.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _config.welcomeMessage,
              style: TextStyle(
                fontSize: 14,
                color: theme.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 28),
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

  Widget _buildQuickChip(String text, QThemeData theme) {
    return ActionChip(
      label: Text(
        text,
        style: TextStyle(fontSize: 13, color: theme.primaryColor),
      ),
      backgroundColor: theme.primaryColor.withValues(alpha: 0.06),
      side: BorderSide(color: theme.primaryColor.withValues(alpha: 0.15)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      onPressed: () {
        _controller.text = text;
        _sendMessage();
      },
    );
  }

  Widget _buildMessageList(BrainState state, QThemeData theme) {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      itemCount: state.messages.length,
      itemBuilder: (context, index) {
        final message = state.messages[index];
        if (message.role == AiRole.system) return const SizedBox.shrink();
        return _buildMessageBubble(message, theme);
      },
    );
  }

  Widget _buildMessageBubble(AiMessage message, QThemeData theme) {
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
                _config.icon,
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
                color: isUser
                    ? theme.primaryColor.withValues(alpha: 0.08)
                    : theme.cardColor,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(12),
                  topRight: const Radius.circular(12),
                  bottomLeft: isUser
                      ? const Radius.circular(12)
                      : const Radius.circular(2),
                  bottomRight: isUser
                      ? const Radius.circular(2)
                      : const Radius.circular(12),
                ),
                border: isUser
                    ? null
                    : Border.all(color: theme.textHint.withValues(alpha: 0.08)),
              ),
              child: hasContent
                  ? Text(
                      message.content,
                      style: TextStyle(
                        fontSize: 14,
                        color: theme.textPrimary,
                        height: 1.6,
                      ),
                    )
                  : Text(
                      '思考中...',
                      style: TextStyle(fontSize: 14, color: theme.textHint),
                    ),
            ),
          ),
          if (isUser) const SizedBox(width: 42),
        ],
      ),
    );
  }

  Widget _buildInputBar(QThemeData theme) {
    return Consumer<BrainState>(
      builder: (context, state, _) {
        return Container(
          color: theme.cardColor,
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: SafeArea(
            bottom: false,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    focusNode: _focusNode,
                    style: TextStyle(fontSize: 14, color: theme.textPrimary),
                    decoration: InputDecoration(
                      hintText: '向${_config.appName}提问...',
                      hintStyle: TextStyle(fontSize: 14, color: theme.textHint),
                      filled: true,
                      fillColor: theme.backgroundColor,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide(
                          color: theme.textHint.withValues(alpha: 0.15),
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide(
                          color: theme.textHint.withValues(alpha: 0.15),
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide(color: theme.primaryColor),
                      ),
                    ),
                    onSubmitted: (_) => _sendMessage(),
                    textInputAction: TextInputAction.send,
                  ),
                ),
                const SizedBox(width: 8),
                Material(
                  color: state.isGenerating
                      ? theme.textHint.withValues(alpha: 0.2)
                      : theme.primaryColor,
                  borderRadius: BorderRadius.circular(20),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: state.isGenerating
                        ? null
                        : _sendMessage,
                    child: const Padding(
                      padding: EdgeInsets.all(10),
                      child: Icon(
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
      },
    );
  }

  void _showClearDialog(BuildContext context, BrainState state) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('清空对话'),
        content: const Text('确定要清空所有对话记录吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              state.clearChat();
              Navigator.pop(ctx);
            },
            child: const Text('清空'),
          ),
        ],
      ),
    );
  }
}