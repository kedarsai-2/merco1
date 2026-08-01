import 'package:flutter/material.dart';
import '../../../core/design_system/design_system.dart';

/// Full-screen loading indicator with optional message.
class AppLoadingView extends StatelessWidget {
  const AppLoadingView({
    super.key,
    this.message,
    this.showSkeleton = false,
    this.skeletonCount = 3,
  });

  final String? message;
  final bool showSkeleton;
  final int skeletonCount;

  @override
  Widget build(BuildContext context) {
    if (showSkeleton) {
      return Semantics(
        container: true,
        liveRegion: true,
        label: message ?? 'Loading',
        child: ExcludeSemantics(
          child: AppFeedSkeleton(itemCount: skeletonCount),
        ),
      );
    }

    return Semantics(
      container: true,
      liveRegion: true,
      label: message ?? 'Loading',
      child: ExcludeSemantics(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(color: AppColors.brand),
              if (message != null) ...[
                const SizedBox(height: AppSpacing.base),
                Text(
                  message!,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.onSurfaceSecondaryOf(context),
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Inline loading overlay for partial screen refresh.
class AppLoadingOverlay extends StatelessWidget {
  const AppLoadingOverlay({
    super.key,
    required this.isLoading,
    required this.child,
  });

  final bool isLoading;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ExcludeSemantics(
          excluding: isLoading,
          child: AbsorbPointer(absorbing: isLoading, child: child),
        ),
        if (isLoading)
          Positioned.fill(
            child: Semantics(
              container: true,
              liveRegion: true,
              label: 'Loading',
              child: ExcludeSemantics(
                child: ColoredBox(
                  color: AppColors.onSurface.withValues(alpha: 0.05),
                  child: const Center(
                    child: CircularProgressIndicator(color: AppColors.brand),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Pull-to-refresh wrapper with branded colour.
class AppRefreshIndicator extends StatelessWidget {
  const AppRefreshIndicator({
    super.key,
    required this.onRefresh,
    required this.child,
  });

  final Future<void> Function() onRefresh;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      color: AppColors.brand,
      backgroundColor: AppColors.surfaceRaised,
      strokeWidth: 2.5,
      child: child,
    );
  }
}
