import 'package:flutter/material.dart';

import '../../../core/design_system/design_system.dart';

class TrendingTopicsSection extends StatelessWidget {
  const TrendingTopicsSection({
    super.key,
    required this.topics,
    required this.onTopicTapped,
  });

  final List<String> topics;
  final ValueChanged<String> onTopicTapped;

  @override
  Widget build(BuildContext context) {
    if (topics.isEmpty) {
      return Text(
        'Trending topics require a configured source.',
        style: AppTextStyles.bodyMedium.copyWith(
          color: AppColors.onSurfaceSecondaryOf(context),
        ),
      );
    }

    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: topics.map((topic) {
        return ActionChip(
          label: Text(topic),
          avatar: const Icon(Icons.trending_up, size: 16),
          onPressed: () => onTopicTapped(topic),
        );
      }).toList(),
    );
  }
}
