import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/database/database_service.dart';

class SearchHistorySection extends ConsumerWidget {
  final Function(String) onSearchTapped;

  const SearchHistorySection({
    super.key,
    required this.onSearchTapped,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final searchHistory = ref.watch(databaseServiceProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Recent Searches',
              style: AppTextStyles.bodyMedium.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            TextButton(
              onPressed: () {
                // Clear search history
                ref.read(databaseServiceProvider).clearSearchHistory();
              },
              child: Text(
                'Clear',
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.brand,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        FutureBuilder<List<String>>(
          future: searchHistory.getSearchHistory(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const SizedBox(
                height: 40,
                child: Center(child: CircularProgressIndicator()),
              );
            }

            if (snapshot.hasError || snapshot.data!.isEmpty) {
              return const SizedBox.shrink();
            }

            return Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: snapshot.data!.map((query) {
                return ActionChip(
                  label: Text(query),
                  onPressed: () => onSearchTapped(query),
                  backgroundColor: AppColors.surfacePressed,
                  labelStyle: AppTextStyles.bodySmall,
                  avatar: const Icon(Icons.history, size: 16),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs,
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }
}