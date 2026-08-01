import 'package:flutter/material.dart';
import '../../../../core/design_system/design_system.dart';

class CricketStatsTab extends StatelessWidget {
  final String teamName;
  final String playerPosition;
  final Map<String, dynamic> stats;
  final List<Map<String, dynamic>> topPerformers;

  const CricketStatsTab({
    super.key,
    required this.teamName,
    required this.playerPosition,
    required this.stats,
    required this.topPerformers,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppSpacing.pagePadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$teamName - $playerPosition',
            style: AppTextStyles.sectionHeadline,
          ),
          SizedBox(height: AppSpacing.lg),
          // Stats overview
          _buildStatsOverview(),
          SizedBox(height: AppSpacing.lg),
          // Top performers
          _buildTopPerformers(),
        ],
      ),
    );
  }

  Widget _buildStatsOverview() {
    return Card(
      elevation: 0,
      color: AppColors.surfaceRaised,
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Statistics Overview',
              style: AppTextStyles.feedHeadline,
            ),
            SizedBox(height: AppSpacing.md),
            GridView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: AppSpacing.md,
                mainAxisSpacing: AppSpacing.md,
                childAspectRatio: 1.2,
              ),
              itemCount: stats.length,
              itemBuilder: (context, index) {
                final key = stats.keys.elementAt(index);
                final value = stats[key];
                return _buildStatCard(key, value.toString());
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String statName, String value) {
    return Container(
      padding: EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfacePressed,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text(
            statName,
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.onSurfaceSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 8),
          Text(
            value,
            style: AppTextStyles.heroHeadline.copyWith(
              color: AppColors.brand,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildTopPerformers() {
    return Card(
      elevation: 0,
      color: AppColors.surfaceRaised,
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Top Performers',
              style: AppTextStyles.feedHeadline,
            ),
            SizedBox(height: AppSpacing.md),
            ...topPerformers.asMap().entries.map((entry) {
              final index = entry.key;
              final performer = entry.value;
              return Padding(
                padding: EdgeInsets.only(bottom: AppSpacing.md),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.brandLight,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Center(
                        child: Text(
                          '${index + 1}',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.brand,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            performer['name'] as String,
                            style: AppTextStyles.bodyMedium,
                          ),
                          Text(
                            performer['stat'] as String,
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.onSurfaceSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }
}