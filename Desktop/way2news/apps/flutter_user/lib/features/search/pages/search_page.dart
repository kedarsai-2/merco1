import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/database/database_service.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/features/content/domain/entities/content_entities.dart';
import '../../../core/features/content/presentation/providers/content_providers.dart';
import '../../../core/storage/storage_providers.dart';
import '../../../shared/models/article_preview.dart';
import '../../../shared/widgets/navigation/app_shell.dart';
import '../widgets/search_results_section.dart';

const bool _trendingTopicsConfigured =
    bool.fromEnvironment('TRENDING_TOPICS_ENABLED');

class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key});

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;
  late final ScrollController _resultsController;
  Future<List<String>>? _recentSearches;

  @override
  void initState() {
    super.initState();
    final state = ref.read(searchProvider);
    _controller = TextEditingController(text: state.query);
    _focusNode = FocusNode()..addListener(_onFocusChanged);
    _resultsController = ScrollController(
      initialScrollOffset: state.savedScrollOffset,
    )..addListener(_saveResultPosition);
    _recentSearches = _loadRecentSearches();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(searchProvider.notifier).loadDiscovery();
      }
    });
  }

  @override
  void dispose() {
    _resultsController.removeListener(_saveResultPosition);
    _resultsController.dispose();
    _focusNode.removeListener(_onFocusChanged);
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _onFocusChanged() {
    if (_focusNode.hasFocus) {
      ref.read(searchProvider.notifier).focusInput();
    }
    setState(() {});
  }

  void _saveResultPosition() {
    if (_resultsController.hasClients) {
      ref.read(searchProvider.notifier).saveScrollOffset(
            _resultsController.offset,
          );
    }
  }

  Future<List<String>> _loadRecentSearches() {
    return ref.read(databaseServiceProvider).getSearchHistory(limit: 8);
  }

  Future<void> _refreshRecentSearches() async {
    setState(() {
      _recentSearches = _loadRecentSearches();
    });
  }

  void _onChanged(String value) {
    ref.read(searchProvider.notifier).updateQuery(value);
  }

  Future<void> _submit(String query) async {
    final q = query.trim();
    if (q.isEmpty) return;
    FocusScope.of(context).unfocus();
    _controller.text = q;
    _controller.selection = TextSelection.collapsed(offset: q.length);
    await ref.read(searchProvider.notifier).search(q);
    final count = ref.read(searchProvider).results.length;
    await ref.read(databaseServiceProvider).addSearchHistory(q, count);
    await _refreshRecentSearches();
    if (_resultsController.hasClients) {
      _resultsController.jumpTo(0);
    }
  }

  void _clearQuery() {
    _controller.clear();
    ref.read(searchProvider.notifier).clear();
    FocusScope.of(context).requestFocus(_focusNode);
  }

  Future<void> _removeRecent(String query) async {
    await ref.read(databaseServiceProvider).removeSearchHistory(query);
    await _refreshRecentSearches();
  }

  Future<void> _clearRecentSearches() async {
    await ref.read(databaseServiceProvider).clearSearchHistory();
    await _refreshRecentSearches();
  }

  @override
  Widget build(BuildContext context) {
    final search = ref.watch(searchProvider);
    final prefs = ref.watch(preferencesStorageProvider);

    return Scaffold(
      appBar: const AppShellAppBar(title: 'Search'),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: AppSpacing.pagePadding.copyWith(bottom: AppSpacing.sm),
              child: AppTextField(
                controller: _controller,
                label: 'Search news',
                hint: 'Search topics, districts, or headlines',
                semanticLabel: 'Search news input',
                prefixIcon: AppIcons.search,
                suffixIcon: _controller.text.trim().isEmpty
                    ? null
                    : Icons.clear_rounded,
                onSuffixTap: _clearQuery,
                textInputAction: TextInputAction.search,
                keyboardType: TextInputType.text,
                autocorrect: true,
                onChanged: _onChanged,
                onSubmitted: _submit,
                helperText: _helperText(search.viewState),
              ),
            ),
            Expanded(
              child: _SearchContent(
                state: search,
                recentSearches: _recentSearches,
                district: prefs.district,
                resultsController: _resultsController,
                onSubmit: _submit,
                onRetry: () => _submit(search.query),
                onRemoveRecent: _removeRecent,
                onClearRecent: _clearRecentSearches,
                onArticleTap: (article) {
                  FocusScope.of(context).unfocus();
                  context.push('/article/${Uri.encodeComponent(article.id)}');
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _helperText(SearchViewState state) {
    return switch (state) {
      SearchViewState.focusedInput => 'Type in English, Telugu, or both.',
      SearchViewState.typingDebouncing => 'Searching as you type...',
      SearchViewState.loading => 'Loading matching stories...',
      SearchViewState.results => 'Results update from the search API.',
      SearchViewState.noResults =>
        'Try a broader topic, district, or spelling.',
      SearchViewState.offline => 'Search needs a connection.',
      SearchViewState.error => 'Search is unavailable. Try again.',
      SearchViewState.initialDiscovery =>
        'Find news by topic, category, or district.',
    };
  }
}

class _SearchContent extends StatelessWidget {
  const _SearchContent({
    required this.state,
    required this.recentSearches,
    required this.district,
    required this.resultsController,
    required this.onSubmit,
    required this.onRetry,
    required this.onRemoveRecent,
    required this.onClearRecent,
    required this.onArticleTap,
  });

  final SearchState state;
  final Future<List<String>>? recentSearches;
  final String? district;
  final ScrollController resultsController;
  final ValueChanged<String> onSubmit;
  final VoidCallback onRetry;
  final Future<void> Function(String) onRemoveRecent;
  final Future<void> Function() onClearRecent;
  final ValueChanged<ArticlePreview> onArticleTap;

  @override
  Widget build(BuildContext context) {
    return switch (state.viewState) {
      SearchViewState.initialDiscovery => _DiscoveryView(
          recentSearches: recentSearches,
          categories: state.categories,
          district: district,
          onSubmit: onSubmit,
          onRemoveRecent: onRemoveRecent,
          onClearRecent: onClearRecent,
        ),
      SearchViewState.focusedInput => _FocusedInputView(
          recentSearches: recentSearches,
          suggestions: state.suggestions,
          categories: state.categories,
          district: district,
          query: state.query,
          onSubmit: onSubmit,
          onRemoveRecent: onRemoveRecent,
          onClearRecent: onClearRecent,
        ),
      SearchViewState.typingDebouncing => _TypingView(
          query: state.query,
          suggestions: state.suggestions,
          categories: state.categories,
          district: district,
          onSubmit: onSubmit,
        ),
      SearchViewState.loading => SearchResultsSection(
          articles: state.results,
          query: state.query,
          viewState: state.viewState,
          isLoading: true,
          onRetry: onRetry,
          onTap: onArticleTap,
          controller: resultsController,
        ),
      SearchViewState.results ||
      SearchViewState.noResults ||
      SearchViewState.offline ||
      SearchViewState.error =>
        SearchResultsSection(
          articles: state.results,
          query: state.query,
          viewState: state.viewState,
          error: state.error,
          isLoading: state.isSearching,
          onRetry: onRetry,
          onTap: onArticleTap,
          controller: resultsController,
        ),
    };
  }
}

class _DiscoveryView extends StatelessWidget {
  const _DiscoveryView({
    required this.recentSearches,
    required this.categories,
    required this.district,
    required this.onSubmit,
    required this.onRemoveRecent,
    required this.onClearRecent,
  });

  final Future<List<String>>? recentSearches;
  final List<CategoryItem> categories;
  final String? district;
  final ValueChanged<String> onSubmit;
  final Future<void> Function(String) onRemoveRecent;
  final Future<void> Function() onClearRecent;

  @override
  Widget build(BuildContext context) {
    return ListView(
      key: const PageStorageKey('search-discovery'),
      padding: AppSpacing.pagePadding,
      children: [
        _RecentSearches(
          searches: recentSearches,
          onSubmit: onSubmit,
          onRemove: onRemoveRecent,
          onClear: onClearRecent,
        ),
        const SizedBox(height: AppSpacing.xl),
        _SuggestionSection(
          title: 'Categories',
          emptyMessage: 'Categories are unavailable right now.',
          children: [
            for (final category in categories)
              _SuggestionChip(
                label: category.name,
                icon: Icons.topic_outlined,
                onTap: () => onSubmit(category.name),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        _DistrictSuggestions(district: district, onSubmit: onSubmit),
        const SizedBox(height: AppSpacing.xl),
        const _TrendingTopicsNotice(),
      ],
    );
  }
}

class _FocusedInputView extends StatelessWidget {
  const _FocusedInputView({
    required this.recentSearches,
    required this.suggestions,
    required this.categories,
    required this.district,
    required this.query,
    required this.onSubmit,
    required this.onRemoveRecent,
    required this.onClearRecent,
  });

  final Future<List<String>>? recentSearches;
  final List<String> suggestions;
  final List<CategoryItem> categories;
  final String? district;
  final String query;
  final ValueChanged<String> onSubmit;
  final Future<void> Function(String) onRemoveRecent;
  final Future<void> Function() onClearRecent;

  @override
  Widget build(BuildContext context) {
    return ListView(
      key: const PageStorageKey('search-focused'),
      padding: AppSpacing.pagePadding,
      children: [
        if (query.trim().isNotEmpty)
          _LiveSuggestions(
            suggestions: suggestions,
            categories: categories,
            district: district,
            query: query,
            onSubmit: onSubmit,
          )
        else ...[
          _RecentSearches(
            searches: recentSearches,
            onSubmit: onSubmit,
            onRemove: onRemoveRecent,
            onClear: onClearRecent,
          ),
          const SizedBox(height: AppSpacing.xl),
          _DistrictSuggestions(district: district, onSubmit: onSubmit),
        ],
      ],
    );
  }
}

class _TypingView extends StatelessWidget {
  const _TypingView({
    required this.query,
    required this.suggestions,
    required this.categories,
    required this.district,
    required this.onSubmit,
  });

  final String query;
  final List<String> suggestions;
  final List<CategoryItem> categories;
  final String? district;
  final ValueChanged<String> onSubmit;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: AppSpacing.pagePadding,
      children: [
        Semantics(
          liveRegion: true,
          child: Text(
            'Searching for "$query"...',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.onSurfaceSecondaryOf(context),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        _LiveSuggestions(
          suggestions: suggestions,
          categories: categories,
          district: district,
          query: query,
          onSubmit: onSubmit,
        ),
      ],
    );
  }
}

class _LiveSuggestions extends StatelessWidget {
  const _LiveSuggestions({
    required this.suggestions,
    required this.categories,
    required this.district,
    required this.query,
    required this.onSubmit,
  });

  final List<String> suggestions;
  final List<CategoryItem> categories;
  final String? district;
  final String query;
  final ValueChanged<String> onSubmit;

  @override
  Widget build(BuildContext context) {
    final lower = query.toLowerCase();
    final matchingCategories = categories
        .where((category) => category.name.toLowerCase().contains(lower))
        .toList();
    final districtValue = district?.trim();
    final showDistrict = districtValue != null &&
        districtValue.isNotEmpty &&
        districtValue.toLowerCase().contains(lower);

    return _SuggestionSection(
      title: 'Suggestions',
      emptyMessage: 'Press Search to look for "$query".',
      children: [
        for (final suggestion in suggestions)
          _SuggestionTile(
            label: suggestion,
            icon: Icons.search_rounded,
            onTap: () => onSubmit(suggestion),
          ),
        for (final category in matchingCategories)
          _SuggestionTile(
            label: category.name,
            icon: Icons.topic_outlined,
            onTap: () => onSubmit(category.name),
          ),
        if (showDistrict)
          _SuggestionTile(
            label: districtValue,
            icon: Icons.place_outlined,
            onTap: () => onSubmit(districtValue),
          ),
      ],
    );
  }
}

class _RecentSearches extends StatelessWidget {
  const _RecentSearches({
    required this.searches,
    required this.onSubmit,
    required this.onRemove,
    required this.onClear,
  });

  final Future<List<String>>? searches;
  final ValueChanged<String> onSubmit;
  final Future<void> Function(String) onRemove;
  final Future<void> Function() onClear;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<String>>(
      future: searches,
      builder: (context, snapshot) {
        final items = snapshot.data ?? const <String>[];
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox.shrink();
        }
        if (items.isEmpty) {
          return _Section(
            title: 'Recent searches',
            child: Text(
              'Your searches will appear here after you use Search.',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.onSurfaceSecondaryOf(context),
              ),
            ),
          );
        }
        return _Section(
          title: 'Recent searches',
          trailing: TextButton(
            onPressed: () async {
              await onClear();
            },
            child: const Text('Clear all'),
          ),
          child: Column(
            children: [
              for (final query in items)
                _RecentSearchRow(
                  query: query,
                  onTap: () => onSubmit(query),
                  onRemove: () async {
                    await onRemove(query);
                  },
                ),
            ],
          ),
        );
      },
    );
  }
}

class _RecentSearchRow extends StatelessWidget {
  const _RecentSearchRow({
    required this.query,
    required this.onTap,
    required this.onRemove,
  });

  final String query;
  final VoidCallback onTap;
  final Future<void> Function() onRemove;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Recent search $query',
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: const Icon(Icons.history_rounded),
        title: Text(query, maxLines: 2, overflow: TextOverflow.ellipsis),
        onTap: onTap,
        trailing: IconButton(
          tooltip: 'Remove recent search',
          icon: const Icon(Icons.close_rounded),
          onPressed: onRemove,
        ),
      ),
    );
  }
}

class _DistrictSuggestions extends StatelessWidget {
  const _DistrictSuggestions({required this.district, required this.onSubmit});

  final String? district;
  final ValueChanged<String> onSubmit;

  @override
  Widget build(BuildContext context) {
    final value = district?.trim();
    return _SuggestionSection(
      title: 'District',
      emptyMessage:
          'Choose a district in onboarding or profile to search it here.',
      children: [
        if (value != null && value.isNotEmpty)
          _SuggestionChip(
            label: value,
            icon: Icons.place_outlined,
            onTap: () => onSubmit(value),
          ),
      ],
    );
  }
}

class _TrendingTopicsNotice extends StatelessWidget {
  const _TrendingTopicsNotice();

  @override
  Widget build(BuildContext context) {
    if (_trendingTopicsConfigured) {
      return _SuggestionSection(
        title: 'Trending topics',
        emptyMessage:
            'Trending topics are enabled, but no configured source returned topics.',
        children: const [],
      );
    }
    return _Section(
      title: 'Trending topics',
      child: Text(
        'Trending topics require a configured source. They are hidden until that source is available.',
        style: AppTextStyles.bodyMedium.copyWith(
          color: AppColors.onSurfaceSecondaryOf(context),
          height: 1.4,
        ),
      ),
    );
  }
}

class _SuggestionSection extends StatelessWidget {
  const _SuggestionSection({
    required this.title,
    required this.emptyMessage,
    required this.children,
  });

  final String title;
  final String emptyMessage;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return _Section(
      title: title,
      child: children.isEmpty
          ? Text(
              emptyMessage,
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.onSurfaceSecondaryOf(context),
              ),
            )
          : Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: children,
            ),
    );
  }
}

class _SuggestionChip extends StatelessWidget {
  const _SuggestionChip({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      avatar: Icon(icon, size: 18),
      label: Text(label),
      onPressed: onTap,
      labelStyle: AppTextStyles.bodySmall.copyWith(
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

class _SuggestionTile extends StatelessWidget {
  const _SuggestionTile({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon),
      title: Text(label),
      onTap: onTap,
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.child,
    this.trailing,
  });

  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: AppTextStyles.titleMedium.copyWith(
                    color: AppColors.onSurfaceOf(context),
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          child,
        ],
      ),
    );
  }
}
