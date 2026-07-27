import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../../core/notification/breaking_news_service.dart';
import '../../../core/design_system/design_system.dart';

class BreakingNewsBanner extends ConsumerStatefulWidget {
  const BreakingNewsBanner({super.key});

  @override
  ConsumerState<BreakingNewsBanner> createState() => _BreakingNewsBannerState();
}

class _BreakingNewsBannerState extends ConsumerState<BreakingNewsBanner> {
  bool _isVisible = false;
  AnimationController? _animationController;
  late final BreakingNewsService _breakingNewsService;

  @override
  void initState() {
    super.initState();
    _breakingNewsService = ref.read(breakingNewsServiceProvider);
    _breakingNewsService.addListener(_onBreakingNewsChanged);

    // Start banner when breaking news is available
    _checkBreakingNews();
  }

  @override
  void dispose() {
    _breakingNewsService.removeListener(_onBreakingNewsChanged);
    _animationController?.dispose();
    super.dispose();
  }

  void _onBreakingNewsChanged() {
    if (!mounted) return;
    _checkBreakingNews();
  }

  void _checkBreakingNews() {
    if (_breakingNewsService.currentBreakingNews != null && !_isVisible) {
      _showBanner();
    }
  }

  void _showBanner() {
    if (!mounted) return;
    setState(() => _isVisible = true);
    // Note: HapticFeedback is commented out as it requires native integration
    // HapticFeedback.lightImpact();
  }

  void _dismissBanner() {
    if (_animationController != null) {
      _animationController!.reverse().then((_) {
        if (!mounted) return;
        setState(() => _isVisible = false);
        _breakingNewsService.dismissBreakingNews();
      });
    } else {
      setState(() => _isVisible = false);
      _breakingNewsService.dismissBreakingNews();
    }
  }

  void _scrollToArticle() {
    final breakingNews = _breakingNewsService.currentBreakingNews;
    if (breakingNews != null && breakingNews.id.isNotEmpty) {
      context.push(
        '/article/${Uri.encodeComponent(breakingNews.id)}',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isVisible) return const SizedBox.shrink();

    final breakingNews = _breakingNewsService.currentBreakingNews;
    if (breakingNews == null) return const SizedBox.shrink();

    return Material(
      color: AppColors.danger,
      child: AnimatedContainer(
        duration: AppMotion.duration(
          context,
          const Duration(milliseconds: 300),
        ),
        curve: AppMotion.curve(context, Curves.easeOut),
        padding: AppSpacing.pagePadding,
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.priority_high_outlined,
                    color: Colors.white,
                    size: 16,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    'BREAKING',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    breakingNews.title,
                    style: AppTextStyles.bodyLarge.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    timeago.format(breakingNews.publishedAt),
                    style: AppTextStyles.bodySmall.copyWith(
                      color: Colors.white.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: _scrollToArticle,
              icon:
                  const Icon(Icons.arrow_forward_outlined, color: Colors.white),
              tooltip: 'Open breaking story',
              style: IconButton.styleFrom(
                backgroundColor: Colors.white.withValues(alpha: 0.2),
                minimumSize: const Size(44, 44),
              ),
            ),
            IconButton(
              onPressed: _dismissBanner,
              icon: const Icon(Icons.close, color: Colors.white),
              tooltip: 'Dismiss breaking story',
              style: IconButton.styleFrom(
                backgroundColor: Colors.white.withValues(alpha: 0.2),
                minimumSize: const Size(44, 44),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
