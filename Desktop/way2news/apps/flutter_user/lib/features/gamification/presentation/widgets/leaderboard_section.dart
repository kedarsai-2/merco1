import 'package:flutter/material.dart';
import '../../../../core/design_system/design_system.dart';

class LeaderboardSection extends StatelessWidget {
  LeaderboardSection({super.key});

  final List<Map<String, dynamic>> leaderboardData = [
    {
      'rank': 1,
      'name': 'Rahul Sharma',
      'points': 4850,
      'level': 24,
      'isCurrentUser': false,
      'change': '+2',
    },
    {
      'rank': 2,
      'name': 'Priya Singh',
      'points': 4650,
      'level': 23,
      'isCurrentUser': false,
      'change': '-1',
    },
    {
      'rank': 3,
      'name': 'Amit Patel',
      'points': 4320,
      'level': 22,
      'isCurrentUser': false,
      'change': '+0',
    },
    {
      'rank': 4,
      'name': 'Smita Desai',
      'points': 4120,
      'level': 21,
      'isCurrentUser': false,
      'change': '+1',
    },
    {
      'rank': 5,
      'name': 'You',
      'points': 2450,
      'level': 12,
      'isCurrentUser': true,
      'change': '+3',
    },
    {
      'rank': 6,
      'name': 'Vikram Reddy',
      'points': 2350,
      'level': 11,
      'isCurrentUser': false,
      'change': '-1',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // H2: Top-3 podium.
        // Each `Expanded` inside the inner `Column` of `_buildPodiumItem`
        // is the source of the overflow — it forces the podium items
        // to fill the row height, but the items have intrinsic sizes
        // (rank badge + avatar + name), so on a narrow phone the names
        // get clipped by the parent row's constraints. Fix by removing
        // the inner `Expanded`, sizing the badge/avatar to intrinsic
        // values, and aligning the bottom labels with
        // `crossAxisAlignment: CrossAxisAlignment.end`.
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: _buildPodiumItem(
                  rank: 2,
                  name: 'Priya Singh',
                  points: 4650,
                  color: Colors.grey[300],
                ),
              ),
              Expanded(
                child: _buildPodiumItem(
                  rank: 1,
                  name: 'Rahul Sharma',
                  points: 4850,
                  color: Colors.amber[400],
                ),
              ),
              Expanded(
                child: _buildPodiumItem(
                  rank: 3,
                  name: 'Amit Patel',
                  points: 4320,
                  color: Colors.brown[400],
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: AppSpacing.lg),
        // Leaderboard list
        ...leaderboardData.map((user) {
          final isCurrentUser = user['isCurrentUser'] as bool;
          return _buildLeaderboardItem(
            user['rank'] as int,
            user['name'] as String,
            user['points'] as int,
            user['level'] as int,
            user['change'] as String,
            isCurrentUser: isCurrentUser,
          );
        }),
      ],
    );
  }

  Widget _buildPodiumItem({
    required int rank,
    required String name,
    required int points,
    required Color? color,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Rank badge
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.2),
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Center(
            child: Text(
              rank.toString(),
              style: AppTextStyles.heroHeadline.copyWith(
                color: Colors.white,
                fontSize: 20,
              ),
            ),
          ),
        ),
        SizedBox(height: 8),
        // Avatar
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: AppColors.brandLight,
            borderRadius: BorderRadius.circular(30),
          ),
          child: Icon(
            Icons.person,
            color: AppColors.brand,
            size: 32,
          ),
        ),
        SizedBox(height: 8),
        // Name + points (no inner Expanded; intrinsic size so the
        // row's `IntrinsicHeight` can match podium heights cleanly).
        Text(
          name,
          style: AppTextStyles.bodyMedium.copyWith(
            fontWeight: FontWeight.w600,
          ),
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        Text(
          '$points pts',
          style: AppTextStyles.bodyXSmall,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildLeaderboardItem(
    int rank,
    String name,
    int points,
    int level,
    String change, {
    required bool isCurrentUser,
  }) {
    final rankColor = switch (rank) {
      1 => Colors.amber[400],
      2 => Colors.grey[300],
      3 => Colors.brown[400],
      _ => AppColors.onSurfaceSecondary,
    };

    return Container(
      margin: EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        children: [
          // Rank
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: rankColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: Text(
                rank.toString(),
                style: AppTextStyles.bodySmall.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          SizedBox(width: AppSpacing.md),
          // Avatar
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: isCurrentUser ? AppColors.brand : AppColors.brandLight,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(
              Icons.person,
              color: isCurrentUser ? Colors.white : AppColors.brand,
              size: 24,
            ),
          ),
          SizedBox(width: AppSpacing.md),
          // Name and level
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        name,
                        style: AppTextStyles.bodyMedium.copyWith(
                          fontWeight: isCurrentUser
                              ? FontWeight.w600
                              : FontWeight.normal,
                          color: isCurrentUser
                              ? AppColors.brand
                              : AppColors.onSurface,
                        ),
                      ),
                    ),
                    if (isCurrentUser)
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.brandLight,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'You',
                          style: AppTextStyles.bodyXSmall.copyWith(
                            color: AppColors.brand,
                          ),
                        ),
                      ),
                  ],
                ),
                Text(
                  'Level $level',
                  style: AppTextStyles.bodyXSmall.copyWith(
                    color: AppColors.onSurfaceSecondary,
                  ),
                ),
              ],
            ),
          ),
          // Points and change
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$points',
                style: AppTextStyles.feedHeadline.copyWith(
                  color: AppColors.brand,
                ),
              ),
              Text(
                'pts',
                style: AppTextStyles.bodyXSmall.copyWith(
                  color: AppColors.onSurfaceSecondary,
                ),
              ),
            ],
          ),
          SizedBox(width: AppSpacing.sm),
          // Change indicator
          Container(
            padding: EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: _getChangeColor(change),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              change,
              style: AppTextStyles.bodySmall.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getChangeColor(String change) {
    if (change.startsWith('+')) {
      return AppColors.success;
    } else if (change.startsWith('-')) {
      return AppColors.danger;
    } else {
      return AppColors.onSurfaceSecondary;
    }
  }
}
