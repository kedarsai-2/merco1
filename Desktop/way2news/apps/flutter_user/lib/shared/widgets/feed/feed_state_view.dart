import 'package:flutter/material.dart';

import '../../../core/design_system/design_system.dart';
import '../../../core/features/content/presentation/providers/content_providers.dart';
import '../feedback/empty_state.dart';
import '../feedback/error_widget.dart';

class FeedStateView extends StatelessWidget {
  const FeedStateView({
    super.key,
    required this.feed,
    required this.onRetry,
    required this.onRefresh,
  });

  final FeedState feed;
  final VoidCallback onRetry;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    if (feed.articles.isEmpty && feed.error != null) {
      return _error(context);
    }
    if (feed.articles.isEmpty) {
      return AppEmptyState(
        title: 'No stories yet',
        message:
            'There are no stories for this feed right now. Refresh or try another topic.',
        icon: Icons.newspaper_outlined,
        actionLabel: 'Refresh',
        onAction: onRefresh,
      );
    }
    if (feed.isFallbackContent && feed.issue != null) {
      return _InlineIssueBanner(issue: feed.issue!);
    }
    if (feed.error != null) {
      return AppErrorBanner(message: feed.error!, onRetry: onRetry);
    }
    return const SizedBox.shrink();
  }

  Widget _error(BuildContext context) {
    final issue = feed.issue;
    final title = switch (issue?.kind) {
      FeedIssueKind.offline => 'You are offline',
      FeedIssueKind.timeout => 'The feed timed out',
      FeedIssueKind.server => 'News service unavailable',
      FeedIssueKind.error || null => 'Could not load stories',
    };
    final message = switch (issue?.kind) {
      FeedIssueKind.offline =>
        'Connect to the internet to load the latest stories. Cached stories will appear here when available.',
      FeedIssueKind.timeout =>
        'The API did not respond in time. We are not showing demo stories as live news.',
      FeedIssueKind.server =>
        'The server returned an error. Try again in a moment.',
      FeedIssueKind.error ||
      null =>
        feed.error ?? 'Something went wrong while loading stories.',
    };
    final icon = switch (issue?.kind) {
      FeedIssueKind.offline => Icons.wifi_off_rounded,
      FeedIssueKind.timeout => Icons.timer_off_outlined,
      FeedIssueKind.server => Icons.cloud_off_outlined,
      FeedIssueKind.error || null => Icons.error_outline_rounded,
    };

    return AppErrorView(
      title: title,
      message: message,
      icon: icon,
      retryLabel: 'Retry',
      onRetry: onRetry,
    );
  }
}

class _InlineIssueBanner extends StatelessWidget {
  const _InlineIssueBanner({required this.issue});

  final FeedIssue issue;

  @override
  Widget build(BuildContext context) {
    final tone = switch (issue.kind) {
      FeedIssueKind.offline => AppBannerTone.offline,
      FeedIssueKind.timeout => AppBannerTone.error,
      FeedIssueKind.server => AppBannerTone.error,
      FeedIssueKind.error => AppBannerTone.error,
    };
    final message = switch (issue.kind) {
      FeedIssueKind.offline =>
        'Offline cache or sample content is clearly marked.',
      FeedIssueKind.timeout => 'API timeout - showing sample stories',
      FeedIssueKind.server =>
        'Server unavailable - showing marked sample stories only.',
      FeedIssueKind.error =>
        'API unavailable - showing marked sample stories only.',
    };

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.base,
        AppSpacing.sm,
        AppSpacing.base,
        AppSpacing.xs,
      ),
      child: AppBanner(
        message: message,
        semanticLabel: '${issue.label}. $message',
        tone: tone,
      ),
    );
  }
}
