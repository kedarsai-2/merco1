import 'package:flutter/material.dart';
import '../../../../core/design_system/design_system.dart';

class CricketMatchCard extends StatelessWidget {
  final String matchId;
  final String homeTeam;
  final String awayTeam;
  final String homeScore;
  final String awayScore;
  final String status;
  final bool isLive;
  final String venue;
  final String series;
  final VoidCallback onTap;

  const CricketMatchCard({
    super.key,
    required this.matchId,
    required this.homeTeam,
    required this.awayTeam,
    required this.homeScore,
    required this.awayScore,
    required this.status,
    required this.isLive,
    required this.venue,
    required this.series,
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
              // Header with series and venue
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          series,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.onSurfaceSecondary,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          venue,
                          style: AppTextStyles.bodyXSmall.copyWith(
                            color: AppColors.onSurfaceMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Live indicator
                  if (isLive)
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.brand,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'LIVE',
                        style: AppTextStyles.label.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ),
                ],
              ),
              SizedBox(height: AppSpacing.md),
              // Team names and scores
              Row(
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          homeTeam,
                          style: AppTextStyles.feedHeadline,
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: AppSpacing.sm),
                        Text(
                          homeScore.isEmpty ? '-' : homeScore,
                          style: AppTextStyles.heroHeadline.copyWith(
                            color: AppColors.brand,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: 8,
                    ),
                    child: Text(
                      'vs',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.onSurfaceSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          awayTeam,
                          style: AppTextStyles.feedHeadline,
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: AppSpacing.sm),
                        Text(
                          awayScore.isEmpty ? '-' : awayScore,
                          style: AppTextStyles.heroHeadline.copyWith(
                            color: AppColors.brand,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: AppSpacing.md),
              // Status bar
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.surfacePressed,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  status,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.onSurfaceSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
