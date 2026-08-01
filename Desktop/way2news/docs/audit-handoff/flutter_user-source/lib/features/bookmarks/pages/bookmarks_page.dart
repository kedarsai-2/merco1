import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/features/content/presentation/providers/content_providers.dart';
import '../../../shared/models/article_preview.dart';

class BookmarksPage extends ConsumerStatefulWidget {
  const BookmarksPage({super.key});

  @override
  ConsumerState<BookmarksPage> createState() => _BookmarksPageState();
}

class _BookmarksPageState extends ConsumerState<BookmarksPage> {
  List<ArticlePreview> _bookmarks = [];
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadBookmarks();
  }

  Future<void> _loadBookmarks() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final result =
        await ref.read(bookmarksRepositoryProvider).getBookmarkedArticles();
    if (!mounted) return;
    result.fold(
      (failure) => setState(() {
        _isLoading = false;
        _error = 'Could not load saved stories. Try again.';
      }),
      (articles) => setState(() {
        _bookmarks = articles;
        _isLoading = false;
      }),
    );
  }

  Future<void> _toggleBookmark(String articleId) async {
    try {
      final notifier = ref.read(bookmarkedIdsProvider.notifier);
      await notifier.toggle(articleId);
      // HIGH FIX: notifier.toggle() already updates both the in-memory set and SQLite.
      // Re-reading from DB here causes a visible loading flash for every toggle.
      // Update the local list optimistically instead.
      setState(() {
        final idx = _bookmarks.indexWhere((a) => a.id == articleId);
        if (idx >= 0) {
          _bookmarks.removeAt(idx);
        }
      });
    } catch (e) {
      if (mounted) {
        AppSnackbar.error(
          context,
          'Could not update the saved story. Try again.',
        );
      }
    }
  }

  void _handleArticleTap(ArticlePreview article) {
    context.push('/article/${Uri.encodeComponent(article.id)}');
  }

  Future<void> _removeWithUndo(ArticlePreview article) async {
    final index = _bookmarks.indexWhere((item) => item.id == article.id);
    await _toggleBookmark(article.id);
    if (!mounted || index < 0) return;
    AppSnackbar.show(
      context,
      message: 'Removed from Saved',
      actionLabel: 'Undo',
      onAction: () async {
        await ref.read(bookmarkedIdsProvider.notifier).toggle(article.id);
        if (mounted) {
          setState(() {
            final insertAt = index.clamp(0, _bookmarks.length);
            _bookmarks.insert(insertAt, article);
          });
        }
      },
    );
  }

  Future<void> _confirmClearAll() async {
    final confirmed = await AppDialog.confirm(
      context: context,
      title: 'Clear all saved stories?',
      message: 'This will remove every saved story from this device.',
      confirmLabel: 'Clear all',
      destructive: true,
    );
    if (confirmed != true) return;
    await ref.read(bookmarkedIdsProvider.notifier).clearAll();
    if (mounted) setState(() => _bookmarks.clear());
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<Set<String>>(bookmarkedIdsProvider, (_, __) {
      _loadBookmarks();
    });
    return Scaffold(
      backgroundColor: AppColors.surfaceOf(context),
      appBar: AppBar(
        backgroundColor: AppColors.surfaceOf(context),
        foregroundColor: AppColors.onSurfaceOf(context),
        surfaceTintColor: AppColors.brandBlue.withValues(alpha: 0.1),
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
        title: Text(
          'Saved Stories',
          style: AppTextStyles.sectionHeadline.copyWith(
            color: AppColors.onSurfaceOf(context),
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          if (_bookmarks.isNotEmpty)
            IconButton(
              onPressed: _confirmClearAll,
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Clear all',
            ),
        ],
      ),
      body: _buildContent(context),
    );
  }

  Widget _buildContent(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 48,
              color: AppColors.error,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              _error!,
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.onSurfaceSecondaryOf(context),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton.primary(
              label: 'Retry',
              expand: false,
              onPressed: _loadBookmarks,
            ),
          ],
        ),
      );
    }

    if (_bookmarks.isEmpty) {
      return Center(
        child: Padding(
          padding: AppSpacing.pagePadding,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.bookmark_border,
                size: 64,
                color: AppColors.onSurfaceMutedOf(context),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'No saved stories',
                style: AppTextStyles.sectionHeadline.copyWith(
                  color: AppColors.onSurfaceOf(context),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Bookmark articles to find them here later.',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.onSurfaceSecondaryOf(context),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xl),
              AppButton.primary(
                label: 'Browse News',
                expand: false,
                onPressed: () => context.go('/home'),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.base,
            vertical: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: AppColors.dividerOf(context),
                width: 0.5,
              ),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${_bookmarks.length} saved ${_bookmarks.length == 1 ? 'article' : 'articles'}',
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.onSurfaceMutedOf(context),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _loadBookmarks,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
              itemCount: _bookmarks.length,
              separatorBuilder: (_, __) => Divider(
                height: 1,
                color: AppColors.dividerOf(context),
              ),
              itemBuilder: (context, index) {
                final article = _bookmarks[index];
                return _BookmarkCard(
                  // L7: stable key on ListView children so item
                  // rebuilds and reorder animations preserve state
                  // when individual bookmarks are added or removed.
                  key: ValueKey(article.id),
                  article: article,
                  onTap: () => _handleArticleTap(article),
                  onDelete: () => _removeWithUndo(article),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _BookmarkCard extends StatelessWidget {
  const _BookmarkCard({
    super.key,
    required this.article,
    required this.onTap,
    required this.onDelete,
  });

  final ArticlePreview article;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final categoryColor = AppColors.categoryColor(article.categorySlug);

    return Card(
      elevation: 0,
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.base,
        vertical: AppSpacing.sm,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.card,
        side: BorderSide(
          color: AppColors.dividerOf(context),
          width: 0.5,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.card,
        child: Padding(
          padding: AppSpacing.cardPadding,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: AppSpacing.xxs,
                          ),
                          decoration: BoxDecoration(
                            color: categoryColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(AppRadius.xs),
                          ),
                          child: Text(
                            article.categoryName,
                            style: AppTextStyles.caption.copyWith(
                              color: categoryColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            article.locationName ?? '',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.onSurfaceMutedOf(context),
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      article.title,
                      style: AppTextStyles.feedHeadline.copyWith(
                        color: AppColors.onSurfaceOf(context),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      article.excerpt ?? '',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.onSurfaceSecondaryOf(context),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Column(
                children: [
                  IconButton(
                    onPressed: onDelete,
                    tooltip: 'Remove from Saved',
                    icon: Icon(
                      Icons.delete_outline,
                      color: AppColors.error,
                      size: 20,
                    ),
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.error.withValues(alpha: 0.1),
                      minimumSize: const Size(44, 44),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
