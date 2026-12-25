import 'package:flutter/material.dart';
import '../core/q_colors.dart';

/// 统一的应用加载状态界面
///
/// 用于应用初始化时显示统一的加载样式,避免用户看到空白界面。
///
/// 使用示例:
/// ```dart
/// if (state.isLoading) {
///   return QAppLoadingScreen(
///     message: '正在加载景点数据...',
///     appName: '清诚旅游',
///   );
/// }
/// ```
class QAppLoadingScreen extends StatelessWidget {
  const QAppLoadingScreen({
    super.key,
    this.message = '正在初始化...',
    this.appName,
    this.color,
    this.showLogo = false,
  });

  /// 加载提示文字
  final String message;

  /// 应用名称(可选,用于显示品牌)
  final String? appName;

  /// 主题色(可选,默认使用品牌火焰橙)
  final Color? color;

  /// 是否显示 logo 图标
  final bool showLogo;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loadingColor = color ?? QColors.flameOrange;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            // 加载指示器
            SizedBox(
              width: 48,
              height: 48,
              child: CircularProgressIndicator(
                color: loadingColor,
                strokeWidth: 3,
              ),
            ),

            const SizedBox(height: 24),

            // 应用名称(可选)
            if (appName != null && appName!.isNotEmpty)
              Text(
                appName!,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: theme.textTheme.bodyLarge?.color,
                ),
              ),

            if (appName != null) const SizedBox(height: 12),

            // 加载提示文字
            Text(
              message,
              style: TextStyle(
                fontSize: 14,
                color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.7),
              ),
              textAlign: TextAlign.center,
            ),

            // 可选 logo (未来可扩展)
            if (showLogo) ...[
              const SizedBox(height: 32),
              Icon(
                Icons.family_restroom,
                size: 64,
                color: loadingColor.withValues(alpha: 0.3),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// 带进度百分比的加载界面
///
/// 用于需要显示具体加载进度的场景(如数据下载、批量处理)
class QAppLoadingProgressScreen extends StatelessWidget {
  const QAppLoadingProgressScreen({
    super.key,
    this.message = '正在处理...',
    this.progress = 0.0,
    this.appName,
    this.color,
  });

  final String message;
  final double progress; // 0.0 ~ 1.0
  final String? appName;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loadingColor = color ?? QColors.flameOrange;
    final progressPercent = (progress * 100).clamp(0, 100).toInt();

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            // 进度指示器
            SizedBox(
              width: 64,
              height: 64,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CircularProgressIndicator(
                    value: progress,
                    color: loadingColor,
                    strokeWidth: 4,
                  ),
                  Text(
                    '$progressPercent%',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: loadingColor,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            if (appName != null && appName!.isNotEmpty)
              Text(
                appName!,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: theme.textTheme.bodyLarge?.color,
                ),
              ),

            if (appName != null) const SizedBox(height: 12),

            Text(
              message,
              style: TextStyle(
                fontSize: 14,
                color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.7),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}