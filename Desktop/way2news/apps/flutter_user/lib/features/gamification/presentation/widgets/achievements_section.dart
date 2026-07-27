import 'package:flutter/material.dart';
import '../../../../core/design_system/design_system.dart';

class AchievementsSection extends StatelessWidget {
  AchievementsSection({super.key});

  final List<Map<String, dynamic>> achievements = [
    {
      'id': 'first_read',
      'title': 'First Article',
      'description': 'Read your first article',
      'icon': '📚',
      'points': 50,
      'category': 'Beginner',
      'isUnlocked': true,
      'progress': 1,
      'maxProgress': 1,
      'unlockDate': DateTime.now().subtract(Duration(days: 2)),
    },
    {
      'id': 'daily_reader',
      'title': 'Daily Reader',
      'description': 'Read articles for 7 consecutive days',
      'icon': '🔥',
      'points': 200,
      'category': 'Streak',
      'isUnlocked': false,
      'progress': 5,
      'maxProgress': 7,
    },
    {
      'id': 'category_expert',
      'title': 'Category Expert',
      'description': 'Read 50 articles in Politics',
      'icon': '🎯',
      'points': 300,
      'category': 'Reading',
      'isUnlocked': false,
      'progress': 32,
      'maxProgress': 50,
    },
    {
      'id': 'comment_king',
      'title': 'Comment King',
      'description': 'Post 100 comments',
      'icon': '💬',
      'points': 400,
      'category': 'Social',
      'isUnlocked': false,
      'progress': 23,
      'maxProgress': 100,
    },
    {
      'id': 'bookmark_master',
      'title': 'Bookmark Master',
      'description': 'Bookmark 25 articles',
      'icon': '🔖',
      'points': 150,
      'category': 'Organization',
      'isUnlocked': true,
      'progress': 25,
      'maxProgress': 25,
      'unlockDate': DateTime.now().subtract(Duration(days: 1)),
    },
    {
      'id': 'speed_reader',
      'title': 'Speed Reader',
      'description': 'Read 100 articles in a month',
      'icon': '⚡',
      'points': 350,
      'category': 'Reading',
      'isUnlocked': false,
      'progress': 67,
      'maxProgress': 100,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Recent Achievements',
                style: AppTextStyles.feedHeadline,
              ),
            ),
            Text(
              '${achievements.where((a) => a['isUnlocked']).length}/${achievements.length}',
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.brand,
              ),
            ),
          ],
        ),
        SizedBox(height: AppSpacing.md),
        // Unlocked achievements
        ...achievements
            .where((a) => a['isUnlocked'])
            .take(3)
            .map((achievement) {
          return _buildAchievementCard(
            achievement,
            isUnlocked: true,
          );
        }),
        SizedBox(height: AppSpacing.lg),
        // In-progress achievements
        Text(
          'In Progress',
          style: AppTextStyles.feedHeadline,
        ),
        SizedBox(height: AppSpacing.md),
        ...achievements
            .where((a) => !a['isUnlocked'])
            .take(3)
            .map((achievement) {
          return _buildAchievementCard(
            achievement,
            isUnlocked: false,
          );
        }),
      ],
    );
  }

  Widget _buildAchievementCard(Map<String, dynamic> achievement,
      {required bool isUnlocked}) {
    return Card(
      elevation: 0,
      color: AppColors.surfaceRaised,
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: isUnlocked
                    ? AppColors.brandLight
                    : AppColors.surfacePressed,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  achievement['icon'],
                  style: TextStyle(fontSize: 24),
                ),
              ),
            ),
            SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        achievement['title'],
                        style: AppTextStyles.bodyMedium.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(width: 8),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.brandLight,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          achievement['category'],
                          style: AppTextStyles.bodyXSmall.copyWith(
                            color: AppColors.brand,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 4),
                  Text(
                    achievement['description'],
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.onSurfaceSecondary,
                    ),
                  ),
                  if (!isUnlocked) ...[
                    SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: (achievement['progress'] as double) /
                          (achievement['maxProgress'] as double),
                      backgroundColor: AppColors.surfacePressed,
                      valueColor: AlwaysStoppedAnimation(AppColors.brand),
                    ),
                    SizedBox(height: 4),
                    Text(
                      '${achievement['progress']}/${achievement['maxProgress']} points',
                      style: AppTextStyles.bodyXSmall.copyWith(
                        color: AppColors.onSurfaceSecondary,
                      ),
                    ),
                  ] else ...[
                    SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.check_circle,
                          color: AppColors.success,
                          size: 16,
                        ),
                        SizedBox(width: 4),
                        Text(
                          '+${achievement['points']} points',
                          style: AppTextStyles.bodyXSmall.copyWith(
                            color: AppColors.success,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
