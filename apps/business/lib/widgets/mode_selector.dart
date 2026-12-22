import 'package:flutter/material.dart';
import 'package:design/design.dart';
import '../core/business_core.dart';
import '../models/generation_state.dart';

class ModeSelector extends StatelessWidget {
  final MasterMode currentMode;
  final Function(MasterMode) onModeSelected;

  const ModeSelector({
    super.key,
    required this.currentMode,
    required this.onModeSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.tune_rounded,
              size: 20,
              color: BusinessColors.primary,
            ),
            const SizedBox(width: 8),
            const Text(
              '选择大师模式',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: BusinessColors.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: MasterMode.all.map((mode) {
            final isSelected = mode.id == currentMode.id;
            final modeColor = _getModeColor(mode.id);

            return GestureDetector(
              onTap: () => onModeSelected(mode),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: isSelected ? modeColor : BusinessColors.surface,
                  borderRadius: BorderRadius.circular(QRadii.sm),
                  border: Border.all(
                    color: isSelected ? modeColor : BusinessColors.border,
                    width: 1.5,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: modeColor.withValues(alpha: 0.15),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      mode.icon,
                      size: 24,
                      color: isSelected ? Colors.white : modeColor,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      mode.name,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: isSelected
                            ? Colors.white
                            : BusinessColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      mode.description,
                      style: TextStyle(
                        fontSize: 11,
                        color: isSelected
                            ? Colors.white.withValues(alpha: 0.8)
                            : BusinessColors.textSecondary,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Color _getModeColor(String modeId) {
    switch (modeId) {
      case 'business':
        return BusinessColors.business;
      case 'emotion':
        return BusinessColors.emotion;
      case 'anxiety':
        return BusinessColors.anxiety;
      case 'tech':
        return BusinessColors.tech;
      case 'story':
        return BusinessColors.story;
      case 'musk':
        return BusinessColors.musk;
      default:
        return BusinessColors.primary;
    }
  }
}
