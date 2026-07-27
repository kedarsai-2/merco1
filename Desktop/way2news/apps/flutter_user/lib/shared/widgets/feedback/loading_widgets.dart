import 'package:flutter/material.dart';
import '../../../core/design_system/design_system.dart';

/// Full-screen loading indicator with optional message.
class AppLoadingView extends StatelessWidget {
  const AppLoadingView({
    super.key,
    this.message,
    this.showSkeleton = false,
    this.skeletonCount = 3,
    this.variant = AppFeedbackVariant.fullScreen,
  });

  final String? message;
  final bool showSkeleton;
  final int skeletonCount;
  final AppFeedbackVariant variant;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.semanticOf(context);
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

    if (variant == AppFeedbackVariant.compact) {
      return Semantics(
        container: true,
        liveRegion: true,
        label: message ?? 'Loading',
        child: ExcludeSemantics(
          child: Padding(
            padding: AppSpacing.cardPadding,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    color: colors.primary,
                    strokeWidth: 2.5,
                  ),
                ),
                if (message != null) ...[
                  const SizedBox(width: AppSpacing.md),
                  Flexible(
                    child: Text(
                      message!,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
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
              CircularProgressIndicator(color: colors.primary),
              if (message != null) ...[
                const SizedBox(height: AppSpacing.base),
                Text(
                  message!,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: colors.textSecondary,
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
    final colors = AppColors.semanticOf(context);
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
                  color: colors.textPrimary.withValues(alpha: 0.05),
                  child: Center(
                    child: CircularProgressIndicator(color: colors.primary),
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
      color: AppColors.semanticOf(context).primary,
      backgroundColor: AppColors.semanticOf(context).surface,
      strokeWidth: 2.5,
      child: child,
    );
  }
}
