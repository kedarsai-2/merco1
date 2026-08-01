import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../../theme/app_colors.dart';
import '../design_tokens.dart';

/// Shimmer skeleton primitives for loading states.
class AppSkeleton extends StatelessWidget {
  const AppSkeleton({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius,
  });

  const AppSkeleton.box({
    super.key,
    this.width = double.infinity,
    required this.height,
    this.borderRadius,
  });

  final double? width;
  final double height;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final base = isDark ? AppColors.surfaceDarkPressed : AppColors.surfacePressed;
    final highlight =
        isDark ? AppColors.surfaceDarkHighest : AppColors.surfaceRaised;

    return Shimmer.fromColors(
      baseColor: base,
      highlightColor: highlight,
      period: AppDurations.shimmer,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: base,
          borderRadius: borderRadius ?? BorderRadius.circular(AppRadius.sm),
        ),
      ),
    );
  }
}

/// Full article card skeleton matching feed card dimensions.
class AppArticleCardSkeleton extends StatelessWidget {
  const AppArticleCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.cardGap),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppSkeleton.box(
            height: MediaQuery.sizeOf(context).width * 9 / 16,
            borderRadius: AppRadius.card,
          ),
          const SizedBox(height: AppSpacing.md),
          const AppSkeleton.box(height: 18),
          const SizedBox(height: AppSpacing.sm),
          const AppSkeleton.box(height: 18, width: 240),
          const SizedBox(height: AppSpacing.sm),
          const AppSkeleton.box(height: 14, width: 180),
          const SizedBox(height: AppSpacing.sm),
          const AppSkeleton.box(height: 12, width: 120),
        ],
      ),
    );
  }
}

/// List of skeleton cards for feed loading.
class AppFeedSkeleton extends StatelessWidget {
  const AppFeedSkeleton({super.key, this.itemCount = 4});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: AppSpacing.pagePadding,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: itemCount,
      itemBuilder: (_, __) => const AppArticleCardSkeleton(),
    );
  }
}

/// Circular avatar skeleton.
class AppAvatarSkeleton extends StatelessWidget {
  const AppAvatarSkeleton({super.key, this.size = 40});

  final double size;

  @override
  Widget build(BuildContext context) {
    return AppSkeleton(
      width: size,
      height: size,
      borderRadius: BorderRadius.circular(size / 2),
    );
  }
}
