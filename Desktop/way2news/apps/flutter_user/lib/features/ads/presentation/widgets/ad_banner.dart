import 'package:flutter/material.dart';
import '../../../../core/design_system/design_system.dart';
import '../utils/ad_launcher.dart';

class AdBanner extends StatelessWidget {
  final String title;
  final String description;
  final String imageUrl;
  final String targetUrl;

  /// H10: optional tap callback — falls back to opening [targetUrl]
  /// via [AdLauncher] so existing call sites (which never wired up a
  /// URL launcher) start working without further changes.
  final VoidCallback? onAdTapped;
  final VoidCallback onAdDismissed;
  final String category;
  final bool isSponsored;

  const AdBanner({
    super.key,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.targetUrl,
    this.onAdTapped,
    required this.onAdDismissed,
    required this.category,
    required this.isSponsored,
  });

  VoidCallback _effectiveTapHandler(BuildContext context) {
    return onAdTapped ?? () => AdLauncher.open(context, targetUrl);
  }

  @override
  Widget build(BuildContext context) {
    // H8: same dismiss-vs-InkWell hit-test fix as NativeAd. Reserve
    // top-right gap in the body padding and use opaque hit-testing on
    // the dismiss control.
    return Card(
      elevation: 0,
      color: AppColors.surfaceRaised,
      child: Stack(
        children: [
          InkWell(
            onTap: _effectiveTapHandler(context),
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Sponsor badge
                  Row(
                    children: [
                      if (isSponsored)
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.warning.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.monetization_on,
                                color: AppColors.warning,
                                size: 16,
                              ),
                              SizedBox(width: 4),
                              Text(
                                'Sponsored',
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: AppColors.warning,
                                ),
                              ),
                            ],
                          ),
                        ),
                      const Spacer(),
                      Icon(
                        Icons.open_in_new,
                        color: AppColors.onSurfaceSecondary,
                        size: 16,
                      ),
                      const SizedBox(width: 28), // H8: reserve gap for dismiss
                    ],
                  ),
                  SizedBox(height: AppSpacing.md),
                  // Image
                  Container(
                    width: double.infinity,
                    height: 120,
                    decoration: BoxDecoration(
                      color: AppColors.surfacePressed,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      // B2: use AppImage instead of bare Image.network.
                      child: AppImage(
                        url: imageUrl,
                        fit: BoxFit.cover,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                  SizedBox(height: AppSpacing.md),
                  // Title
                  Text(
                    title,
                    style: AppTextStyles.feedHeadline,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: AppSpacing.sm),
                  // Description
                  Text(
                    description,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.onSurfaceSecondary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: AppSpacing.sm),
                  // Category and CTA
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.brandLight,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          category,
                          style: AppTextStyles.bodyXSmall.copyWith(
                            color: AppColors.brand,
                          ),
                        ),
                      ),
                      Spacer(),
                      Text(
                        'Learn more',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.brand,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(width: 4),
                      Icon(
                        Icons.arrow_forward_ios,
                        color: AppColors.brand,
                        size: 16,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          // Dismiss button — H8: opaque hit-test, lives in the gap
          // reserved at the top of the body so it cannot overlap
          // "open_in_new" or the InkWell's hit region.
          Positioned(
            top: 8,
            right: 8,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onAdDismissed,
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: AppColors.surfacePressed,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.close,
                  color: AppColors.onSurfaceSecondary,
                  size: 16,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
