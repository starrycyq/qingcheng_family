import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import 'package:storage/storage.dart';
import '../../prompts/roast_templates.dart';
import '../../services/service_locator.dart';
import '../../models/message.dart';
import '../../core/core.dart';

/// 对话页面 - 通用吐槽对话（家族新设计系统 · 火焰橙红）
///
/// 对齐设计稿 chat-empty.html / chat-active.html：
/// - AppBar：返回 + 功能图标砖 + 功能名 + 强度选择 chip + 清空按钮
/// - 场景横幅 + 每日次数提示
/// - 消息列表：系统气泡 / 用户气泡(右) / AI气泡(左, Markdown) / AIYA时刻气泡
/// - 底部：AIYA时刻按钮 + 输入栏（自适应高度 + 发送）
class ChatScreen extends StatefulWidget {
  final RoastFeature? feature;

  const ChatScreen({super.key, this.feature});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final _aiService = ServiceLocator().aiService;
  final _storage = QingChengStorage.instance;
  final List<Message> _messages = [];

  bool _isLoading = false;
  bool _isAiyaMomentLoading = false;
  String _selectedLevel = 'gentle';
  String? _apiKey;
  String? _providerId;

  // 流式输出相关
  Message? _currentAiMessage;
  final StringBuffer _streamBuffer = StringBuffer();
  StreamSubscription? _streamSubscription;

  // 吐槽次数统计
  int _todayRoastCount = 0;
  static const int _maxRoastPerDay = 10;

  @override
  void initState() {
    super.initState();
    _loadSettings();

    // 显示系统提示
    if (widget.feature != null) {
      _showSystemPrompt();
    }
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    _streamSubscription?.cancel();
    super.dispose();
  }

  Future<void> _loadSettings() async {
    final apiKey = _storage.getConfig('api_key');
    final providerId = _storage.getConfig('provider_id');
    final level = _storage.getConfig('roast_level');
    final count = _storage.getConfig('roast_count');

    if (!mounted) return;

    setState(() {
      _apiKey = apiKey;
      _providerId = providerId ?? 'deepseek';
      _selectedLevel = level ?? 'gentle';
      _todayRoastCount = int.tryParse(count ?? '0') ?? 0;
    });

    if (_apiKey != null && _providerId != null) {
      _aiService.setProvider(_providerId!, _apiKey!);
    }
  }

  void _showSystemPrompt() {
    // 显示系统提示（用户进入时看到的引导）
    if (widget.feature?.systemPrompt != null) {
      setState(() {
        _messages.add(
          Message(
            content:
                '**${widget.feature!.name}** 已就位。\n\n${widget.feature!.systemPrompt}',
            isUser: false,
            isSystem: true,
          ),
        );
      });
    }
  }

  Future<void> _saveRoastCount() async {
    await _storage.setConfig('roast_count', _todayRoastCount.toString());
  }

  void _showRoastLimitDialog(QThemeData theme) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: theme.surfaceColor,
        shape: RoundedRectangleBorder(borderRadius: theme.borderRadius),
        title: Text(
          '哎呀，灵感枯竭了',
          style: TextStyle(
            color: theme.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '吐槽归吐槽，生活还要继续。\n休息一下，明天再来？',
              style: TextStyle(color: theme.textSecondary),
            ),
            const SizedBox(height: QSpacing.lg),
            Container(
              padding: const EdgeInsets.all(QSpacing.md),
              decoration: BoxDecoration(
                color: theme.primaryColor.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(QRadii.md),
              ),
              child: Text(
                '【今日吐槽统计】\n'
                '${widget.feature?.name ?? '吐槽'}: $_todayRoastCount次',
                style: TextStyle(color: theme.textSecondary, fontSize: 12),
              ),
            ),
            const SizedBox(height: QSpacing.lg),
            Text(
              '小建议：出去走走，晒晒太阳，世界其实没那么糟。',
              style: TextStyle(color: theme.textHint, fontSize: 12),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              '好的，休息一下',
              style: TextStyle(color: theme.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _continueSendMessage();
            },
            child: Text(
              '继续吐槽',
              style: TextStyle(
                color: theme.primaryColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _sendMessage() {
    final theme = context.read<QThemeProvider>().currentTheme;
    if (_todayRoastCount >= _maxRoastPerDay) {
      _showRoastLimitDialog(theme);
      return;
    }
    _continueSendMessage();
  }

  Future<void> _continueSendMessage() async {
    final text = _inputController.text.trim();
    if (text.isEmpty || _isLoading) return;

    if (_apiKey == null) {
      _showError('请先在设置页面配置API Key');
      return;
    }

    // 添加用户消息
    setState(() {
      _messages.add(Message(content: text, isUser: true));
      _isLoading = true;
    });

    _inputController.clear();
    _scrollToBottom();

    try {
      // 创建新的AI消息
      setState(() {
        _currentAiMessage = Message(content: '', isUser: false);
        _messages.add(_currentAiMessage!);
        _streamBuffer.clear();
      });

      // 使用流式输出
      _streamSubscription = _aiService
          .chatStream(
            featureId: widget.feature?.id ?? 'general',
            userInput: text,
            level: _selectedLevel,
            history: _messages
                .where(
                  (m) =>
                      !m.isSystem && !m.isAiyaMoment && m != _currentAiMessage,
                )
                .toList(),
          )
          .listen(
            (response) {
              if (!mounted) return;

              if (response.success) {
                setState(() {
                  _streamBuffer.write(response.content);
                  if (_currentAiMessage != null) {
                    _currentAiMessage = _currentAiMessage!.copyWith(
                      content: _streamBuffer.toString(),
                    );
                  }
                });
                _scrollToBottom();
              } else {
                _showError(response.error ?? '请求失败');
              }
            },
            onDone: () {
              if (!mounted) return;

              setState(() {
                _isLoading = false;
                _todayRoastCount++;
                _currentAiMessage = null;
              });
              _saveRoastCount();
            },
            onError: (e) {
              if (!mounted) return;

              setState(() {
                _isLoading = false;
                _currentAiMessage = null;
              });
              _showError('发生错误: $e');
            },
          );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _currentAiMessage = null;
      });
      _showError('发生错误: $e');
    }
  }

  Future<void> _requestAiyaMoment() async {
    if (_isAiyaMomentLoading || _messages.isEmpty) return;

    if (_apiKey == null) {
      _showError('请先配置API Key');
      return;
    }

    setState(() {
      _isAiyaMomentLoading = true;
    });

    try {
      // 获取最近的对话内容作为上下文
      final recentMessages = _messages
          .where((m) => !m.isSystem && !m.isAiyaMoment)
          .toList();

      final lastSix = recentMessages.length > 6
          ? recentMessages.sublist(recentMessages.length - 6)
          : recentMessages;

      final contextText = lastSix
          .map((m) => m.isUser ? '用户: ${m.content}' : 'AI: ${m.content}')
          .join('\n');

      final response = await _aiService.requestAiyaMoment(
        contextSummary: contextText,
      );

      if (!mounted) return;

      if (response.success) {
        setState(() {
          _messages.add(
            Message(
              content: response.content,
              isUser: false,
              isAiyaMoment: true,
            ),
          );
        });
      } else {
        _showError(response.error ?? '获取AIYA时刻失败');
      }
    } catch (e) {
      if (!mounted) return;
      _showError('发生错误: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isAiyaMomentLoading = false;
        });
      }
      _scrollToBottom();
    }
  }

  void _showError(String message) {
    setState(() {
      _messages.add(Message(content: message, isUser: false));
    });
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

  void _copyMessage(String content) {
    Clipboard.setData(ClipboardData(text: content));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('已复制到剪贴板'),
        backgroundColor: theme.successColor,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  QThemeData get theme => context.read<QThemeProvider>().currentTheme;

  void _clearChat() {
    setState(() {
      _messages.clear();
    });
    if (widget.feature != null) {
      _showSystemPrompt();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<QThemeProvider>(builder: (context, themeProvider, _) {
      final theme = themeProvider.currentTheme;
      final hasUserMessage =
          _messages.any((m) => !m.isSystem && m.isUser);

      return Scaffold(
        backgroundColor: theme.backgroundColor,
        appBar: _buildAppBar(theme),
        body: Column(
          children: [
            // 场景横幅 + 每日次数提示
            if (widget.feature?.background != null ||
                (_todayRoastCount >= _maxRoastPerDay - 3 &&
                    _todayRoastCount < _maxRoastPerDay))
              _buildBanners(theme),

            // 消息列表
            Expanded(
              child: _messages.isEmpty
                  ? _buildEmptyState(theme)
                  : ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.all(QSpacing.sm),
                      itemCount: _messages.length,
                      itemBuilder: (context, index) {
                        return _AnimatedMessageBubble(
                          message: _messages[index],
                          index: index,
                          theme: theme,
                          child: _buildMessageBubble(_messages[index], theme),
                        );
                      },
                    ),
            ),

            // 底部操作区：AIYA按钮 + 输入栏
            _buildFooter(theme, hasUserMessage),
          ],
        ),
      );
    });
  }

  /// AppBar：返回 + 功能图标砖 + 功能名 + 强度 chip + 清空
  PreferredSizeWidget _buildAppBar(QThemeData theme) {
    final feature = widget.feature;
    return AppBar(
      backgroundColor: theme.cardColor,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      leading: IconButton(
        icon: Icon(AppIcons.back, color: theme.textPrimary, size: 20),
        onPressed: () => Navigator.pop(context),
      ),
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (feature != null) ...[
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: theme.primaryColor.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(QRadii.sm),
              ),
              child: Icon(
                feature.iconData,
                size: 18,
                color: theme.primaryColor,
              ),
            ),
            const SizedBox(width: QSpacing.xs),
          ],
          Flexible(
            child: Text(
              feature?.name ?? 'AIYA',
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                height: 1.2,
                color: theme.textPrimary,
              ),
            ),
          ),
        ],
      ),
      actions: [
        if (feature != null) ...[
          _buildLevelSelector(theme),
          const SizedBox(width: QSpacing.xxs),
        ],
        IconButton(
          icon: Icon(AppIcons.delete, color: theme.textSecondary, size: 22),
          onPressed: _clearChat,
          tooltip: '清空对话',
        ),
        const SizedBox(width: QSpacing.xxs),
      ],
      shape: Border(
        bottom: BorderSide(color: theme.textHint.withValues(alpha: 0.15)),
      ),
    );
  }

  /// 场景横幅 + 每日次数提示
  Widget _buildBanners(QThemeData theme) {
    return Padding(
      padding: const EdgeInsets.all(QSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.feature?.background != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: QSpacing.sm,
                vertical: QSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: theme.primaryColor.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(QRadii.sm),
              ),
              child: Row(
                children: [
                  Icon(
                    AppIcons.info,
                    size: 14,
                    color: theme.textSecondary,
                  ),
                  const SizedBox(width: QSpacing.xs),
                  Expanded(
                    child: Text(
                      '场景：${widget.feature!.background}',
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.4,
                        color: theme.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          if (_todayRoastCount >= _maxRoastPerDay - 3 &&
              _todayRoastCount < _maxRoastPerDay) ...[
            const SizedBox(height: QSpacing.xs),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: QSpacing.sm,
                vertical: QSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: theme.warningColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(QRadii.sm),
              ),
              child: Row(
                children: [
                  Icon(
                    AppIcons.warning,
                    size: 14,
                    color: theme.warningColor,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '今日吐槽次数：$_todayRoastCount/$_maxRoastPerDay，快到极限啦',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: theme.warningColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// 空状态：渐变图标砖 + 描述 + 占位提示卡
  Widget _buildEmptyState(QThemeData theme) {
    final feature = widget.feature;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: QSpacing.md,
          vertical: QSpacing.xl,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 80px 渐变图标砖
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                gradient: theme.gradient,
                borderRadius: BorderRadius.circular(QRadii.lg),
                boxShadow: QShadows.warmLg,
              ),
              child: Icon(
                feature?.iconData ?? AppIcons.chatBubble,
                size: 36,
                color: theme.surfaceColor,
              ),
            ),
            const SizedBox(height: QSpacing.lg),
            Text(
              feature?.description ?? '有什么想说的？',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                height: 1.5,
                color: theme.textSecondary,
              ),
            ),
            if (feature != null && feature.placeholder.isNotEmpty) ...[
              const SizedBox(height: QSpacing.lg),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 320),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(QSpacing.md),
                  decoration: BoxDecoration(
                    color: theme.cardColor,
                    borderRadius: BorderRadius.circular(QRadii.md),
                    boxShadow: QShadows.warmSm,
                  ),
                  child: Text(
                    feature.placeholder,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.6,
                      color: theme.textHint,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// 消息气泡：系统 / 用户 / AI / AIYA时刻
  Widget _buildMessageBubble(Message message, QThemeData theme) {
    final isUser = message.isUser;
    final isSystem = message.isSystem;
    final isAiyaMoment = message.isAiyaMoment;
    final isStreaming = message == _currentAiMessage;

    final screenMaxWidth = MediaQuery.of(context).size.width;
    final maxWidth = isUser ? screenMaxWidth * 0.75 : screenMaxWidth * 0.82;

    // 背景与边框
    Color bgColor;
    Color? textColor;
    Border? border;

    if (isUser) {
      bgColor = theme.primaryColor;
      textColor = theme.surfaceColor;
    } else if (isSystem) {
      bgColor = theme.primaryColor.withValues(alpha: 0.08);
      border = Border.all(color: theme.primaryColor.withValues(alpha: 0.20));
    } else if (isAiyaMoment) {
      bgColor = theme.warningColor.withValues(alpha: 0.08);
      border = Border.all(color: theme.warningColor.withValues(alpha: 0.30));
    } else {
      bgColor = theme.cardColor;
      border = Border.all(color: theme.textHint.withValues(alpha: 0.15));
    }

    // 圆角：用户右下尖角，AI 左下尖角
    BorderRadius borderRadius;
    if (isUser) {
      borderRadius = const BorderRadius.only(
        topLeft: Radius.circular(16),
        topRight: Radius.circular(16),
        bottomLeft: Radius.circular(16),
        bottomRight: Radius.circular(4),
      );
    } else if (isSystem || isAiyaMoment) {
      borderRadius = BorderRadius.circular(QRadii.lg);
    } else {
      borderRadius = const BorderRadius.only(
        topLeft: Radius.circular(16),
        topRight: Radius.circular(16),
        bottomLeft: Radius.circular(4),
        bottomRight: Radius.circular(16),
      );
    }

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: QSpacing.xxs),
        child: Material(
          // 背景色置于 Material，保证 InkWell 水波纹可见
          color: bgColor,
          borderRadius: borderRadius,
          child: InkWell(
            onLongPress: () {
              if (!isUser && !isSystem) {
                _copyMessage(message.content);
              }
            },
            borderRadius: borderRadius,
            child: Container(
              padding: const EdgeInsets.all(QSpacing.sm),
              constraints: BoxConstraints(maxWidth: maxWidth),
              decoration: BoxDecoration(
                borderRadius: borderRadius,
                border: border,
                boxShadow:
                    (!isUser && !isSystem) ? QShadows.warmSm : null,
              ),
              child: _buildBubbleContent(
                message,
                theme,
                isUser: isUser,
                isSystem: isSystem,
                isAiyaMoment: isAiyaMoment,
                isStreaming: isStreaming,
                textColor: textColor,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBubbleContent(
    Message message,
    QThemeData theme, {
    required bool isUser,
    required bool isSystem,
    required bool isAiyaMoment,
    required bool isStreaming,
    Color? textColor,
  }) {
    if (isUser) {
      return Text(
        message.content,
        style: TextStyle(
          fontSize: 14,
          height: 1.5,
          color: textColor,
        ),
      );
    }

    // AI / 系统 / AIYA 共用 Markdown 渲染
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!isSystem && !isAiyaMoment)
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (isStreaming)
                SizedBox(
                  width: 12,
                  height: 12,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: theme.primaryColor,
                  ),
                ),
              if (isStreaming) const SizedBox(width: QSpacing.xs),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => _copyMessage(message.content),
                  borderRadius: BorderRadius.circular(QRadii.sm),
                  child: Padding(
                    padding: const EdgeInsets.all(2),
                    child: Icon(
                      AppIcons.copy,
                      size: 14,
                      color: theme.textHint,
                    ),
                  ),
                ),
              ),
            ],
          ),
        if (isAiyaMoment) ...[
          Text(
            'AIYA时刻',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              height: 1.3,
              color: theme.warningColor,
            ),
          ),
          const SizedBox(height: QSpacing.xxs),
        ],
        MarkdownBody(
          data: message.content,
          styleSheet: _buildMarkdownStyle(theme),
        ),
      ],
    );
  }

  MarkdownStyleSheet _buildMarkdownStyle(QThemeData theme) {
    return MarkdownStyleSheet(
      p: TextStyle(color: theme.textPrimary, fontSize: 14, height: 1.6),
      h1: TextStyle(
        fontWeight: FontWeight.w800,
        color: theme.textPrimary,
        fontSize: 20,
      ),
      h2: TextStyle(
        fontWeight: FontWeight.w700,
        color: theme.textPrimary,
        fontSize: 18,
      ),
      h3: TextStyle(
        fontWeight: FontWeight.w700,
        color: theme.textPrimary,
        fontSize: 16,
      ),
      strong: TextStyle(
        fontWeight: FontWeight.w700,
        color: theme.textPrimary,
      ),
      code: TextStyle(
        backgroundColor: theme.textHint.withValues(alpha: 0.10),
        color: theme.primaryColor,
        fontSize: 13,
      ),
      blockquote: TextStyle(
        color: theme.textSecondary,
        fontSize: 14,
        height: 1.6,
      ),
      blockquoteDecoration: BoxDecoration(
        border: Border(
          left: BorderSide(color: theme.primaryColor, width: 3),
        ),
      ),
      tableHead: TextStyle(
        fontWeight: FontWeight.w700,
        color: theme.textPrimary,
        fontSize: 12,
      ),
      tableBody: TextStyle(
        color: theme.textSecondary,
        fontSize: 12,
      ),
      tableBorder: TableBorder.all(
        color: theme.textHint.withValues(alpha: 0.2),
        width: 1,
      ),
      listBullet: TextStyle(color: theme.textSecondary, fontSize: 14),
    );
  }

  /// 吐槽强度选择器（PopupMenuButton，chip 样式）
  Widget _buildLevelSelector(QThemeData theme) {
    final currentLevel = RoastTemplates.levels[_selectedLevel];
    final currentName = currentLevel?.name.split(' ').first ?? '温和';

    return PopupMenuButton<String>(
      color: theme.cardColor,
      elevation: 8,
      position: PopupMenuPosition.under,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(QRadii.md),
      ),
      child: Container(
        height: 30,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: theme.primaryColor.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(QRadii.full),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(AppIcons.tune, size: 14, color: theme.primaryColor),
            const SizedBox(width: 4),
            Text(
              currentName,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: theme.primaryColor,
              ),
            ),
          ],
        ),
      ),
      onSelected: (value) {
        setState(() {
          _selectedLevel = value;
        });
        _storage.setConfig('roast_level', value);
      },
      itemBuilder: (context) {
        return RoastTemplates.levels.entries.map((entry) {
          final level = entry.value;
          final isSelected = _selectedLevel == entry.key;
          final name = level.name.split(' ').first;

          return PopupMenuItem<String>(
            value: entry.key,
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? theme.primaryColor
                        : theme.textHint.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(QRadii.sm),
                  ),
                  child: Icon(
                    isSelected ? AppIcons.success : AppIcons.tune,
                    size: 16,
                    color: isSelected
                        ? theme.surfaceColor
                        : theme.textSecondary,
                  ),
                ),
                const SizedBox(width: QSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w400,
                          color: isSelected
                              ? theme.primaryColor
                              : theme.textPrimary,
                        ),
                      ),
                      Text(
                        level.description,
                        style: TextStyle(
                          fontSize: 11,
                          color: theme.textHint,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }).toList();
      },
    );
  }

  /// 底部操作区：AIYA时刻按钮 + 输入栏
  Widget _buildFooter(QThemeData theme, bool hasUserMessage) {
    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        border: Border(
          top: BorderSide(color: theme.textHint.withValues(alpha: 0.15)),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (hasUserMessage) _buildAiyaMomentButton(theme),
            _buildInputArea(theme),
          ],
        ),
      ),
    );
  }

  /// AIYA时刻按钮：全宽暖色渐变
  Widget _buildAiyaMomentButton(QThemeData theme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        QSpacing.sm,
        QSpacing.sm,
        QSpacing.sm,
        QSpacing.xs,
      ),
      child: SizedBox(
        width: double.infinity,
        height: 48,
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(QRadii.md),
          child: InkWell(
            onTap: _isAiyaMomentLoading ? null : _requestAiyaMoment,
            borderRadius: BorderRadius.circular(QRadii.md),
            child: Ink(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [theme.warningColor, const Color(0xFFB45309)],
                ),
                borderRadius: BorderRadius.circular(QRadii.md),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (_isAiyaMomentLoading)
                    SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: theme.surfaceColor,
                      ),
                    )
                  else
                    Icon(
                      AppIcons.sparkles,
                      size: 18,
                      color: theme.surfaceColor,
                    ),
                  const SizedBox(width: QSpacing.xs),
                  Text(
                    _isAiyaMomentLoading ? '生成中...' : 'AIYA时刻',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: theme.surfaceColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// 输入栏：自适应高度输入框 + 发送按钮
  Widget _buildInputArea(QThemeData theme) {
    return Padding(
      padding: const EdgeInsets.all(QSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Container(
              constraints: const BoxConstraints(maxHeight: 120),
              decoration: BoxDecoration(
                color: theme.textHint.withValues(alpha: 0.08),
                border: Border.all(color: theme.textHint.withValues(alpha: 0.20)),
                borderRadius: BorderRadius.circular(QRadii.full),
              ),
              child: TextField(
                controller: _inputController,
                enabled: !_isLoading,
                maxLines: null,
                minLines: 1,
                textInputAction: TextInputAction.newline,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.5,
                  color: theme.textPrimary,
                ),
                decoration: InputDecoration(
                  isDense: true,
                  hintText: '有什么想吐槽的...',
                  hintStyle: TextStyle(color: theme.textHint),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: QSpacing.md,
                    vertical: QSpacing.sm,
                  ),
                ),
                onSubmitted: (_) => _sendMessage(),
              ),
            ),
          ),
          const SizedBox(width: QSpacing.xs),
          // 发送按钮（渐变圆形）
          SizedBox(
            width: 44,
            height: 44,
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(QRadii.full),
              child: InkWell(
                onTap: _isLoading ? null : _sendMessage,
                borderRadius: BorderRadius.circular(QRadii.full),
                child: Ink(
                  decoration: BoxDecoration(
                    gradient: theme.gradient,
                    borderRadius: BorderRadius.circular(QRadii.full),
                  ),
                  child: Icon(
                    _isLoading ? AppIcons.loading : AppIcons.send,
                    size: 20,
                    color: theme.surfaceColor,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 动画消息气泡
class _AnimatedMessageBubble extends StatefulWidget {
  final Message message;
  final int index;
  final QThemeData theme;
  final Widget child;

  const _AnimatedMessageBubble({
    required this.message,
    required this.index,
    required this.theme,
    required this.child,
  });

  @override
  State<_AnimatedMessageBubble> createState() => _AnimatedMessageBubbleState();
}

class _AnimatedMessageBubbleState extends State<_AnimatedMessageBubble>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _opacityAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacityAnimation,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.3),
          end: Offset.zero,
        ).animate(_animation),
        child: widget.child,
      ),
    );
  }
}
