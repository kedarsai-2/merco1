import 'package:flutter/material.dart';
import '../../../core/design_system/design_system.dart';

class SearchFiltersChip extends StatelessWidget {
  const SearchFiltersChip({
    super.key,
    required this.onCategorySelected,
    required this.onDistrictSelected,
    required this.onClearAll,
    required this.selectedCategories,
    required this.selectedDistricts,
    this.availableCategories = const [],
    this.availableDistricts = const [],
  });

  final VoidCallback onClearAll;
  final Function(String) onCategorySelected;
  final Function(String) onDistrictSelected;
  final List<String> selectedCategories;
  final List<String> selectedDistricts;
  final List<String> availableCategories;
  final List<String> availableDistricts;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Filters',
              style: AppTextStyles.bodyMedium.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            TextButton(
              onPressed: onClearAll,
              child: Text(
                'Clear All',
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.brand,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),

        // Category chips
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              FilterChip(
                label: const Text('All'),
                selected: selectedCategories.isEmpty,
                onSelected: (selected) {
                  if (selected) onCategorySelected('');
                },
                selectedColor: AppColors.brand.withValues(alpha: 0.1),
              ),
              ...availableCategories.map((category) {
                return Padding(
                  padding: const EdgeInsets.only(left: AppSpacing.sm),
                  child: FilterChip(
                    label: Text(category),
                    selected: selectedCategories.contains(category),
                    onSelected: (selected) {
                      if (selected) {
                        onCategorySelected(category);
                      } else {
                        onCategorySelected('');
                      }
                    },
                    selectedColor: AppColors.brand.withValues(alpha: 0.1),
                    labelStyle: TextStyle(
                      color: selectedCategories.contains(category)
                          ? AppColors.brand
                          : null,
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),

        // District chips
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              FilterChip(
                label: const Text('All Districts'),
                selected: selectedDistricts.isEmpty,
                onSelected: (selected) {
                  if (selected) onDistrictSelected('');
                },
                selectedColor: AppColors.brand.withValues(alpha: 0.1),
              ),
              ...availableDistricts.map((district) {
                return Padding(
                  padding: const EdgeInsets.only(left: AppSpacing.sm),
                  child: FilterChip(
                    label: Text(district),
                    selected: selectedDistricts.contains(district),
                    onSelected: (selected) {
                      if (selected) {
                        onDistrictSelected(district);
                      } else {
                        onDistrictSelected('');
                      }
                    },
                    selectedColor: AppColors.brand.withValues(alpha: 0.1),
                    labelStyle: TextStyle(
                      color: selectedDistricts.contains(district)
                          ? AppColors.brand
                          : null,
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ],
    );
  }
}
