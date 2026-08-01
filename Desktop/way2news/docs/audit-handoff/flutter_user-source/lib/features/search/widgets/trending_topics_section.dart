import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/design_system/design_system.dart';

class TrendingTopicsSection extends ConsumerWidget {
  final Function(String) onTopicTapped;

  const TrendingTopicsSection({
    super.key,
    required this.onTopicTapped,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trendingTopics = [
      '#CabinetMeeting',
      '#KrishnaDelta',
      '#LocalElections',
      '#BusPortRedevelopment',
      '#TechStartupFunding',
      '#FestivalPreparations',
      '#WeatherAlert',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Trending Now',
          style: AppTextStyles.bodyMedium.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: trendingTopics.map((topic) {
            return ActionChip(
              label: Text(topic),
              onPressed: () => onTopicTapped(topic.replaceAll('#', '')),
              backgroundColor: AppColors.brand.withValues(alpha: 0.1),
              labelStyle: TextStyle(
                color: AppColors.brand,
                fontWeight: FontWeight.w500,
                fontSize: 12,
              ),
              avatar: const Icon(Icons.trending_up, size: 16),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xs,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}