import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../design_tokens.dart';

enum AppChipVariant { filter, category, status }

/// Category / filter chip with 44dp touch target and accent underline on active.
class AppChip extends StatelessWidget {
  const AppChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
    this.variant = AppChipVariant.filter,
    this.color,
    this.icon,
  });

  final String label;
  final bool selected;
  final ValueChanged<bool> onSelected;
  final AppChipVariant variant;
  final Color? color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final chipColor = color ?? AppColors.brand;

    final background = switch (variant) {
      AppChipVariant.filter => selected
          ? (isDark ? AppColors.accentMutedDark : AppColors.accentMuted)
          : (isDark ? AppColors.surfaceDarkPressed : AppColors.surfacePressed),
      AppChipVariant.category => chipColor.withValues(alpha: isDark ? 0.2 : 0.1),
      AppChipVariant.status => chipColor.withValues(alpha: 0.15),
    };

    final textColor = switch (variant) {
      AppChipVariant.filter =>
        selected ? AppColors.brand : AppColors.onSurfaceSecondaryOf(context),
      AppChipVariant.category || AppChipVariant.status => chipColor,
    };

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: background,
        borderRadius: AppRadius.chip,
        child: InkWell(
          onTap: () => onSelected(!selected),
          borderRadius: AppRadius.chip,
          child: Container(
            constraints: const BoxConstraints(minHeight: AppTouchTarget.min),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              borderRadius: AppRadius.chip,
              border: selected && variant == AppChipVariant.filter
                  ? Border.all(color: AppColors.brand.withValues(alpha: 0.4))
                  : null,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 14, color: textColor),
                  const SizedBox(width: AppSpacing.xs),
                ],
                Text(
                  label,
                  style: AppTextStyles.label.copyWith(color: textColor),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Horizontally scrollable category tab bar with accent underline.
class AppCategoryTabBar extends StatelessWidget {
  const AppCategoryTabBar({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<String> tabs;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppTouchTarget.categoryTab,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.base),
        itemCount: tabs.length,
        separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.base),
        itemBuilder: (context, index) {
          final selected = index == selectedIndex;
          return GestureDetector(
            onTap: () => onSelected(index),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  tabs[index].toUpperCase(),
                  style: AppTextStyles.label.copyWith(
                    color: selected
                        ? AppColors.brand
                        : AppColors.onSurfaceSecondaryOf(context),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                AnimatedContainer(
                  duration: AppDurations.base,
                  curve: Curves.easeOut,
                  height: 3,
                  width: selected ? 28 : 0,
                  decoration: BoxDecoration(
                    color: AppColors.brand,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
