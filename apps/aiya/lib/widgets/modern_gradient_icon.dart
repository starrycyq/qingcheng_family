import 'package:flutter/material.dart';
import 'package:design/design.dart';
import '../core/core.dart';

/// 现代化渐变图标组件
///
/// 特点：
/// - 渐变背景
/// - 柔和阴影
/// - 圆角设计
/// - 可自定义大小和颜色
class ModernGradientIcon extends StatelessWidget {
  final IconData icon;
  final List<Color> colors;
  final double size;
  final double iconSizeRatio;
  final VoidCallback? onTap;

  const ModernGradientIcon({
    super.key,
    required this.icon,
    required this.colors,
    this.size = 56,
    this.iconSizeRatio = 0.5,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: colors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(size * 0.25),
          boxShadow: [
            BoxShadow(
              color: colors.first.withValues(alpha: 0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
            BoxShadow(
              color: colors.first.withValues(alpha: 0.15),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Center(
          child: Icon(icon, color: Colors.white, size: size * iconSizeRatio),
        ),
      ),
    );
  }
}

/// 现代化卡片图标组件
///
/// 用于吐槽工具等需要大图标的场景
class ModernCardIcon extends StatelessWidget {
  final IconData icon;
  final List<Color> colors;
  final double size;
  final String? label;
  final VoidCallback? onTap;

  const ModernCardIcon({
    super.key,
    required this.icon,
    required this.colors,
    this.size = 80,
    this.label,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                colors.first.withValues(alpha: 0.15),
                colors.last.withValues(alpha: 0.08),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(size * 0.3),
            border: Border.all(
              color: colors.first.withValues(alpha: 0.2),
              width: 2,
            ),
          ),
          child: Center(
            child: Icon(icon, size: size * 0.45, color: colors.first),
          ),
        ),
        if (label != null) ...[
          const SizedBox(height: QSpacing.md),
          Text(
            label!,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: colors.first,
            ),
          ),
        ],
      ],
    );
  }
}

/// 现代化圆形图标组件
///
/// 用于导航栏、按钮等小图标场景
class ModernCircleIcon extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double size;
  final VoidCallback? onTap;

  const ModernCircleIcon({
    super.key,
    required this.icon,
    required this.color,
    this.size = 44,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(size * 0.32),
        ),
        child: Icon(icon, color: color, size: size * 0.5),
      ),
    );
  }
}

/// 吐槽工具专用图标映射
class RoastToolIcons {
  RoastToolIcons._();

  static const Map<String, IconData> iconMap = {
    'jargon-buster': Icons.translate_rounded,
    'sarcastic-translator': Icons.sentiment_neutral_rounded,
    'nonsense-generator': Icons.auto_fix_high_rounded,
    'excuse-generator': Icons.event_busy_rounded,
    'poison-soup': Icons.restaurant_outlined,
    'general-roast': Icons.local_fire_department_outlined,
    'moments-writer': Icons.photo_camera_outlined,
    'boss-translator': Icons.business_center_outlined,
    'date-roast': Icons.favorite_border_rounded,
    'bargain-helper': Icons.savings_outlined,
    'news-roast': Icons.trending_up_rounded,
  };

  static const Map<String, List<Color>> colorMap = {
    'jargon-buster': [Color(0xFF6366F1), Color(0xFF8B5CF6)],
    'sarcastic-translator': [Color(0xFFEC4899), Color(0xFFF43F5E)],
    'nonsense-generator': [Color(0xFFF59E0B), Color(0xFFEF4444)],
    'excuse-generator': [Color(0xFF10B981), Color(0xFF059669)],
    'poison-soup': [Color(0xFF8B5CF6), Color(0xFF6366F1)],
    'general-roast': [Color(0xFFEF4444), Color(0xFFF97316)],
    'moments-writer': [Color(0xFF3B82F6), Color(0xFF6366F1)],
    'boss-translator': [Color(0xFF64748B), Color(0xFF475569)],
    'date-roast': [Color(0xFFF43F5E), Color(0xFFEC4899)],
    'bargain-helper': [Color(0xFF10B981), Color(0xFF3B82F6)],
    'news-roast': [Color(0xFFF59E0B), Color(0xFFEF4444)],
  };

  static IconData getIcon(String featureId) {
    return iconMap[featureId] ?? AppIcons.chat;
  }

  static List<Color> getColors(String featureId) {
    return colorMap[featureId] ??
        [const Color(0xFF6366F1), const Color(0xFF8B5CF6)];
  }
}
