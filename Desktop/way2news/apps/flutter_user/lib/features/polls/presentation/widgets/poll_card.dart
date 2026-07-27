import 'package:flutter/material.dart';
import '../../../../core/design_system/design_system.dart';
import '../../domain/models/poll.dart';

class PollCard extends StatelessWidget {
  final Poll poll;
  final VoidCallback onTap;

  const PollCard({
    super.key,
    required this.poll,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: AppColors.surfaceRaised,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with category and status
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.brandLight,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      poll.category,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.brand,
                      ),
                    ),
                  ),
                  SizedBox(width: AppSpacing.sm),
                  if (poll.isClosed)
                    Text(
                      'Closed',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.onSurfaceSecondary,
                      ),
                    ),
                ],
              ),
              SizedBox(height: AppSpacing.md),
              // Poll question
              Text(
                poll.question,
                style: AppTextStyles.feedHeadline,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(height: AppSpacing.md),
              // Vote info
              Row(
                children: [
                  Icon(
                    Icons.how_to_vote,
                    color: AppColors.info,
                    size: 16,
                  ),
                  SizedBox(width: 4),
                  Text(
                    '${poll.totalVotes} votes',
                    style: AppTextStyles.bodySmall,
                  ),
                  Spacer(),
                  if (poll.hasVoted)
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.success.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'Voted',
                        style: AppTextStyles.bodyXSmall.copyWith(
                          color: AppColors.success,
                        ),
                      ),
                    ),
                ],
              ),
              SizedBox(height: AppSpacing.sm),
              // Poll progress preview (M13: derived from real vote
              // counts, not a hardcoded 0.3). Handles the empty-votes
              // case so we never divide by zero.
              Builder(builder: (context) {
                final hasVotes = poll.totalVotes > 0;
                // Leading option's share of the vote. Falls back to
                // a hairline indicator when the poll is empty so the
                // card doesn't feel unfinished.
                final leadingVotes = hasVotes
                    ? poll.options
                        .map((o) => o.votes)
                        .fold<int>(0, (a, b) => a > b ? a : b)
                    : 0;
                final share = hasVotes
                    ? (leadingVotes / poll.totalVotes).clamp(0.0, 1.0)
                    : 0.04;

                if (!hasVotes) {
                  // Empty-state affordance: subtle dashed track,
                  // "Be the first to vote" caption above.
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Be the first to vote',
                        style: AppTextStyles.bodyXSmall.copyWith(
                          color: AppColors.onSurfaceSecondary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Container(
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.surfacePressed,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ],
                  );
                }

                return FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: share,
                  child: Container(
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.brand,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                );
              }),
              SizedBox(height: AppSpacing.sm),
              // Options preview
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: poll.options.take(3).map((option) {
                  final percentage = poll.totalVotes > 0
                      ? (option.votes / poll.totalVotes * 100)
                          .toStringAsFixed(0)
                      : '0';

                  return Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: poll.userVote == option.id
                          ? AppColors.brandLight
                          : AppColors.surfacePressed,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '$percentage% ${option.text}',
                      style: AppTextStyles.bodyXSmall.copyWith(
                        color: poll.userVote == option.id
                            ? AppColors.brand
                            : AppColors.onSurfaceSecondary,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
