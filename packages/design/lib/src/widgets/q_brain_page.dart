import 'package:flutter/material.dart';

import '../core/core.dart';
import '../manager/q_theme_provider.dart';
import '../theme/theme.dart';
import 'q_brain_chat.dart';
import 'q_brain_loading.dart';

/// AI 能力描述条目
class QBrainCapability {
  const QBrainCapability({
    required this.name,
    required this.description,
    this.icon,
  });

  /// 能力名称
  final String name;

  /// 能力简述
  final String description;

  /// 可选图标
  final IconData? icon;
}

/// AI 专属页面模板 - 页内覆盖层
///
/// 统一布局（从底部滑出的面板）：
/// - 拖拽条 + 标题栏 + 关闭按钮
/// - AI能力介绍标签
/// - 纯对话区
///
/// 各App只需传入标题、能力列表和AI回调即可。
/// 配合 QBrainFloating 使用，通过 setState 切换显示。
///
/// ```dart
/// Stack(
///   children: [
///     Scaffold(...),
///     if (_showBrainPage) QBrainPage(
///       appTitle: '清诚日历',
///       onClose: () => setState(() => _showBrainPage = false),
///       capabilities: [...],
///       chatMessages: state.messages,
///       onSendMessage: (text) => state.sendToBrain(text),
///     ),
///   ],
/// )
/// ```
class QBrainPage extends StatefulWidget {
  const QBrainPage({
    super.key,
    required this.appTitle,
    required this.onClose,
    required this.chatMessages,
    required this.onSendMessage,
    this.capabilities = const [],
    this.suggestedActions = const [],
    this.chatPlaceholder = '问AI助手...',
    this.isThinking = false,
  });

  /// 应用标题
  final String appTitle;

  /// 关闭回调
  final VoidCallback onClose;

  /// AI能力列表（展示给用户）
  final List<QBrainCapability> capabilities;

  /// AI 对话消息列表
  final List<QBrainChatMessage> chatMessages;

  /// 发送消息给AI的回调
  final Future<String> Function(String message) onSendMessage;

  /// 建议操作标签
  final List<String> suggestedActions;

  /// 对话输入框占位文本
  final String chatPlaceholder;

  /// AI是否正在思考
  final bool isThinking;

  @override
  State<QBrainPage> createState() => _QBrainPageState();
}

class _QBrainPageState extends State<QBrainPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _slideAnim = Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero)
        .animate(
          CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic),
        );
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _close() {
    _animController.reverse().then((_) => widget.onClose());
  }

  @override
  Widget build(BuildContext context) {
    final theme = QThemeProvider.of(context);
    final screenHeight = MediaQuery.of(context).size.height;
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
    final maxHeight = screenHeight * 0.85;

    return GestureDetector(
      onTap: _close,
      behavior: HitTestBehavior.opaque,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: GestureDetector(
          onTap: () {}, // 阻止点击穿透
          child: Padding(
            padding: EdgeInsets.only(bottom: keyboardHeight),
            child: SlideTransition(
              position: _slideAnim,
              child: Container(
                constraints: BoxConstraints(maxHeight: maxHeight),
                decoration: BoxDecoration(
                  color: theme.backgroundColor,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(24),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.15),
                      blurRadius: 20,
                      offset: const Offset(0, -4),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // 拖拽条
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        margin: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: theme.textHint.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    // 标题栏
                    _buildTitleBar(theme),
                    // 能力介绍
                    if (widget.capabilities.isNotEmpty)
                      _buildCapabilitiesBar(theme),
                    // AI思考动画
                    if (widget.isThinking)
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: QSpacing.sm),
                        child: QBrainLoading(size: 36),
                      ),
                    // 对话区
                    Flexible(
                      child: QBrainChat(
                        messages: widget.chatMessages,
                        onSendMessage: widget.onSendMessage,
                        suggestedActions: widget.suggestedActions,
                        placeholder: widget.chatPlaceholder,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTitleBar(QThemeData theme) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: QSpacing.md),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              gradient: theme.gradient,
              borderRadius: QRadii.xsRadius,
            ),
            child: Icon(Icons.psychology, size: 14, color: QColors.pureWhite),
          ),
          SizedBox(width: QSpacing.sm),
          Text(
            '${widget.appTitle} · AI',
            style: QTextStyles.titleSmall.copyWith(
              color: theme.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const Spacer(),
          IconButton(
            icon: Icon(Icons.close, size: 20, color: theme.textHint),
            onPressed: _close,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }

  /// 能力介绍条 - 水平滚动的标签
  Widget _buildCapabilitiesBar(QThemeData theme) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        QSpacing.md,
        QSpacing.sm,
        QSpacing.md,
        QSpacing.sm,
      ),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: theme.textHint.withValues(alpha: 0.08)),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '我可以帮你：',
            style: QTextStyles.labelSmall.copyWith(
              color: theme.textHint,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: QSpacing.xs),
          SizedBox(
            height: 28,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: widget.capabilities.length,
              separatorBuilder: (_, _) => SizedBox(width: QSpacing.xs),
              itemBuilder: (context, index) {
                final cap = widget.capabilities[index];
                return _buildCapabilityChip(cap, theme);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCapabilityChip(QBrainCapability cap, QThemeData theme) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: QSpacing.sm,
        vertical: QSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: theme.primaryColor.withValues(alpha: 0.06),
        borderRadius: QRadii.xsRadius,
        border: Border.all(color: theme.primaryColor.withValues(alpha: 0.15)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (cap.icon != null) ...[
            Icon(cap.icon, size: 12, color: theme.primaryColor),
            SizedBox(width: QSpacing.xxs),
          ],
          Text(
            cap.name,
            style: QTextStyles.labelSmall.copyWith(
              color: theme.primaryColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
