import 'package:flutter/material.dart';
import '../../../core/design_system/design_system.dart';

/// Category badge chip with slug-based colour mapping.
class CategoryChip extends StatelessWidget {
  const CategoryChip({
    super.key,
    required this.label,
    required this.slug,
    this.onTap,
    this.selected = false,
  });

  final String label;
  final String slug;
  final VoidCallback? onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final color = AppColors.categoryColor(slug);
    final foreground = AppColors.categoryForegroundOf(context, slug);

    return Semantics(
      button: onTap != null,
      selected: selected,
      label: 'Category: $label',
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xxs,
          ),
          decoration: BoxDecoration(
            color: AppColors.categoryContainerOf(context, slug),
            borderRadius: AppRadius.chip,
            border: selected ? Border.all(color: color, width: 1.5) : null,
          ),
          child: Text(
            _displayLabel(context, label),
            style: AppTextStyles.label.copyWith(color: foreground),
          ),
        ),
      ),
    );
  }
}

String _displayLabel(BuildContext context, String label) {
  if (Localizations.localeOf(context).languageCode == 'te') return label;
  return label.toUpperCase();
}

/// Horizontally scrollable category filter row for feeds.
class CategoryChipRow extends StatelessWidget {
  const CategoryChipRow({
    super.key,
    required this.categories,
    required this.selectedSlug,
    required this.onSelected,
  });

  final List<({String name, String slug})> categories;
  final String selectedSlug;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppTouchTarget.categoryTab,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.base),
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (context, index) {
          final cat = categories[index];
          return CategoryChip(
            label: cat.name,
            slug: cat.slug,
            selected: cat.slug == selectedSlug,
            onTap: () => onSelected(cat.slug),
          );
        },
      ),
    );
  }
}
