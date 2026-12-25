import 'package:flutter/material.dart';
import '../core/q_colors.dart';

/// 清诚徽标 - 按钮/导航项通用的角标组件
///
/// 提取自 QIconButton / MaterialIconButton 中重复的 badge 实现，
/// 统一一处维护。超过 99 显示 "99+"。
class QBadge extends StatelessWidget {
  final int count;

  const QBadge({super.key, required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: QColors.error,
        shape: BoxShape.circle,
        border: Border.all(color: QColors.pureWhite, width: 1.5),
      ),
      constraints: const BoxConstraints(
        minWidth: 16,
        minHeight: 16,
      ),
      child: Text(
        count > 99 ? '99+' : '$count',
        style: const TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w700,
          color: QColors.pureWhite,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}
