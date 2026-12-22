import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import '../../prompts/knowledge_articles.dart';
import '../../core/core.dart';
import '../chat/chat_screen.dart';

/// 科普文章详情页（家族新设计系统 · 火焰橙红）
///
/// 顶部自定义 AppBar + 主色淡底 hero + Markdown 分节卡片 + 底部 CTA。
class KnowledgeScreen extends StatelessWidget {
  final KnowledgeArticle article;

  const KnowledgeScreen({super.key, required this.article});

  @override
  Widget build(BuildContext context) {
    return Consumer<QThemeProvider>(
      builder: (context, themeProvider, child) {
        final theme = themeProvider.currentTheme;

        return Scaffold(
          backgroundColor: theme.backgroundColor,
          body: SafeArea(
            child: Column(
              children: [
                _buildAppBar(context, theme),
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHero(theme),
                        _buildContent(context, theme),
                      ],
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

  /// 自定义 AppBar：返回 + 图标 + 标题 + 分享
  Widget _buildAppBar(BuildContext context, QThemeData theme) {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: QSpacing.sm),
      decoration: BoxDecoration(
        color: theme.cardColor,
        border: Border(
          bottom: BorderSide(
            color: theme.textHint.withValues(alpha: 0.15),
          ),
        ),
      ),
      child: Row(
        children: [
          _buildIconButton(
            context,
            theme,
            AppIcons.back,
            () => Navigator.pop(context),
          ),
          Expanded(
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: theme.primaryColor.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(QRadii.sm),
                  ),
                  child: Icon(
                    _getIconForArticle(article.id),
                    color: theme.primaryColor,
                    size: 18,
                  ),
                ),
                const SizedBox(width: QSpacing.xs),
                Expanded(
                  child: Text(
                    article.title,
                    maxLines: 1,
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
          ),
          _buildIconButton(
            context,
            theme,
            AppIcons.share,
            () => _share(context, theme),
          ),
        ],
      ),
    );
  }

  Widget _buildIconButton(
    BuildContext context,
    QThemeData theme,
    IconData icon,
    VoidCallback onTap,
  ) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(QRadii.sm),
        child: SizedBox(
          width: 44,
          height: 44,
          child: Icon(icon, color: theme.textPrimary, size: 20),
        ),
      ),
    );
  }

  void _share(BuildContext context, QThemeData theme) {
    Clipboard.setData(ClipboardData(text: article.title));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('已复制文章标题，快去分享吧'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: theme.textPrimary,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  /// 文章 hero：主色 5% 淡底 + 底部圆角 + 64px 渐变图标 + 标题/副标题/胶囊
  Widget _buildHero(QThemeData theme) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(QSpacing.lg),
      decoration: BoxDecoration(
        color: theme.primaryColor.withValues(alpha: 0.05),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(QRadii.lg),
          bottomRight: Radius.circular(QRadii.lg),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [theme.primaryColor, theme.secondaryColor],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(QRadii.lg),
              boxShadow: QShadows.warmMd,
            ),
            child: Icon(
              _getIconForArticle(article.id),
              color: Colors.white,
              size: 32,
            ),
          ),
          const SizedBox(height: QSpacing.md),
          Text(
            article.title,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
              height: 1.2,
              color: theme.textPrimary,
            ),
          ),
          const SizedBox(height: QSpacing.xxs),
          Text(
            article.subtitle,
            style: TextStyle(
              fontSize: 14,
              height: 1.5,
              color: theme.textSecondary,
            ),
          ),
          const SizedBox(height: QSpacing.sm),
          _buildChip(theme, article.category),
        ],
      ),
    );
  }

  /// 分类胶囊：主色 10% 底 + 主色文字
  Widget _buildChip(QThemeData theme, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: theme.primaryColor.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(QRadii.full),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: theme.primaryColor,
          fontSize: 11,
          fontWeight: FontWeight.w600,
          height: 1,
          letterSpacing: 0.1,
        ),
      ),
    );
  }

  /// 正文：按 `##` 分节，每节独立白卡，flutter_markdown 渲染
  Widget _buildContent(BuildContext context, QThemeData theme) {
    final sections = _splitSections(article.content);
    final styleSheet = _buildMarkdownStyle(theme);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        QSpacing.md,
        QSpacing.sm,
        QSpacing.md,
        QSpacing.xl + MediaQuery.of(context).padding.bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (int i = 0; i < sections.length; i++) ...[
            _buildSectionCard(theme, sections[i], styleSheet),
            if (i < sections.length - 1) const SizedBox(height: QSpacing.sm),
          ],
          const SizedBox(height: QSpacing.sm),
          _buildCta(context, theme),
        ],
      ),
    );
  }

  Widget _buildSectionCard(
    QThemeData theme,
    String markdown,
    MarkdownStyleSheet styleSheet,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(QSpacing.md),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(QRadii.lg),
        boxShadow: QShadows.warmSm,
      ),
      child: MarkdownBody(
        data: markdown,
        selectable: true,
        styleSheet: styleSheet,
      ),
    );
  }

  /// Markdown 样式：对齐设计稿排版（标题 18/w700、正文 14/1.7、引用左主色边、行内代码主色）
  ///
  /// 注意：flutter_markdown 0.6.x 中列表项(li)与代码块(pre)复用 `p` 样式，
  /// 故正文与列表共用 14/1.7 排版；项目符号颜色由 `listBullet` 控制。
  MarkdownStyleSheet _buildMarkdownStyle(QThemeData theme) {
    final muted = theme.textHint.withValues(alpha: 0.10);
    final hairline = theme.textHint.withValues(alpha: 0.20);

    return MarkdownStyleSheet(
      h1: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w800,
        height: 1.2,
        color: theme.textPrimary,
      ),
      h1Padding: EdgeInsets.zero,
      h2: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        height: 1.3,
        color: theme.textPrimary,
      ),
      h2Padding: const EdgeInsets.only(bottom: QSpacing.sm),
      h3: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        height: 1.35,
        color: theme.textPrimary,
      ),
      h3Padding: const EdgeInsets.only(bottom: QSpacing.xs),
      p: TextStyle(
        fontSize: 14,
        height: 1.7,
        color: theme.textPrimary,
      ),
      pPadding: const EdgeInsets.only(bottom: QSpacing.sm),
      strong: TextStyle(
        fontWeight: FontWeight.w700,
        color: theme.primaryColor,
      ),
      em: TextStyle(
        fontStyle: FontStyle.normal,
        fontWeight: FontWeight.w600,
        color: theme.textPrimary,
      ),
      blockquote: TextStyle(
        fontSize: 14,
        height: 1.7,
        color: theme.textSecondary,
      ),
      blockquoteDecoration: BoxDecoration(
        color: muted,
        border: Border(
          left: BorderSide(color: theme.primaryColor, width: 3),
        ),
        borderRadius: const BorderRadius.only(
          topRight: Radius.circular(QRadii.sm),
          bottomRight: Radius.circular(QRadii.sm),
        ),
      ),
      blockquotePadding: const EdgeInsets.symmetric(
        horizontal: QSpacing.md,
        vertical: QSpacing.sm,
      ),
      code: TextStyle(
        fontFamily: 'monospace',
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: theme.primaryColor,
        backgroundColor: muted,
      ),
      codeblockDecoration: BoxDecoration(
        color: muted,
        borderRadius: BorderRadius.circular(QRadii.sm),
      ),
      codeblockPadding: const EdgeInsets.all(QSpacing.sm),
      listBullet: TextStyle(
        fontSize: 14,
        height: 1.7,
        color: theme.primaryColor,
      ),
      listBulletPadding: const EdgeInsets.only(right: QSpacing.xs),
      tableHead: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: theme.textPrimary,
      ),
      tableBody: TextStyle(
        fontSize: 13,
        height: 1.5,
        color: theme.textPrimary,
      ),
      tableBorder: TableBorder.all(color: hairline, width: 1),
      tableCellsPadding: const EdgeInsets.symmetric(
        horizontal: QSpacing.sm,
        vertical: QSpacing.xs,
      ),
      tableColumnWidth: const FlexColumnWidth(),
      a: TextStyle(
        color: theme.primaryColor,
        decoration: TextDecoration.underline,
      ),
      horizontalRuleDecoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: hairline, width: 1),
        ),
      ),
    );
  }

  /// 底部 CTA 卡片：阅读 → 提问
  Widget _buildCta(BuildContext context, QThemeData theme) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(QSpacing.lg),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(QRadii.lg),
        boxShadow: QShadows.warmMd,
      ),
      child: Column(
        children: [
          Text(
            '还有疑问？直接问我',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              height: 1.4,
              color: theme.textSecondary,
            ),
          ),
          const SizedBox(height: QSpacing.sm),
          _buildCtaButton(context, theme),
        ],
      ),
    );
  }

  Widget _buildCtaButton(BuildContext context, QThemeData theme) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ChatScreen(feature: null)),
          );
        },
        borderRadius: BorderRadius.circular(QRadii.md),
        child: Container(
          width: double.infinity,
          height: 44,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [theme.primaryColor, theme.secondaryColor],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(QRadii.md),
          ),
          child: const Center(
            child: Text(
              '开始对话',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// 将文章内容按 `##` 分节，剥离顶部 `#` 一级标题（已在 hero 展示）
  List<String> _splitSections(String content) {
    final lines = content.split('\n');

    // 跳过开头的空行与一级标题
    int i = 0;
    while (i < lines.length && lines[i].trim().isEmpty) {
      i++;
    }
    if (i < lines.length && lines[i].startsWith('# ')) {
      i++;
    }

    final sections = <String>[];
    var buffer = <String>[];

    void flush() {
      final text = buffer.join('\n').trim();
      if (text.isNotEmpty) {
        sections.add(text);
      }
      buffer = <String>[];
    }

    for (; i < lines.length; i++) {
      final line = lines[i];
      if (line.startsWith('## ')) {
        flush();
        buffer.add(line);
      } else {
        buffer.add(line);
      }
    }
    flush();

    return sections;
  }

  /// 文章图标映射（保留原有逻辑）
  IconData _getIconForArticle(String articleId) {
    switch (articleId) {
      case 'llm':
        return AppIcons.brain;
      case 'prompt':
        return AppIcons.text;
      case 'fine-tuning':
        return AppIcons.settings;
      case 'rag':
        return AppIcons.search;
      case 'agents':
        return AppIcons.robot;
      case 'multimodal':
        return AppIcons.image;
      case 'safety':
        return AppIcons.shield;
      case 'future':
        return AppIcons.rocket;
      default:
        return AppIcons.article;
    }
  }
}
