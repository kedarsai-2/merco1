import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../control_state.dart';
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
    this.visualState = AppControlState.normal,
  });

  final String label;
  final bool selected;
  final ValueChanged<bool>? onSelected;
  final AppChipVariant variant;
  final Color? color;
  final IconData? icon;
  final AppControlState visualState;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.semanticOf(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final chipColor = color ?? colors.primary;
    final enabled = onSelected != null;
    final pressed = visualState == AppControlState.pressed;
    final focused = visualState == AppControlState.focused;
    final maxLabelWidth =
        (MediaQuery.sizeOf(context).width - 112).clamp(120.0, 260.0);

    final background = switch (variant) {
      AppChipVariant.filter => !enabled
          ? colors.surfaceSubtle
          : selected
              ? colors.primaryContainer
              : pressed
                  ? colors.surfaceSubtle
                  : colors.surface,
      AppChipVariant.category => chipColor.withValues(
          alpha: enabled ? (isDark ? 0.24 : 0.12) : 0.08,
        ),
      AppChipVariant.status =>
        chipColor.withValues(alpha: enabled ? 0.15 : 0.08),
    };

    final textColor = switch (variant) {
      AppChipVariant.filter => !enabled
          ? colors.textMuted
          : selected
              ? isDark
                  ? colors.textPrimary
                  : colors.primary
              : colors.textSecondary,
      AppChipVariant.category ||
      AppChipVariant.status =>
        isDark ? colors.textPrimary : chipColor,
    };

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      enabled: enabled,
      child: Material(
        color: background,
        borderRadius: AppRadius.chip,
        child: InkWell(
          onTap: enabled ? () => onSelected!(!selected) : null,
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
                  ? Border.all(color: colors.primary.withValues(alpha: 0.55))
                  : focused
                      ? Border.all(color: colors.primary, width: 2)
                      : null,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 14, color: textColor),
                  const SizedBox(width: AppSpacing.xs),
                ],
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxLabelWidth),
                  child: Text(
                    label,
                    style: AppTextStyles.label.copyWith(color: textColor),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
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
                  _displayLabel(context, tabs[index]),
                  style: AppTextStyles.label.copyWith(
                    color: selected
                        ? AppColors.semanticOf(context).primary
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
                    color: AppColors.semanticOf(context).primary,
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

String _displayLabel(BuildContext context, String value) {
  if (Localizations.localeOf(context).languageCode == 'te') return value;
  return value.toUpperCase();
}
