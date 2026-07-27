import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/design_system/design_system.dart';

class ReadingStreakSection extends StatelessWidget {
  ReadingStreakSection({super.key});

  final Map<String, dynamic> streakData = {
    'currentStreak': 5,
    'longestStreak': 12,
    'lastReadDate': DateTime.now().subtract(Duration(days: 1)),
    'totalArticlesRead': 156,
    'currentMonthReads': 45,
    'weeklyReads': [8, 12, 6, 9, 15, 11, 8], // Mon-Sun
  };

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Reading Streak',
          style: AppTextStyles.feedHeadline,
        ),
        SizedBox(height: AppSpacing.md),
        // Current streak card
        Card(
          elevation: 0,
          color: AppColors.surfaceRaised,
          child: Padding(
            padding: EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: const [
                        AppColors.brand,
                        AppColors.brandHover,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(32),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.brand.withValues(alpha: 0.3),
                        blurRadius: 8,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${streakData['currentStreak']}',
                        style: AppTextStyles.heroHeadline.copyWith(
                          color: Colors.white,
                          fontSize: 24,
                        ),
                      ),
                      Text(
                        'days',
                        style: AppTextStyles.bodyXSmall.copyWith(
                          color: Colors.white.withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Current Streak',
                        style: AppTextStyles.bodyMedium,
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Best: ${streakData['longestStreak']} days',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.onSurfaceSecondary,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Last read: ${_formatDate(streakData['lastReadDate'])}',
                        style: AppTextStyles.bodyXSmall.copyWith(
                          color: AppColors.danger,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: AppSpacing.md),
        // Weekly progress
        Text(
          'This Week',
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
                // Weekly read count
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Articles Read',
                      style: AppTextStyles.bodyMedium,
                    ),
                    Text(
                      '${streakData['currentMonthReads']} this month',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.onSurfaceSecondary,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: AppSpacing.md),
                // Weekly bar chart
                Row(
                  children: [
                    ...streakData['weeklyReads'].asMap().entries.map((entry) {
                      final dayIndex = entry.key;
                      final count = entry.value;
                      final dayName =
                          ['M', 'T', 'W', 'T', 'F', 'S', 'S'][dayIndex];
                      final isToday = dayIndex == DateTime.now().weekday - 1;

                      return Expanded(
                        child: Column(
                          children: [
                            Text(
                              dayName,
                              style: AppTextStyles.bodyXSmall.copyWith(
                                color: isToday
                                    ? AppColors.brand
                                    : AppColors.onSurfaceSecondary,
                              ),
                            ),
                            SizedBox(height: 8),
                            Container(
                              height: count * 3.0, // Scale factor
                              decoration: BoxDecoration(
                                color: isToday
                                    ? AppColors.brand
                                    : AppColors.brandLight,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              count.toString(),
                              style: AppTextStyles.bodyXSmall.copyWith(
                                color: isToday
                                    ? AppColors.brand
                                    : AppColors.onSurfaceSecondary,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ],
                ),
                SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Icon(
                      Icons.local_fire_department,
                      color: AppColors.brand,
                      size: 16,
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Keep reading to maintain your streak!',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.brand,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    return DateFormat('MMM dd').format(date);
  }
}
