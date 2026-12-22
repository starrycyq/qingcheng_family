import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:design/design.dart';
import '../../services/service_locator.dart';
import '../../core/core.dart';

/// 热点吐槽页面 — 家族新设计系统（火焰橙红）
class NewsScreen extends StatefulWidget {
  const NewsScreen({super.key});

  @override
  State<NewsScreen> createState() => _NewsScreenState();
}

class _NewsScreenState extends State<NewsScreen> {
  final _aiService = ServiceLocator().aiService;
  bool _isLoading = false;
  bool _hasStarted = false;
  String? _newsContent;
  String? _roastContent;
  String? _error;

  Future<void> _loadNews() async {
    setState(() {
      _isLoading = true;
      _hasStarted = true;
      _error = null;
      _newsContent = null;
      _roastContent = null;
    });

    try {
      // 这里应该是爬取新闻的逻辑，暂时用模拟数据
      const mockNews = '''
1. 某科技公司宣布裁员10%，称这是"组织优化"
2. AI概念股今日大涨，分析师称"泡沫还没开始"
3. 某明星官宣恋情，服务器又崩了
4. 专家建议年轻人少喝奶茶，网友建议专家少说话
5. 某地出台新规，外卖骑手需持证上岗
''';

      // 清洗新闻数据
      final cleanResponse = await _aiService.cleanNewsData(
        rawNewsData: mockNews,
      );

      if (!mounted) return;

      if (cleanResponse.success) {
        setState(() {
          _newsContent = cleanResponse.content;
        });

        // 吐槽新闻
        final roastResponse = await _aiService.roastNews(
          cleanedNewsData: cleanResponse.content,
        );

        if (!mounted) return;

        if (roastResponse.success) {
          setState(() {
            _roastContent = roastResponse.content;
          });
        } else {
          setState(() {
            _error = roastResponse.error;
          });
        }
      } else {
        setState(() {
          _error = cleanResponse.error;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = '加载失败: $e';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<QThemeProvider>(
      builder: (context, themeProvider, child) {
        final theme = themeProvider.currentTheme;

        return Scaffold(
          backgroundColor: theme.backgroundColor,
          appBar: _buildAppBar(theme),
          body: _buildBody(theme),
        );
      },
    );
  }

  // ===== AppBar：返回 + 报纸图标 + 标题 + 刷新 =====
  PreferredSizeWidget _buildAppBar(QThemeData theme) {
    return AppBar(
      backgroundColor: theme.cardColor,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      shape: Border(
        bottom: BorderSide(
          color: theme.textHint.withValues(alpha: 0.15),
          width: 1,
        ),
      ),
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(AppIcons.news, size: 20, color: theme.primaryColor),
          const SizedBox(width: QSpacing.xs),
          Text(
            '今日热点吐槽',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: theme.textPrimary,
            ),
          ),
        ],
      ),
      actions: [
        if (_hasStarted && !_isLoading)
          IconButton(
            icon: Icon(AppIcons.refresh, color: theme.primaryColor),
            onPressed: _loadNews,
            tooltip: '刷新热点',
          ),
      ],
    );
  }

  Widget _buildBody(QThemeData theme) {
    // 初始状态：显示开始引导
    if (!_hasStarted) {
      return _buildStartState(theme);
    }
    // 加载中状态
    if (_isLoading) {
      return _buildLoadingState(theme);
    }
    // 错误状态
    if (_error != null) {
      return _buildErrorState(theme);
    }
    // 成功状态：展示吐槽 + 热点列表
    return _buildResultState(theme);
  }

  // ===== 初始引导状态 =====
  Widget _buildStartState(QThemeData theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: QSpacing.md,
          vertical: QSpacing.xl,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              // 渐变图标砖（96px，克制圆角，warmLg 阴影）
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  gradient: theme.gradient,
                  borderRadius: BorderRadius.circular(QRadii.lg),
                  boxShadow: QShadows.warmLg,
                ),
                child: Icon(
                  AppIcons.fireRoast,
                  size: 48,
                  color: theme.surfaceColor,
                ),
              ),
              const SizedBox(height: QSpacing.xl),
              Text(
                '准备好开始吐槽了吗？',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  height: 1.3,
                  color: theme.textPrimary,
                ),
              ),
              const SizedBox(height: QSpacing.sm),
              Text(
                '点击下方按钮，获取今日热点\n让AI为你带来犀利吐槽',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.6,
                  color: theme.textSecondary,
                ),
              ),
              const SizedBox(height: QSpacing.xl),
              _buildGradientButton(
                theme: theme,
                label: '开始获取热点吐槽',
                icon: AppIcons.bolt,
                onPressed: _loadNews,
              ),
              const SizedBox(height: QSpacing.md),
              // 信息提示卡
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(QSpacing.sm),
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.circular(QRadii.md),
                  border: Border.all(
                    color: theme.textHint.withValues(alpha: 0.15),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(AppIcons.info, size: 18, color: theme.textHint),
                    const SizedBox(width: QSpacing.xs),
                    Expanded(
                      child: Text(
                        'AI会自动获取今日热点并生成犀利吐槽',
                        style: TextStyle(
                          fontSize: 12,
                          height: 1.5,
                          color: theme.textHint,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ===== 加载状态：渐变圆形容器 + 白色进度环 =====
  Widget _buildLoadingState(QThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              gradient: theme.gradient,
              borderRadius: BorderRadius.circular(QRadii.full),
              boxShadow: QShadows.warmMd,
            ),
            child: Center(
              child: SizedBox(
                width: 32,
                height: 32,
                child: CircularProgressIndicator(
                  color: theme.surfaceColor,
                  strokeWidth: 3,
                ),
              ),
            ),
          ),
          const SizedBox(height: QSpacing.xl),
          Text(
            '正在获取今日热点...',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: theme.textPrimary,
            ),
          ),
          const SizedBox(height: QSpacing.xs),
          Text(
            'AI正在努力吐槽中',
            style: TextStyle(fontSize: 14, color: theme.textHint),
          ),
        ],
      ),
    );
  }

  // ===== 错误状态 =====
  Widget _buildErrorState(QThemeData theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: QSpacing.md,
          vertical: QSpacing.xl,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.circular(QRadii.lg),
                  boxShadow: QShadows.warmMd,
                ),
                child: Icon(
                  AppIcons.error,
                  size: 44,
                  color: theme.textHint,
                ),
              ),
              const SizedBox(height: QSpacing.xl),
              Text(
                '哎呀，出错了',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: theme.textPrimary,
                ),
              ),
              const SizedBox(height: QSpacing.sm),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.6,
                  color: theme.textHint,
                ),
              ),
              const SizedBox(height: QSpacing.xl),
              _buildGradientButton(
                theme: theme,
                label: '重试',
                icon: AppIcons.refresh,
                onPressed: _loadNews,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ===== 结果状态：AI吐槽卡 + 热点列表卡 + 获取新热点 CTA =====
  Widget _buildResultState(QThemeData theme) {
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          QSpacing.md,
          QSpacing.md,
          QSpacing.md,
          QSpacing.xl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_roastContent != null) ...[
              _buildRoastCard(theme),
              const SizedBox(height: QSpacing.md),
            ],
            if (_newsContent != null) ...[
              _buildNewsListCard(theme),
              const SizedBox(height: QSpacing.md),
            ],
            _buildGradientButton(
              theme: theme,
              label: '获取新的热点',
              icon: AppIcons.refresh,
              onPressed: _loadNews,
            ),
          ],
        ),
      ),
    );
  }

  // AI 吐槽卡（渐变主角卡）
  Widget _buildRoastCard(QThemeData theme) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(QSpacing.lg - 4),
      decoration: BoxDecoration(
        gradient: theme.gradient,
        borderRadius: BorderRadius.circular(QRadii.lg),
        boxShadow: QShadows.warmLg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.20),
                  borderRadius: BorderRadius.circular(QRadii.sm),
                ),
                child: Icon(
                  AppIcons.fireRoast,
                  size: 18,
                  color: theme.surfaceColor,
                ),
              ),
              const SizedBox(width: QSpacing.sm),
              Text(
                'AI犀利吐槽',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: theme.surfaceColor,
                  letterSpacing: -0.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: QSpacing.md),
          Text(
            _roastContent!,
            style: TextStyle(
              fontSize: 15,
              height: 1.7,
              color: theme.surfaceColor,
            ),
          ),
        ],
      ),
    );
  }

  // 原始热点列表卡（白底，可扫读）
  Widget _buildNewsListCard(QThemeData theme) {
    final lines = _parseNewsLines(_newsContent!);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(QSpacing.md),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(QRadii.lg),
        boxShadow: QShadows.warmSm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: theme.primaryColor.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(QRadii.sm),
                ),
                child: Icon(
                  AppIcons.article,
                  size: 16,
                  color: theme.primaryColor,
                ),
              ),
              const SizedBox(width: QSpacing.xs),
              Text(
                '今日热点',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: theme.textPrimary,
                  letterSpacing: -0.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: QSpacing.sm),
          ...List.generate(lines.length, (i) {
            return _buildNewsItem(theme, i + 1, lines[i]);
          }),
        ],
      ),
    );
  }

  Widget _buildNewsItem(QThemeData theme, int index, String text) {
    return Padding(
      padding: EdgeInsets.only(top: index == 1 ? 0 : QSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 20,
            child: Text(
              '$index.',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                height: 1.5,
                color: theme.primaryColor,
              ),
            ),
          ),
          const SizedBox(width: QSpacing.xs),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 13,
                height: 1.5,
                color: theme.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 渐变主按钮（primary→secondary，克制中性阴影，44-48px 高）
  Widget _buildGradientButton({
    required QThemeData theme,
    required String label,
    required IconData icon,
    required VoidCallback onPressed,
    double height = 48,
  }) {
    return Container(
      width: double.infinity,
      height: height,
      decoration: BoxDecoration(
        gradient: theme.gradient,
        borderRadius: BorderRadius.circular(QRadii.md),
        boxShadow: QShadows.warmMd,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(QRadii.md),
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 20, color: theme.surfaceColor),
                const SizedBox(width: QSpacing.xs),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    height: 1,
                    color: theme.surfaceColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// 解析新闻内容为条目列表（统一去除已有编号前缀，由 UI 重新编号）
  List<String> _parseNewsLines(String content) {
    final lines = content
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();
    return lines.map((line) {
      final match = RegExp(r'^\s*\d+\s*[.、\)）\]]\s*').firstMatch(line);
      if (match != null) {
        return line.substring(match.end).trim();
      }
      return line;
    }).toList();
  }
}
