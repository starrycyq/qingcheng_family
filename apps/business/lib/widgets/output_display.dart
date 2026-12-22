import 'package:flutter/material.dart';
import 'package:design/design.dart';
import '../core/business_core.dart';

class OutputDisplay extends StatelessWidget {
  final String content;
  final bool isGenerating;
  final String? errorMessage;
  final VoidCallback? onCopy;
  final VoidCallback? onRetry;

  const OutputDisplay({
    super.key,
    required this.content,
    this.isGenerating = false,
    this.errorMessage,
    this.onCopy,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    const primaryColor = BusinessColors.primary;

    if (errorMessage != null && errorMessage!.isNotEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: BusinessColors.error.withValues(alpha: 0.1),
          borderRadius: QRadii.cardRadius(),
          border: Border.all(
            color: BusinessColors.error.withValues(alpha: 0.5),
            width: 2,
          ),
        ),
        child: Column(
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 48,
              color: BusinessColors.error,
            ),
            const SizedBox(height: 16),
            Text(
              '生成失败',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: BusinessColors.error,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              errorMessage!,
              style: TextStyle(
                fontSize: 14,
                color: BusinessColors.textSecondary,
                height: 1.6,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            if (onRetry != null)
              ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('重试'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: BusinessColors.error,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: QRadii.buttonRadius(),
                  ),
                ),
              ),
          ],
        ),
      );
    }

    if (content.isEmpty && !isGenerating) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(40),
        decoration: BoxDecoration(
          color: BusinessColors.surface,
          borderRadius: QRadii.cardRadius(),
          border: Border.all(color: BusinessColors.surfaceLight, width: 2),
        ),
        child: Column(
          children: [
            Icon(
              Icons.auto_awesome_rounded,
              size: 48,
              color: BusinessColors.textTertiary,
            ),
            const SizedBox(height: 16),
            Text(
              '大师正在等待你的召唤...',
              style: TextStyle(
                fontSize: 16,
                color: BusinessColors.textSecondary,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: BusinessColors.surface,
        borderRadius: QRadii.cardRadius(),
        border: Border.all(
          color: primaryColor.withValues(alpha: 0.5),
          width: 2,
        ),
        boxShadow: QShadows.createColoredShadow(
          color: primaryColor,
          opacity: 0.1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: primaryColor.withValues(alpha: 0.1),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(14),
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.auto_awesome_rounded, color: primaryColor, size: 20),
                const SizedBox(width: 8),
                Text(
                  '大师的杰作',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: primaryColor,
                  ),
                ),
                const Spacer(),
                if (onCopy != null)
                  TextButton.icon(
                    onPressed: onCopy,
                    icon: const Icon(Icons.copy_rounded, size: 16),
                    label: const Text('复制'),
                    style: TextButton.styleFrom(
                      foregroundColor: BusinessColors.textSecondary,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: SelectableText(
              content + (isGenerating ? '▌' : ''),
              style: const TextStyle(
                fontSize: 15,
                height: 1.8,
                color: BusinessColors.textPrimary,
              ),
            ),
          ),
          if (isGenerating)
            Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Center(
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
                  ),
                ),
              ),
            ),
          if (!isGenerating && content.isNotEmpty && onRetry != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Center(
                child: TextButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: const Text('再来一个'),
                  style: TextButton.styleFrom(foregroundColor: primaryColor),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
