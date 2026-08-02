import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/constants/api_constants.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/error/failure_user_message.dart';
import '../../../core/features/content/domain/entities/content_entities.dart';
import '../../../core/features/content/presentation/providers/content_providers.dart';
import '../../../core/storage/storage_providers.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/article/local_impact_section.dart';
import '../../../shared/widgets/article/trust_card_sheet.dart';
import '../../../shared/widgets/article/trust_indicator.dart';
import '../../../shared/widgets/widgets.dart';

typedef ArticleSourceLauncher = Future<bool> Function(Uri uri);

final articleSourceLauncherProvider = Provider<ArticleSourceLauncher>(
  (ref) => (uri) => launchUrl(uri, mode: LaunchMode.externalApplication),
);

class StoryDetailPage extends ConsumerStatefulWidget {
  const StoryDetailPage({super.key, required this.articleId});

  final String articleId;

  @override
  ConsumerState<StoryDetailPage> createState() => _StoryDetailPageState();
}

class _StoryDetailPageState extends ConsumerState<StoryDetailPage> {
  static const _readingTextScaleKey = 'article_reading_text_scale';
  static const _defaultReadingScale = 1.0;
  static const _minReadingScale = 0.9;
  static const _maxReadingScale = 1.25;

  late double _readingScale;

  @override
  void initState() {
    super.initState();
    final prefs = ref.read(sharedPreferencesProvider);
    _readingScale =
        (prefs.getDouble(_readingTextScaleKey) ?? _defaultReadingScale)
            .clamp(_minReadingScale, _maxReadingScale)
            .toDouble();
  }

  Future<void> _setReadingScale(double value) async {
    final next = value.clamp(_minReadingScale, _maxReadingScale).toDouble();
    setState(() => _readingScale = next);
    await ref.read(sharedPreferencesProvider).setDouble(
          _readingTextScaleKey,
          next,
        );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(articleDetailProvider(widget.articleId));
    final notifier = ref.read(articleDetailProvider(widget.articleId).notifier);

    if (state.isLoading) {
      return Scaffold(
        backgroundColor: AppColors.surfaceOf(context),
        appBar: _ReaderAppBar(onClose: _close),
        body: const AppLoadingView(
          message: 'Loading story',
          showSkeleton: false,
        ),
      );
    }

    if (state.error != null || state.article == null) {
      return Scaffold(
        backgroundColor: AppColors.surfaceOf(context),
        appBar: _ReaderAppBar(onClose: _close),
        body: AppErrorView(
          title: _errorTitle(state.issue),
          message: _errorMessage(state.error),
          icon: _errorIcon(state.issue),
          onRetry: notifier.load,
          retryLabel: 'Retry',
        ),
      );
    }

    final article = state.article!;
    return Scaffold(
      backgroundColor: AppColors.surfaceOf(context),
      appBar: _ReaderAppBar(
        onClose: _close,
        actions: [
          _TextSizeMenu(
            scale: _readingScale,
            onSelected: _setReadingScale,
          ),
          IconButton(
            tooltip: notifier.isBookmarked ? 'Saved' : 'Save',
            icon: Icon(
              notifier.isBookmarked
                  ? AppIcons.bookmarkFilled
                  : AppIcons.bookmark,
            ),
            onPressed: () => _toggleBookmark(notifier),
          ),
          PopupMenuButton<_ArticleMenuAction>(
            tooltip: 'More article actions',
            onSelected: (action) => _handleMenuAction(action, article),
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: _ArticleMenuAction.share,
                child: _MenuRow(icon: AppIcons.share, label: 'Share'),
              ),
              PopupMenuItem(
                value: _ArticleMenuAction.comments,
                child: _MenuRow(
                  icon: AppIcons.comment,
                  label: article.commentCount > 0
                      ? 'Comments (${article.commentCount})'
                      : 'Comments',
                ),
              ),
              if (_sourceUri(article) != null)
                const PopupMenuItem(
                  value: _ArticleMenuAction.source,
                  child: _MenuRow(
                    icon: Icons.open_in_new_rounded,
                    label: 'Open source link',
                  ),
                ),
              PopupMenuItem(
                value: _ArticleMenuAction.trust,
                child: _MenuRow(
                  icon: Icons.verified_user_outlined,
                  label: AppLocalizations.of(context)!.trustCard,
                ),
              ),
              if (_hasText(article.sourceName))
                PopupMenuItem(
                  value: _ArticleMenuAction.muteSource,
                  child: _MenuRow(
                    icon: Icons.volume_off_outlined,
                    label: 'Mute source: ${article.sourceName!.trim()}',
                  ),
                ),
              const PopupMenuItem(
                value: _ArticleMenuAction.report,
                child: _MenuRow(
                  icon: Icons.flag_outlined,
                  label: 'Report story',
                ),
              ),
            ],
          ),
        ],
      ),
      body: CustomScrollView(
        restorationId: 'article-${widget.articleId}',
        slivers: [
          if (state.isFallbackContent && state.issue != null)
            SliverToBoxAdapter(
              child: _ApiUnavailableBanner(issue: state.issue!),
            ),
          SliverToBoxAdapter(
            child: _ArticleReader(
              article: article,
              readingScale: _readingScale,
              isBookmarked: notifier.isBookmarked,
              isOffline: state.issue?.kind == FeedIssueKind.offline ||
                  state.isFallbackContent,
              onSave: () => _toggleBookmark(notifier),
              onShare: () => _shareArticle(article),
              onReport: () => _showReportDialog(article),
              onSourceTap: _sourceUri(article) == null
                  ? null
                  : () => _confirmOpenSource(article),
            ),
          ),
          SliverToBoxAdapter(
            child: _RelatedStories(articleId: article.id),
          ),
        ],
      ),
    );
  }

  void _close() {
    if (context.canPop()) {
      context.pop();
      return;
    }
    context.go('/home');
  }

  void _toggleBookmark(ArticleDetailNotifier notifier) {
    notifier.toggleBookmark().then((_) {
      if (mounted) setState(() {});
    });
  }

  Future<void> _handleMenuAction(
    _ArticleMenuAction action,
    ArticleDetail article,
  ) async {
    switch (action) {
      case _ArticleMenuAction.share:
        _shareArticle(article);
      case _ArticleMenuAction.comments:
        context.push('/comments/${widget.articleId}');
      case _ArticleMenuAction.source:
        await _confirmOpenSource(article);
      case _ArticleMenuAction.muteSource:
        await _muteSource(article);
      case _ArticleMenuAction.trust:
        await TrustCardSheet.show(context, article);
      case _ArticleMenuAction.report:
        await _showReportDialog(article);
    }
  }

  Future<void> _muteSource(ArticleDetail article) async {
    final source = article.sourceName?.trim();
    if (source == null || source.isEmpty) return;
    await ref.read(mutedSourcesProvider.notifier).mute(source);
    if (!mounted) return;
    AppSnackbar.show(
      context,
      message: 'Muted "$source". Stories from this source are hidden.',
      type: AppSnackbarType.success,
    );
  }

  void _shareArticle(ArticleDetail article) {
    final url = ApiConstants.articleShareUrl(article.id);
    Share.share('${article.title}\n\n$url', subject: article.title);
    unawaited(
        ref.read(contentRepositoryProvider).recordArticleShare(article.id));
  }

  Future<void> _showReportDialog(ArticleDetail article) async {
    final l10n = AppLocalizations.of(context)!;
    final reason = await showDialog<String>(
      context: context,
      builder: (ctx) {
        final dl = AppLocalizations.of(ctx)!;
        return AlertDialog(
          title: Text(dl.articleReportDialogTitle),
          content: Text(dl.articleReportDialogContent),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(dl.cancel),
            ),
            TextButton(
              onPressed: () =>
                  Navigator.of(ctx).pop(dl.articleReportOptionIncorrect),
              child: Text(dl.articleReportOptionIncorrect),
            ),
            TextButton(
              onPressed: () =>
                  Navigator.of(ctx).pop(dl.articleReportOptionHarmful),
              child: Text(dl.articleReportOptionHarmful),
            ),
          ],
        );
      },
    );
    if (!mounted || reason == null) return;
    final result = await ref
        .read(contentRepositoryProvider)
        .reportArticle(article.id, reason);
    if (!mounted) return;
    result.fold(
      (failure) => AppSnackbar.error(context, failure.userMessage),
      (_) => AppSnackbar.show(
        context,
        message: l10n.articleReportConfirm(reason),
        type: AppSnackbarType.success,
      ),
    );
  }

  Future<void> _confirmOpenSource(ArticleDetail article) async {
    final uri = _sourceUri(article);
    if (uri == null) return;
    final shouldOpen = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        final dl = AppLocalizations.of(ctx)!;
        return AlertDialog(
          title: Text(dl.articleOpenSourceTitle),
          content: Text(
              '${dl.articleOpenSourceContent(uri.host)}\n\n${uri.toString()}'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(dl.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(dl.articleOpenSourceAction),
            ),
          ],
        );
      },
    );
    if (!mounted || shouldOpen != true) return;
    final opened = await ref.read(articleSourceLauncherProvider)(uri);
    if (!mounted) return;
    if (!opened) {
      AppSnackbar.error(
          context, AppLocalizations.of(context)!.articleSourceLinkError);
    }
  }

  static Uri? _sourceUri(ArticleDetail article) {
    final raw = article.sourceUrl?.trim();
    if (raw == null || raw.isEmpty) return null;
    final uri = Uri.tryParse(raw);
    if (uri == null) return null;
    if (uri.scheme != 'https' && uri.scheme != 'http') return null;
    return uri.host.isEmpty ? null : uri;
  }

  String _errorTitle(FeedIssue? issue) {
    final l10n = AppLocalizations.of(context)!;
    return switch (issue?.kind) {
      FeedIssueKind.offline => l10n.articleNoConnectionTitle,
      FeedIssueKind.server => l10n.articleServerErrorTitle,
      FeedIssueKind.timeout => l10n.articleTimeoutTitle,
      FeedIssueKind.error || null => l10n.articleUnavailableTitle,
    };
  }

  IconData _errorIcon(FeedIssue? issue) {
    return switch (issue?.kind) {
      FeedIssueKind.offline => Icons.wifi_off_rounded,
      FeedIssueKind.server => Icons.cloud_off_outlined,
      FeedIssueKind.timeout => Icons.timer_off_outlined,
      FeedIssueKind.error || null => Icons.article_outlined,
    };
  }

  String _errorMessage(String? message) {
    final trimmed = message?.trim();
    final fallback = AppLocalizations.of(context)!.articleUnavailableMessage;
    if (trimmed == null || trimmed.isEmpty) return fallback;
    if (trimmed.toLowerCase() == 'not found') return fallback;
    return trimmed;
  }
}

class _ArticleReader extends StatelessWidget {
  const _ArticleReader({
    required this.article,
    required this.readingScale,
    required this.isBookmarked,
    required this.isOffline,
    required this.onSave,
    required this.onShare,
    required this.onReport,
    required this.onSourceTap,
  });

  final ArticleDetail article;
  final double readingScale;
  final bool isBookmarked;
  final bool isOffline;
  final VoidCallback onSave;
  final VoidCallback onShare;
  final VoidCallback onReport;
  final VoidCallback? onSourceTap;

  @override
  Widget build(BuildContext context) {
    final paragraphs = _paragraphs(article.content);
    final locale = Localizations.localeOf(context);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.base,
            AppSpacing.base,
            AppSpacing.base,
            AppSpacing.xxxl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _ArticleKicker(article: article),
              const SizedBox(height: AppSpacing.md),
              Text(
                article.title,
                style: AppTextStyles.headlineLarge.copyWith(
                  color: AppColors.onSurfaceOf(context),
                  fontWeight: FontWeight.w800,
                  height: locale.languageCode == 'te' ? 1.28 : 1.18,
                ),
              ),
              if (_hasText(article.excerpt)) ...[
                const SizedBox(height: AppSpacing.md),
                Text(
                  article.excerpt!.trim(),
                  style: _deckStyle(context, locale),
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              _MetadataBlock(article: article),
              const SizedBox(height: AppSpacing.lg),
              _HeroMedia(article: article),
              if (_validHttpUri(article.audioUrl) != null) ...[
                const SizedBox(height: AppSpacing.lg),
                _AudioPlayer(url: article.audioUrl!.trim()),
              ],
              const SizedBox(height: AppSpacing.xl),
              _InlineActions(
                isBookmarked: isBookmarked,
                hasSource: onSourceTap != null,
                onSave: onSave,
                onShare: onShare,
                onReport: onReport,
                onSourceTap: onSourceTap,
              ),
              const SizedBox(height: AppSpacing.xl),
              if (_hasText(article.aiSummary)) ...[
                AiSummaryCard(summary: article.aiSummary!.trim()),
                const SizedBox(height: AppSpacing.xl),
              ],
              if (_validHttpUri(article.videoUrl) != null) ...[
                AppVideoPlayer(videoUrl: article.videoUrl!.trim()),
                const SizedBox(height: AppSpacing.xl),
              ],
              if (paragraphs.isEmpty)
                const _MissingBodyNotice()
              else
                _ArticleBody(
                  paragraphs: paragraphs,
                  locale: locale,
                  readingScale: readingScale,
                ),
              if (article.localImpacts != null &&
                  article.localImpacts!.any((i) => !i.isExpired)) ...[
                const SizedBox(height: AppSpacing.xl),
                LocalImpactSection(
                  impacts: article.localImpacts!,
                  isOffline: isOffline,
                ),
              ],
              if (article.corrections?.isNotEmpty ?? false) ...[
                const SizedBox(height: AppSpacing.xl),
                _CorrectionsCard(corrections: article.corrections!),
              ],
            ],
          ),
        ),
      ),
    );
  }

  TextStyle _deckStyle(BuildContext context, Locale locale) {
    return AppTextStyles.bodyLarge.copyWith(
      color: AppColors.onSurfaceSecondaryOf(context),
      height: locale.languageCode == 'te' ? 1.55 : 1.45,
      fontWeight: FontWeight.w500,
    );
  }
}

class _ArticleBody extends StatelessWidget {
  const _ArticleBody({
    required this.paragraphs,
    required this.locale,
    required this.readingScale,
  });

  final List<String> paragraphs;
  final Locale locale;
  final double readingScale;

  @override
  Widget build(BuildContext context) {
    final baseSize = locale.languageCode == 'te' ? 19.0 : 18.0;
    final style = AppTextStyles.bodyMedium.copyWith(
      color: AppColors.onSurfaceOf(context),
      fontSize: baseSize * readingScale,
      height: locale.languageCode == 'te' ? 1.72 : 1.62,
      fontWeight: FontWeight.w400,
    );

    return Semantics(
      label: 'Article body',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final paragraph in paragraphs)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.lg),
              child: Text(
                paragraph,
                style: style,
                softWrap: true,
              ),
            ),
        ],
      ),
    );
  }
}

class _HeroMedia extends StatelessWidget {
  const _HeroMedia({required this.article});

  final ArticleDetail article;

  @override
  Widget build(BuildContext context) {
    final imageUri = _validHttpUri(article.imageUrl);
    final caption = article.imageCaption?.trim();
    final alt = article.imageAltText?.trim();
    if (imageUri == null) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          image: true,
          label: _hasText(alt) ? alt! : 'Article image',
          child: ClipRRect(
            borderRadius: AppRadius.card,
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: Image.network(
                imageUri.toString(),
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    const _MediaUnavailable(),
              ),
            ),
          ),
        ),
        if (_hasText(caption)) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            caption!,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.onSurfaceSecondaryOf(context),
              height: 1.35,
            ),
          ),
        ],
      ],
    );
  }
}

class _MediaUnavailable extends StatelessWidget {
  const _MediaUnavailable();

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.semanticOf(context);
    return ColoredBox(
      color: colors.surfaceSubtle,
      child: Center(
        child: Icon(
          Icons.broken_image_outlined,
          size: 40,
          color: colors.textMuted,
        ),
      ),
    );
  }
}

class _ArticleKicker extends StatelessWidget {
  const _ArticleKicker({required this.article});

  final ArticleDetail article;

  @override
  Widget build(BuildContext context) {
    final chips = <Widget>[
      if (_hasText(article.categoryName))
        _MetaPill(icon: Icons.topic_outlined, label: article.categoryName),
      if (article.isBreaking)
        const _MetaPill(icon: Icons.bolt_rounded, label: 'Breaking'),
    ];
    if (chips.isEmpty) return const SizedBox.shrink();
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: chips,
    );
  }
}

class _MetadataBlock extends StatelessWidget {
  const _MetadataBlock({required this.article});

  final ArticleDetail article;

  @override
  Widget build(BuildContext context) {
    final rows = <_MetadataItem>[
      if (_hasText(article.sourceName))
        _MetadataItem('Source', article.sourceName!.trim()),
      if (_hasText(article.authorName))
        _MetadataItem('Author', article.authorName!.trim()),
      if (_hasText(article.regionName))
        _MetadataItem('Location', article.regionName!.trim()),
      if (article.publishedAt != null)
        _MetadataItem('Published', _formatDate(article.publishedAt!)),
      if (article.updatedAt != null)
        _MetadataItem('Updated', _formatDate(article.updatedAt!)),
    ];
    if (rows.isEmpty) return const SizedBox.shrink();

    final trust = article.trustData;
    return Semantics(
      label: rows.map((row) => '${row.label}: ${row.value}').join(', '),
      child: ExcludeSemantics(
        child: Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.sm,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (final row in rows)
              if (row.label == 'Source' && trust != null)
                _SourceLineWithTrust(
                  value: row.value,
                  state: trust.verificationState,
                  onTrustTap: () => TrustCardSheet.show(context, article),
                )
              else
                _MetaLine(label: row.label, value: row.value),
          ],
        ),
      ),
    );
  }
}

/// The "Source" metadata line with a tappable trust indicator. Tapping the
/// indicator (or the whole line) opens the Trust Card.
class _SourceLineWithTrust extends StatelessWidget {
  const _SourceLineWithTrust({
    required this.value,
    required this.state,
    required this.onTrustTap,
  });

  final String value;
  final VerificationState state;
  final VoidCallback onTrustTap;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 160, maxWidth: 340),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: GestureDetector(
              onTap: onTrustTap,
              child: RichText(
                text: TextSpan(
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.onSurfaceSecondaryOf(context),
                    height: 1.35,
                  ),
                  children: [
                    const TextSpan(
                      text: 'Source: ',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                    TextSpan(text: value),
                  ],
                ),
              ),
            ),
          ),
          TrustIndicator(state: state, onTap: onTrustTap),
        ],
      ),
    );
  }
}

class _MetaLine extends StatelessWidget {
  const _MetaLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 160, maxWidth: 340),
      child: RichText(
        text: TextSpan(
          style: AppTextStyles.bodySmall.copyWith(
            color: AppColors.onSurfaceSecondaryOf(context),
            height: 1.35,
          ),
          children: [
            TextSpan(
              text: '$label: ',
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }
}

class _InlineActions extends StatelessWidget {
  const _InlineActions({
    required this.isBookmarked,
    required this.hasSource,
    required this.onSave,
    required this.onShare,
    required this.onReport,
    required this.onSourceTap,
  });

  final bool isBookmarked;
  final bool hasSource;
  final VoidCallback onSave;
  final VoidCallback onShare;
  final VoidCallback onReport;
  final VoidCallback? onSourceTap;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        _ReaderActionButton(
          icon: isBookmarked ? AppIcons.bookmarkFilled : AppIcons.bookmark,
          label: isBookmarked ? 'Saved' : 'Save',
          onPressed: onSave,
        ),
        _ReaderActionButton(
          icon: AppIcons.share,
          label: 'Share',
          onPressed: onShare,
        ),
        if (hasSource)
          _ReaderActionButton(
            icon: Icons.open_in_new_rounded,
            label: 'Source link',
            onPressed: onSourceTap,
          ),
        _ReaderActionButton(
          icon: Icons.flag_outlined,
          label: 'Report',
          onPressed: onReport,
        ),
      ],
    );
  }
}

class _ReaderActionButton extends StatelessWidget {
  const _ReaderActionButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        visualDensity: VisualDensity.compact,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
      ),
    );
  }
}

class _TextSizeMenu extends StatelessWidget {
  const _TextSizeMenu({
    required this.scale,
    required this.onSelected,
  });

  final double scale;
  final ValueChanged<double> onSelected;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<double>(
      tooltip: 'Reading text size',
      icon: const Icon(Icons.text_fields_rounded),
      initialValue: scale,
      onSelected: onSelected,
      itemBuilder: (context) => const [
        PopupMenuItem(value: 0.9, child: Text('Text size: Small')),
        PopupMenuItem(value: 1.0, child: Text('Text size: Default')),
        PopupMenuItem(value: 1.12, child: Text('Text size: Large')),
        PopupMenuItem(value: 1.25, child: Text('Text size: Extra large')),
      ],
    );
  }
}

class _ReaderAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _ReaderAppBar({
    required this.onClose,
    this.actions = const [],
  });

  final VoidCallback onClose;
  final List<Widget> actions;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.surfaceOf(context),
      foregroundColor: AppColors.onSurfaceOf(context),
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 1,
      leading: IconButton(
        icon: const Icon(AppIcons.back),
        tooltip: 'Close story',
        onPressed: onClose,
      ),
      actions: actions,
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20),
        const SizedBox(width: AppSpacing.md),
        Flexible(child: Text(label)),
      ],
    );
  }
}

class _MetaPill extends StatelessWidget {
  const _MetaPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.semanticOf(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: colors.surfaceSubtle,
        borderRadius: AppRadius.chip,
        border: Border.all(color: colors.divider),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: colors.textSecondary),
          const SizedBox(width: AppSpacing.xs),
          Text(
            label,
            style: AppTextStyles.caption.copyWith(
              color: colors.textSecondary,
              fontWeight: FontWeight.w800,
            ),
            softWrap: true,
          ),
        ],
      ),
    );
  }
}

class _MissingBodyNotice extends StatelessWidget {
  const _MissingBodyNotice();

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.semanticOf(context);
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: AppSpacing.cardPadding,
        decoration: BoxDecoration(
          color: colors.surfaceSubtle,
          borderRadius: AppRadius.card,
          border: Border.all(color: colors.divider),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.article_outlined, color: colors.textMuted),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                'Story text is unavailable for this article.',
                style: AppTextStyles.bodyMedium.copyWith(height: 1.35),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ApiUnavailableBanner extends StatelessWidget {
  const _ApiUnavailableBanner({required this.issue});

  final FeedIssue issue;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      label: '${issue.label}. Showing saved or offline story content.',
      child: Material(
        color: AppColors.warningLight,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.base,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            children: [
              const Icon(
                Icons.cloud_off_outlined,
                size: 18,
                color: AppColors.warningDark,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  '${issue.label} - showing saved or offline story content',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.warningDark,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AudioPlayer extends ConsumerWidget {
  const _AudioPlayer({required this.url});

  final String url;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = AppColors.semanticOf(context);
    return Container(
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        color: colors.surfaceSubtle,
        borderRadius: AppRadius.card,
        border: Border.all(color: colors.divider),
      ),
      child: Row(
        children: [
          Icon(Icons.headphones_rounded, color: colors.primary),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              'Listen to this story',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.onSurfaceOf(context),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          OutlinedButton.icon(
            onPressed: () => _play(context, ref),
            icon: const Icon(Icons.play_arrow_rounded, size: 20),
            label: const Text('Play'),
            style: OutlinedButton.styleFrom(
              visualDensity: VisualDensity.compact,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _play(BuildContext context, WidgetRef ref) async {
    final uri = _validHttpUri(url);
    if (uri == null) return;
    final opened = await ref.read(articleSourceLauncherProvider)(uri);
    if (!context.mounted || opened) return;
    AppSnackbar.error(context, 'Could not play audio for this story.');
  }
}

class _CorrectionsCard extends StatelessWidget {
  const _CorrectionsCard({required this.corrections});

  final List<ArticleCorrection> corrections;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        color: AppColors.warningLight,
        borderRadius: AppRadius.card,
        border: Border.all(color: AppColors.warning),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.edit_note_rounded,
                  size: 20, color: AppColors.warningDark),
              const SizedBox(width: AppSpacing.sm),
              Text(
                'Corrections',
                style: AppTextStyles.titleMedium.copyWith(
                  color: AppColors.warningDark,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          for (final correction in corrections) ...[
            Text(
              correction.correctionText,
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.onSurfaceOf(context),
                height: 1.4,
              ),
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              _formatDate(correction.correctedAt),
              style: AppTextStyles.caption.copyWith(
                color: AppColors.onSurfaceMutedOf(context),
              ),
            ),
            if (correction != corrections.last)
              const SizedBox(height: AppSpacing.md),
          ],
        ],
      ),
    );
  }
}

class _RelatedStories extends ConsumerWidget {
  const _RelatedStories({required this.articleId});

  final String articleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final related = ref.watch(relatedArticlesProvider(articleId));
    return related.maybeWhen(
      data: (articles) {
        if (articles.isEmpty) return const SizedBox.shrink();
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.base,
                0,
                AppSpacing.base,
                AppSpacing.xxxl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Related stories',
                    style: AppTextStyles.sectionHeadline.copyWith(
                      color: AppColors.onSurfaceOf(context),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  for (final article in articles)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: _RelatedStoryTile(article: article),
                    ),
                ],
              ),
            ),
          ),
        );
      },
      orElse: () => const SizedBox.shrink(),
    );
  }
}

class _RelatedStoryTile extends StatelessWidget {
  const _RelatedStoryTile({required this.article});

  final ArticlePreview article;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.semanticOf(context);
    final imageUri = _validHttpUri(article.imageUrl);
    return Material(
      color: colors.surfaceSubtle,
      borderRadius: AppRadius.card,
      child: InkWell(
        borderRadius: AppRadius.card,
        onTap: () => context.push('/article/${article.id}'),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (imageUri != null) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  child: SizedBox(
                    width: 72,
                    height: 72,
                    child: Image.network(
                      imageUri.toString(),
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const _MediaUnavailable(),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_hasText(article.categoryName))
                      Text(
                        article.categoryName,
                        style: AppTextStyles.caption.copyWith(
                          color: colors.textSecondary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      article.title,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.onSurfaceOf(context),
                        fontWeight: FontWeight.w700,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _ArticleMenuAction { share, comments, source, muteSource, trust, report }

class _MetadataItem {
  const _MetadataItem(this.label, this.value);

  final String label;
  final String value;
}

List<String> _paragraphs(String rawContent) {
  final normalized = rawContent
      .replaceAll('\r\n', '\n')
      .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
      .replaceAll(RegExp(r'</p>', caseSensitive: false), '\n\n')
      .replaceAll(RegExp(r'<[^>]+>'), '')
      .trim();
  if (normalized.isEmpty) return const [];
  return normalized
      .split(RegExp(r'\n\s*\n'))
      .map((paragraph) => paragraph.replaceAll(RegExp(r'\s+'), ' ').trim())
      .where((paragraph) => paragraph.isNotEmpty)
      .toList();
}

String _formatDate(DateTime date) {
  return DateFormat('MMM d, y, h:mm a').format(date.toLocal());
}

bool _hasText(String? value) => value != null && value.trim().isNotEmpty;

Uri? _validHttpUri(String? raw) {
  final value = raw?.trim();
  if (value == null || value.isEmpty) return null;
  final uri = Uri.tryParse(value);
  if (uri == null || uri.host.isEmpty) return null;
  return (uri.scheme == 'https' || uri.scheme == 'http') ? uri : null;
}
