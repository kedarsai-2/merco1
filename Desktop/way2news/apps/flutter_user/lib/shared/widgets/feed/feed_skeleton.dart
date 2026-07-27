import 'package:flutter/material.dart';

import '../../../core/design_system/design_system.dart';

class FeedSkeleton extends StatelessWidget {
  const FeedSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      label: 'Loading stories',
      child: LayoutBuilder(
        builder: (context, constraints) {
          final shortViewport = constraints.maxHeight < 520;
          final imageHeight = (constraints.maxWidth / 1.6).clamp(
            shortViewport ? 96.0 : 120.0,
            (constraints.maxHeight * (shortViewport ? 0.24 : 0.36)).clamp(
              shortViewport ? 96.0 : 120.0,
              shortViewport ? 156.0 : 260.0,
            ),
          );
          return Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.base,
              AppSpacing.base,
              AppSpacing.base,
              AppSpacing.sm,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppSkeleton.box(
                  height: imageHeight,
                  borderRadius: AppRadius.card,
                ),
                const SizedBox(height: AppSpacing.base),
                const AppSkeleton.box(height: 24, width: 140),
                const SizedBox(height: AppSpacing.md),
                const AppSkeleton.box(height: 26),
                const SizedBox(height: AppSpacing.sm),
                const AppSkeleton.box(height: 26),
                const SizedBox(height: AppSpacing.sm),
                const AppSkeleton.box(height: 26, width: 260),
                const SizedBox(height: AppSpacing.md),
                const AppSkeleton.box(height: 18),
                const SizedBox(height: AppSpacing.xs),
                const AppSkeleton.box(height: 18, width: 300),
                SizedBox(
                  height: shortViewport ? AppSpacing.md : AppSpacing.xl,
                ),
                const AppSkeleton.box(
                  height: 62,
                  borderRadius: AppRadius.card,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
