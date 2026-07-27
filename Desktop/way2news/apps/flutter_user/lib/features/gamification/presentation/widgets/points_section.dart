import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/design_system/design_system.dart';

class PointsSection extends StatelessWidget {
  PointsSection({super.key});

  final List<Map<String, dynamic>> pointsHistory = [
    {
      'date': DateTime.now().subtract(Duration(hours: 2)),
      'action': 'Read article',
      'category': 'Reading',
      'points': 10,
    },
    {
      'date': DateTime.now().subtract(Duration(hours: 5)),
      'action': 'Daily streak',
      'category': 'Achievement',
      'points': 20,
    },
    {
      'date': DateTime.now().subtract(Duration(days: 1)),
      'action': 'Comment posted',
      'category': 'Social',
      'points': 5,
    },
    {
      'date': DateTime.now().subtract(Duration(days: 1)),
      'action': 'Bookmark saved',
      'category': 'Organization',
      'points': 15,
    },
    {
      'date': DateTime.now().subtract(Duration(days: 2)),
      'action': 'Category expert',
      'category': 'Achievement',
      'points': 50,
    },
  ];

  final List<Map<String, dynamic>> categoryStats = [
    {'category': 'Reading', 'points': 1200, 'percentage': 0.49},
    {'category': 'Achievement', 'points': 800, 'percentage': 0.33},
    {'category': 'Social', 'points': 300, 'percentage': 0.12},
    {'category': 'Organization', 'points': 150, 'percentage': 0.06},
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Points breakdown by category
        Text(
          'Points Breakdown',
          style: AppTextStyles.feedHeadline,
        ),
        SizedBox(height: AppSpacing.md),
        Card(
          elevation: 0,
          color: AppColors.surfaceRaised,
          child: Padding(
            padding: EdgeInsets.all(AppSpacing.md),
            child: Column(
              children: [
                // Circular progress indicator
                SizedBox(
                  width: 120,
                  height: 120,
                  child: Stack(
                    children: [
                      CircularProgressIndicator(
                        value: 2450 / 5000,
                        backgroundColor: AppColors.surfacePressed,
                        valueColor:
                            AlwaysStoppedAnimation<Color>(AppColors.brand),
                        strokeWidth: 8,
                      ),
                      Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '2,450',
                              style: AppTextStyles.heroHeadline.copyWith(
                                color: AppColors.brand,
                                fontSize: 20,
                              ),
                            ),
                            Text(
                              'of 5,000',
                              style: AppTextStyles.bodyXSmall.copyWith(
                                color: AppColors.onSurfaceSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: AppSpacing.md),
                // Category breakdown
                ...categoryStats.map((category) {
                  return Padding(
                    padding: EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: Text(
                            category['category'] as String,
                            style: AppTextStyles.bodyMedium,
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text(
                            '${category['points']} pts',
                            style: AppTextStyles.bodySmall,
                            textAlign: TextAlign.right,
                          ),
                        ),
                        SizedBox(width: 8),
                        Container(
                          width: 40,
                          height: 8,
                          decoration: BoxDecoration(
                            color: AppColors.surfacePressed,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: FractionallySizedBox(
                            alignment: Alignment.centerLeft,
                            widthFactor: category['percentage'] as double,
                            child: Container(
                              decoration: BoxDecoration(
                                color: AppColors.brand,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
        SizedBox(height: AppSpacing.lg),
        // Recent points history
        Text(
          'Recent Activity',
          style: AppTextStyles.feedHeadline,
        ),
        SizedBox(height: AppSpacing.md),
        Card(
          elevation: 0,
          color: AppColors.surfaceRaised,
          child: Padding(
            padding: EdgeInsets.all(AppSpacing.md),
            child: Column(
              children: [
                ...pointsHistory.map((activity) {
                  return Padding(
                    padding: EdgeInsets.only(bottom: AppSpacing.md),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: _getCategoryColor(activity['category']),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Icon(
                            _getCategoryIcon(activity['category']),
                            color: Colors.white,
                            size: 16,
                          ),
                        ),
                        SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                activity['action'] as String,
                                style: AppTextStyles.bodyMedium,
                              ),
                              Text(
                                _formatDate(activity['date'] as DateTime),
                                style: AppTextStyles.bodyXSmall.copyWith(
                                  color: AppColors.onSurfaceSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '+${activity['points']}',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.brand,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'Reading':
        return AppColors.brandLight;
      case 'Achievement':
        return AppColors.success;
      case 'Social':
        return AppColors.warning;
      case 'Organization':
        return AppColors.info;
      default:
        return AppColors.onSurfaceSecondary;
    }
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Reading':
        return Icons.book;
      case 'Achievement':
        return Icons.star;
      case 'Social':
        return Icons.chat;
      case 'Organization':
        return Icons.bookmark;
      default:
        return Icons.stars;
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return DateFormat('MMM dd').format(date);
    }
  }
}
