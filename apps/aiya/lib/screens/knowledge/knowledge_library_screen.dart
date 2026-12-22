import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import '../../prompts/knowledge_articles.dart';
import '../../core/core.dart';
import '../chat/chat_screen.dart';
import 'knowledge_screen.dart';

/// AI科普库 - 展示所有科普文章（家族新设计系统 · 火焰橙红）
class KnowledgeLibraryScreen extends StatelessWidget {
  const KnowledgeLibraryScreen({super.key});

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
                _buildHeader(context, theme),
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(
                      QSpacing.md,
                      QSpacing.xs,
                      QSpacing.md,
                      QSpacing.xl + MediaQuery.of(context).padding.bottom,
                    ),
                    child: Column(
                      children: _buildList(context, theme),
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

  List<Widget> _buildList(BuildContext context, QThemeData theme) {
    final children = <Widget>[];
    for (final article in KnowledgeArticles.articles) {
      children.add(_buildArticleCard(context, theme, article));
      children.add(const SizedBox(height: QSpacing.sm));
    }
    children.add(_buildCta(context, theme));
    return children;
  }

  /// 自定义页头：返回按钮 + 标题 + 副标题（非标准 AppBar）
  Widget _buildHeader(BuildContext context, QThemeData theme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        QSpacing.md,
        QSpacing.md,
        QSpacing.md,
        QSpacing.sm,
      ),
      child: Row(
        children: [
          _buildBackButton(context, theme),
          const SizedBox(width: QSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'AI科普',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                    height: 1.2,
                    color: theme.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '技术祛魅，让AI没那么神秘',
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.4,
                    color: theme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackButton(BuildContext context, QThemeData theme) {
    return Material(
      color: theme.cardColor,
      borderRadius: BorderRadius.circular(QRadii.md),
      child: InkWell(
        onTap: () => Navigator.pop(context),
        borderRadius: BorderRadius.circular(QRadii.md),
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(QRadii.md),
            boxShadow: QShadows.warmSm,
          ),
          child: Icon(AppIcons.back, color: theme.textPrimary, size: 20),
        ),
      ),
    );
  }

  /// 文章卡片：56px 渐变图标 + 标题 + 副标题 + 分类胶囊 + 右箭头
  Widget _buildArticleCard(
    BuildContext context,
    QThemeData theme,
    KnowledgeArticle article,
  ) {
    return Material(
      color: theme.cardColor,
      borderRadius: BorderRadius.circular(QRadii.lg),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => KnowledgeScreen(article: article)),
          );
        },
        borderRadius: BorderRadius.circular(QRadii.lg),
        child: Container(
          padding: const EdgeInsets.all(QSpacing.md),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(QRadii.lg),
            boxShadow: QShadows.warmSm,
          ),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [theme.primaryColor, theme.secondaryColor],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  _getIconForArticle(article.id),
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(width: QSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      article.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        height: 1.3,
                        color: theme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: QSpacing.xxs),
                    Text(
                      article.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.4,
                        color: theme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: QSpacing.xs),
                    _buildChip(theme, article.category),
                  ],
                ),
              ),
              const SizedBox(width: QSpacing.xs),
              Icon(
                AppIcons.arrowForward,
                size: 20,
                color: theme.primaryColor.withValues(alpha: 0.30),
              ),
            ],
          ),
        ),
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

  /// 底部 CTA 卡片：还有疑问？直接问我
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
