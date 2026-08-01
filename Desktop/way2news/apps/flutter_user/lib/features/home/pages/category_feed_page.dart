import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/features/content/presentation/providers/content_providers.dart';
import '../../../core/error/failure_user_message.dart';
import '../../../shared/widgets/widgets.dart';

class CategoryFeedPage extends ConsumerStatefulWidget {
  const CategoryFeedPage({
    super.key,
    required this.categoryId,
    required this.categoryName,
  });

  final String categoryId;
  final String categoryName;

  @override
  ConsumerState<CategoryFeedPage> createState() => _CategoryFeedPageState();
}

class _CategoryFeedPageState extends ConsumerState<CategoryFeedPage> {
  List<ArticlePreview> _articles = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final slug = _slugFromName(widget.categoryName);
    final result = await ref.read(contentRepositoryProvider).getFeed(
          categorySlug: slug,
        );
    if (!mounted) return;
    result.fold(
      (f) => setState(() {
        _loading = false;
        _error = f.userMessage;
      }),
      (articles) {
        final bookmarks = ref.read(bookmarkedIdsProvider);
        setState(() {
          _loading = false;
          _articles = articles
              .map((a) => a.copyWith(isBookmarked: bookmarks.contains(a.id)))
              .toList();
        });
      },
    );
  }

  String _slugFromName(String name) {
    // Lowercase, collapse non-alphanumeric runs into a single hyphen, trim.
    // "Breaking News" -> "breaking-news"; "Sports / Cricket" -> "sports-cricket".
    final lower = name.toLowerCase().trim();
    final hyphenated = lower.replaceAll(RegExp(r'[^a-z0-9]+'), '-');
    return hyphenated.replaceAll(RegExp(r'(^-+)|(-+$)'), '');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
            widget.categoryName.isEmpty ? 'Category' : widget.categoryName),
      ),
      body: _loading
          ? const AppLoadingView(showSkeleton: true)
          : _error != null
              ? AppErrorView(message: _error!, onRetry: _load)
              : _articles.isEmpty
                  ? AppEmptyStates.feed(onRefresh: _load)
                  : AppRefreshIndicator(
                      onRefresh: _load,
                      child: ListView.builder(
                        padding: AppSpacing.pagePadding,
                        itemCount: _articles.length,
                        itemBuilder: (context, index) {
                          final article = _articles[index];
                          return NewsCard(
                            article: article,
                            onTap: () => context.go(
                              '/home?articleId=${article.id}',
                            ),
                            onBookmarkToggle: (_) => ref
                                .read(bookmarkedIdsProvider.notifier)
                                .toggle(article.id, preview: article),
                          );
                        },
                      ),
                    ),
    );
  }
}
