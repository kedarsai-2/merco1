import 'package:flutter/material.dart';
import '../../../../core/design_system/design_system.dart';
import '../utils/ad_launcher.dart';

class NativeAd extends StatelessWidget {
  final String title;
  final String description;
  final String imageUrl;
  final String targetUrl;
  final String brandName;
  final String category;

  /// Tap callback. If `null`, the widget will open [targetUrl] via
  /// [AdLauncher] (H10). Callers can still override to attach analytics,
  /// confirmation dialogs, etc.
  final VoidCallback? onAdTapped;
  final VoidCallback onAdDismissed;

  const NativeAd({
    super.key,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.targetUrl,
    required this.brandName,
    required this.category,
    this.onAdTapped,
    required this.onAdDismissed,
  });

  /// Returns either the caller-supplied callback or a default that
  /// launches [targetUrl] externally.
  VoidCallback _effectiveTapHandler(BuildContext context) {
    return onAdTapped ?? () => AdLauncher.open(context, targetUrl);
  }

  @override
  Widget build(BuildContext context) {
    // H8: the previous layout placed the dismiss button in a Stack *over*
    // the InkWell, which meant tapping near the right edge of the ad body
    // (e.g. the "Learn more" arrow or trailing text) could fire
    // `onAdDismissed` instead of `onAdTapped`. Fix: reserve a dedicated
    // column on the right for the dismiss control by giving the Row a
    // fixed-width trailing gap, then placing the dismiss in that gap
    // using `Stack` only for vertical alignment — never crossing the
    // body InkWell's hit region.
    return Card(
      elevation: 0,
      color: AppColors.surfaceRaised,
      child: Stack(
        children: [
          // Ad content — uses a stack of InkWell over a constrained width
          // so the right edge never overlaps the dismiss control.
          InkWell(
            onTap: _effectiveTapHandler(context),
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md + 28, // reserve a gap on the right
                AppSpacing.md,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Ad image
                  Container(
                    width: 80,
                    height: 80,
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
                  SizedBox(width: AppSpacing.md),
                  // Ad details
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Brand and category
                        Row(
                          children: [
                            Text(
                              brandName,
                              style: AppTextStyles.feedHeadline.copyWith(
                                fontSize: 14,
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
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                category,
                                style: AppTextStyles.bodyXSmall.copyWith(
                                  color: AppColors.brand,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: AppSpacing.sm),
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
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: AppSpacing.sm),
                        // CTA
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.brand,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Learn More',
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              SizedBox(width: 4),
                              Icon(
                                Icons.arrow_forward,
                                color: Colors.white,
                                size: 16,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Dismiss button — `HitTestBehavior.opaque` guarantees it
          // captures the tap rather than letting it fall through to the
          // InkWell. It lives in the right-edge gap reserved by the
          // InkWell's `Padding`, so the two regions never overlap.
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
