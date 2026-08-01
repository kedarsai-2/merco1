import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/features/content/presentation/providers/content_providers.dart';
import '../widgets/search_input_bar.dart';
import '../widgets/search_history_section.dart';
import '../widgets/trending_topics_section.dart';
import '../widgets/search_results_section.dart';

class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key});

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  final _controller = TextEditingController();
  Timer? _debounceTimer;

  /// Controls whether the focused modal overlay is shown.
  bool _showFocusOverlay = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _controller.removeListener(_onTextChanged);
    _controller.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    final query = _controller.text.trim();
    _debounceTimer?.cancel();
    if (query.isEmpty) {
      ref.read(searchProvider.notifier).clear();
      return;
    }
    _debounceTimer = Timer(const Duration(milliseconds: 400), () {
      ref.read(searchProvider.notifier).updateQuery(query);
    });
  }

  void _clearSearch() {
    _debounceTimer?.cancel();
    _controller.clear();
    ref.read(searchProvider.notifier).clear();
  }

  void _onSearchSubmitted(String query) {
    _debounceTimer?.cancel();
    ref.read(searchProvider.notifier).search(query);
  }

  @override
  Widget build(BuildContext context) {
    final searchState = ref.watch(searchProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Search'),
      ),
      body: SafeArea(
        child: Stack(
          children: [
            // Underlying search content
            Column(
              children: [
                Padding(
                  padding: AppSpacing.pagePadding,
                  child: SearchInputBar(
                    controller: _controller,
                    onQueryChanged: (_) {},
                    onSearchSubmitted: _onSearchSubmitted,
                    onClear: _clearSearch,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Expanded(child: _buildContent(searchState)),
              ],
            ),
            // Focused modal overlay — shown by default on page load
            if (_showFocusOverlay) _buildFocusOverlay(context),
          ],
        ),
      ),
    );
  }

  // ─── Focused Modal Overlay ────────────────────────────────────────────────

  Widget _buildFocusOverlay(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: () => setState(() => _showFocusOverlay = false),
      child: Container(
        color: Colors.black.withValues(alpha: 0.5),
        child: GestureDetector(
          onTap: () {}, // Prevent tap from propagating to dismiss layer
          child: DraggableScrollableSheet(
            initialChildSize: 0.92,
            minChildSize: 0.5,
            maxChildSize: 0.98,
            builder: (context, scrollController) {
              return _FocusOverlayContent(
                scrollController: scrollController,
                isDark: isDark,
                onClose: () => setState(() => _showFocusOverlay = false),
                onSearchSubmitted: _onSearchSubmitted,
                controller: _controller,
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildContent(SearchState search) {
    if (search.hasSearched || search.error != null) {
      return SearchResultsSection(
        articles: search.results,
        isLoading: search.isSearching,
        error: search.error,
        onRetry: () => ref.read(searchProvider.notifier).search(),
        // H7: dismiss the keyboard before the home route takes over.
        onTap: (article) {
          FocusScope.of(context).unfocus();
          context.push('/article/${Uri.encodeComponent(article.id)}');
        },
      );
    }

    if (search.query.isNotEmpty) {
      return ListView(
        padding: AppSpacing.pagePadding,
        children: [
          Text(
            'Suggestions',
            style: AppTextStyles.sectionHeadline,
          ),
          const SizedBox(height: AppSpacing.sm),
          if (search.suggestions.isEmpty)
            Text(
              'Keep typing or press Search',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.onSurfaceSecondaryOf(context),
              ),
            )
          else
            ...search.suggestions.map(
              (suggestion) => ListTile(
                leading: const Icon(Icons.search_rounded),
                title: Text(suggestion),
                onTap: () {
                  _controller.text = suggestion;
                  _controller.selection = TextSelection.collapsed(
                    offset: suggestion.length,
                  );
                  _onSearchSubmitted(suggestion);
                },
              ),
            ),
        ],
      );
    }

    return SingleChildScrollView(
      padding: AppSpacing.pagePadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SearchHistorySection(
            onSearchTapped: (query) {
              _controller.text = query;
              FocusScope.of(context).unfocus();
              _onSearchSubmitted(query);
            },
          ),
          const SizedBox(height: AppSpacing.xl),
          TrendingTopicsSection(
            onTopicTapped: (topic) {
              _controller.text = topic;
              FocusScope.of(context).unfocus();
              _onSearchSubmitted(topic);
            },
          ),
        ],
      ),
    );
  }
}

// ─── Focus Overlay Content ────────────────────────────────────────────────────

class _FocusOverlayContent extends StatelessWidget {
  final ScrollController scrollController;
  final bool isDark;
  final VoidCallback onClose;
  final void Function(String) onSearchSubmitted;
  final TextEditingController controller;

  const _FocusOverlayContent({
    required this.scrollController,
    required this.isDark,
    required this.onClose,
    required this.onSearchSubmitted,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Drag handle + close button
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color:
                      isDark ? AppColors.surfaceDarkPressed : AppColors.divider,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ),
          // X close button — top center of the card
          Padding(
            padding: const EdgeInsets.only(
              top: AppSpacing.sm,
              right: AppSpacing.base,
            ),
            child: Align(
              alignment: Alignment.centerRight,
              child: IconButton(
                onPressed: onClose,
                icon: Icon(
                  Icons.close_rounded,
                  color: isDark
                      ? AppColors.onSurfaceDarkSecondary
                      : AppColors.onSurfaceSecondary,
                  size: 24,
                ),
              ),
            ),
          ),
          // Scrollable content
          Expanded(
            child: SingleChildScrollView(
              controller: scrollController,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.base),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: AppSpacing.xs),
                  // Search bar
                  _buildSearchBar(context),
                  const SizedBox(height: AppSpacing.xl),
                  // LOCAL CATEGORIES
                  _buildSectionTitle(context, 'LOCAL CATEGORIES'),
                  const SizedBox(height: AppSpacing.md),
                  _buildLocalCategoriesSection(context),
                  const SizedBox(height: AppSpacing.xl),
                  // NEWS CATEGORIES
                  _buildSectionTitle(context, 'NEWS CATEGORIES'),
                  const SizedBox(height: AppSpacing.md),
                  _buildNewsCategoriesSection(context),
                  const SizedBox(height: AppSpacing.xxl),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      height: AppTouchTarget.inputHeight,
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDarkHighest : AppColors.surfacePressed,
        borderRadius: AppRadius.input,
      ),
      child: TextField(
        controller: controller,
        style: AppTextStyles.bodyMedium.copyWith(
          color: isDark ? AppColors.onSurfaceDark : AppColors.onSurface,
        ),
        decoration: InputDecoration(
          hintText: 'Search news, topics, places...',
          hintStyle: AppTextStyles.bodyMedium.copyWith(
            color: isDark
                ? AppColors.onSurfaceDarkMuted
                : AppColors.onSurfaceMuted,
          ),
          prefixIcon: Icon(
            Icons.search_rounded,
            color: isDark
                ? AppColors.onSurfaceDarkSecondary
                : AppColors.onSurfaceSecondary,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.base,
            vertical: AppSpacing.md,
          ),
        ),
        onSubmitted: onSearchSubmitted,
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Text(
      title,
      style: AppTextStyles.labelLarge.copyWith(
        color: isDark
            ? AppColors.onSurfaceDarkSecondary
            : AppColors.onSurfaceSecondary,
        letterSpacing: 1.2,
      ),
    );
  }

  Widget _buildLocalCategoriesSection(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Left card — Favorite Locations
        Expanded(
          child: _FavoriteLocationCard(onClose: onClose),
        ),
        const SizedBox(width: AppSpacing.md),
        // Right card — Local News
        Expanded(
          child: _LocalNewsCard(onClose: onClose),
        ),
      ],
    );
  }

  Widget _buildNewsCategoriesSection(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Left card — Categories List
        const Expanded(
          child: _CategoriesListCard(),
        ),
        const SizedBox(width: AppSpacing.md),
        // Right card — News
        Expanded(
          child: _NewsCard(onClose: onClose),
        ),
      ],
    );
  }
}

// ─── Favorite Location Card ───────────────────────────────────────────────────

class _FavoriteLocationCard extends StatelessWidget {
  final VoidCallback onClose;

  const _FavoriteLocationCard({required this.onClose});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: () {
        onClose();
        context.go('/district');
      },
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.base),
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDarkRaised : AppColors.surfaceRaised,
          borderRadius: AppRadius.card,
          border: Border.all(
            color: isDark ? AppColors.dividerDark : AppColors.divider,
            width: 0.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Favorite Locations',
              style: AppTextStyles.bodySmall.copyWith(
                color: isDark
                    ? AppColors.onSurfaceDarkSecondary
                    : AppColors.onSurfaceSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            // Dark inner card
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.surfaceDarkHighest
                    : AppColors.surfaceDark,
                borderRadius: AppRadius.chip,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.star_rounded,
                        color: AppColors.warning,
                        size: 20,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          'Chilakaluripet(V)',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: isDark
                                ? AppColors.onSurfaceDark
                                : AppColors.onSurface,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Icon(
                        Icons.edit_outlined,
                        color: isDark
                            ? AppColors.onSurfaceDarkMuted
                            : AppColors.onSurfaceMuted,
                        size: 16,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Chilakaluripet(M), Palnadu(D)',
                    style: AppTextStyles.bodyXSmall.copyWith(
                      color: isDark
                          ? AppColors.onSurfaceDarkMuted
                          : AppColors.onSurfaceMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              '+ Add Location',
              style: AppTextStyles.labelLarge.copyWith(
                color: AppColors.info,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Local News Card ──────────────────────────────────────────────────────────

class _LocalNewsCard extends StatelessWidget {
  final VoidCallback onClose;

  const _LocalNewsCard({required this.onClose});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: () {
        onClose();
        context.go('/home');
      },
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.base),
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDarkRaised : AppColors.surfaceRaised,
          borderRadius: AppRadius.card,
          border: Border.all(
            color: isDark ? AppColors.dividerDark : AppColors.divider,
            width: 0.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  '2 of 3',
                  style: AppTextStyles.bodyXSmall.copyWith(
                    color: isDark
                        ? AppColors.onSurfaceDarkMuted
                        : AppColors.onSurfaceMuted,
                  ),
                ),
                const Spacer(),
                Icon(
                  Icons.arrow_forward_rounded,
                  color: AppColors.info,
                  size: 16,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            // Illustration placeholder — people icon
            Center(
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.surfaceDarkHighest
                      : AppColors.surfaceDark,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Icon(
                  Icons.location_on_rounded,
                  color: AppColors.info,
                  size: 40,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Local News',
              style: AppTextStyles.bodyMedium.copyWith(
                color: isDark ? AppColors.onSurfaceDark : AppColors.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'News from your area',
              style: AppTextStyles.bodySmall.copyWith(
                color: isDark
                    ? AppColors.onSurfaceDarkSecondary
                    : AppColors.onSurfaceSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Categories List Card ─────────────────────────────────────────────────────

class _CategoriesListCard extends StatelessWidget {
  const _CategoriesListCard();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final categories = [
      _CategoryItem(
        label: 'ఆటో స్టోరీస్',
        icon: Icons.play_circle_outline_rounded,
        badge: 'NEW',
        badgeColor: AppColors.brand,
        onTap: () {},
      ),
      _CategoryItem(
        label: 'చదువనివి',
        icon: Icons.phone_android_outlined,
        badge: '153',
        badgeColor: AppColors.brand,
        onTap: () {},
      ),
      _CategoryItem(
        label: 'రాజకీయాలు',
        icon: Icons.person_outline_rounded,
        badge: null,
        badgeColor: null,
        onTap: () {},
      ),
      _CategoryItem(
        label: 'సినిమాలు',
        icon: Icons.videocam_outlined,
        badge: null,
        badgeColor: null,
        onTap: () {},
      ),
      _CategoryItem(
        label: 'క్రీడలు',
        icon: Icons.emoji_events_outlined,
        badge: null,
        badgeColor: null,
        onTap: () {},
      ),
      _CategoryItem(
        label: 'వ్యాపారం',
        icon: Icons.trending_up_rounded,
        badge: null,
        badgeColor: null,
        onTap: () {},
      ),
    ];

    return Container(
      padding: const EdgeInsets.all(AppSpacing.base),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDarkRaised : AppColors.surfaceRaised,
        borderRadius: AppRadius.card,
        border: Border.all(
          color: isDark ? AppColors.dividerDark : AppColors.divider,
          width: 0.5,
        ),
      ),
      child: Column(
        children: categories
            .map((item) => _CategoryRow(
                  item: item,
                  isDark: isDark,
                  showDivider: item != categories.last,
                ))
            .toList(),
      ),
    );
  }
}

class _CategoryItem {
  final String label;
  final IconData icon;
  final String? badge;
  final Color? badgeColor;
  final VoidCallback onTap;

  const _CategoryItem({
    required this.label,
    required this.icon,
    required this.badge,
    required this.badgeColor,
    required this.onTap,
  });
}

class _CategoryRow extends StatelessWidget {
  final _CategoryItem item;
  final bool isDark;
  final bool showDivider;

  const _CategoryRow({
    required this.item,
    required this.isDark,
    required this.showDivider,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            InkWell(
              onTap: item.onTap,
              borderRadius: BorderRadius.circular(AppRadius.sm),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: AppSpacing.md,
                  horizontal: AppSpacing.xs,
                ),
                child: Row(
                  children: [
                    Icon(
                      item.icon,
                      size: 20,
                      color: isDark
                          ? AppColors.onSurfaceDarkSecondary
                          : AppColors.onSurfaceSecondary,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Text(
                        item.label,
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: isDark
                              ? AppColors.onSurfaceDark
                              : AppColors.onSurface,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 20,
                      color: isDark
                          ? AppColors.onSurfaceDarkMuted
                          : AppColors.onSurfaceMuted,
                    ),
                  ],
                ),
              ),
            ),
            // Badge — top-right, outside the item bounds
            if (item.badge != null)
              Positioned(
                right: -4,
                top: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: item.badgeColor ?? AppColors.brand,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                  child: Text(
                    item.badge!,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      height: 1,
                    ),
                  ),
                ),
              ),
          ],
        ),
        if (showDivider)
          Divider(
            height: 1,
            color: isDark ? AppColors.dividerDark : AppColors.divider,
          ),
      ],
    );
  }
}

// ─── News Card ────────────────────────────────────────────────────────────────

class _NewsCard extends StatelessWidget {
  final VoidCallback onClose;

  const _NewsCard({required this.onClose});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: () => onClose(),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.base),
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDarkRaised : AppColors.surfaceRaised,
          borderRadius: AppRadius.card,
          border: Border.all(
            color: isDark ? AppColors.dividerDark : AppColors.divider,
            width: 0.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  '2 of 7',
                  style: AppTextStyles.bodyXSmall.copyWith(
                    color: isDark
                        ? AppColors.onSurfaceDarkMuted
                        : AppColors.onSurfaceMuted,
                  ),
                ),
                const Spacer(),
                Icon(
                  Icons.arrow_forward_rounded,
                  color: AppColors.info,
                  size: 16,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            // World map illustration placeholder
            Center(
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.surfaceDarkHighest
                      : AppColors.surfaceDark,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Stack(
                  children: [
                    Center(
                      child: Icon(
                        Icons.public_rounded,
                        color: AppColors.info,
                        size: 40,
                      ),
                    ),
                    // Breaking News tag overlay
                    Positioned(
                      left: 4,
                      bottom: 4,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.brand,
                          borderRadius: BorderRadius.circular(AppRadius.full),
                        ),
                        child: const Text(
                          'Breaking',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 8,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'News',
              style: AppTextStyles.bodyMedium.copyWith(
                color: isDark ? AppColors.onSurfaceDark : AppColors.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'For you',
              style: AppTextStyles.bodySmall.copyWith(
                color: isDark
                    ? AppColors.onSurfaceDarkSecondary
                    : AppColors.onSurfaceSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
