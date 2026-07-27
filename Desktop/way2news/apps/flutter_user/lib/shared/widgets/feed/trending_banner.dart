import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/design_system/design_system.dart';

/// Breaking news banner that slides in from the top with auto-dismiss support.
class TrendingBanner extends StatefulWidget {
  const TrendingBanner({
    super.key,
    required this.headline,
    this.subtitle,
    this.onTap,
    this.onDismiss,
    this.autoDismissAfter = const Duration(seconds: 30),
  });

  final String headline;
  final String? subtitle;
  final VoidCallback? onTap;
  final VoidCallback? onDismiss;
  final Duration autoDismissAfter;

  @override
  State<TrendingBanner> createState() => _TrendingBannerState();
}

class _TrendingBannerState extends State<TrendingBanner>
    with SingleTickerProviderStateMixin {
  Timer? _autoDismissTimer;
  bool _isVisible = true;
  late final AnimationController _controller;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppDurations.banner,
    );
    _slide = Tween<Offset>(
      begin: const Offset(0, -1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    _controller.forward();

    HapticFeedback.lightImpact();
    if (widget.autoDismissAfter > Duration.zero) {
      _autoDismissTimer = Timer(widget.autoDismissAfter, _dismiss);
    }
  }

  void _dismiss() {
    if (!_isVisible || !mounted) return;
    _isVisible = false;
    _autoDismissTimer?.cancel();
    widget.onDismiss?.call();
  }

  @override
  void dispose() {
    _autoDismissTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final content = Material(
      color: AppColors.brand.withValues(alpha: 0.08),
      child: InkWell(
        onTap: widget.onTap,
        child: DecoratedBox(
          decoration: const BoxDecoration(
            border: Border(
              bottom: BorderSide(color: AppColors.brand, width: 2),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.base,
              vertical: AppSpacing.md,
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xxs,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.brand,
                    borderRadius: AppRadius.chip,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(AppIcons.breaking,
                          size: 12, color: Colors.white),
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        'BREAKING',
                        style: AppTextStyles.overline
                            .copyWith(color: Colors.white),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.headline,
                        style: AppTextStyles.feedHeadline.copyWith(
                          color: AppColors.onSurfaceOf(context),
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (widget.subtitle != null) ...[
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          widget.subtitle!,
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.onSurfaceSecondaryOf(context),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(AppIcons.close, size: 20),
                  onPressed: _dismiss,
                  tooltip: 'Dismiss',
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (AppMotion.reduceMotion(context)) return content;

    return SlideTransition(position: _slide, child: content);
  }
}

/// Horizontal trending stories strip for the home feed header.
class TrendingStoriesStrip extends StatelessWidget {
  const TrendingStoriesStrip({
    super.key,
    required this.headlines,
    required this.onStoryTap,
  });

  final List<String> headlines;
  final ValueChanged<int> onStoryTap;

  @override
  Widget build(BuildContext context) {
    if (headlines.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.base),
        itemCount: headlines.length,
        separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.md),
        itemBuilder: (context, index) {
          return AppMotion.scaleTap(
            onTap: () => onStoryTap(index),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: AppColors.brand.withValues(alpha: 0.1),
                borderRadius: AppRadius.chip,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(AppIcons.trending,
                      size: 14, color: AppColors.brand),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    headlines[index],
                    style: AppTextStyles.label.copyWith(color: AppColors.brand),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
