import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/widgets.dart';
import '../providers/cricket_providers.dart';
import '../widgets/cricket_match_card.dart';

class CricketScoresPage extends ConsumerStatefulWidget {
  const CricketScoresPage({super.key});

  @override
  ConsumerState<CricketScoresPage> createState() => _CricketScoresPageState();
}

class _CricketScoresPageState extends ConsumerState<CricketScoresPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n?.cricketTitle ?? 'Cricket Scores'),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: [
            Tab(text: l10n?.cricketTabLive ?? 'Live'),
            Tab(text: l10n?.cricketTabRecent ?? 'Recent'),
            Tab(text: l10n?.cricketTabUpcoming ?? 'Upcoming'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          _MatchesTab(status: 'live'),
          _MatchesTab(status: 'recent'),
          _MatchesTab(status: 'upcoming'),
        ],
      ),
    );
  }
}

class _MatchesTab extends ConsumerWidget {
  const _MatchesTab({required this.status});

  final String status;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final matchesAsync = ref.watch(cricketMatchesProvider(status));

    return matchesAsync.when(
      loading: () => const AppLoadingView(),
      error: (_, __) => AppErrorView(
        message: l10n?.cricketLoadError ?? 'Could not load matches. Try again.',
        onRetry: () => ref.invalidate(cricketMatchesProvider(status)),
      ),
      data: (matches) {
        if (matches.isEmpty) {
          return AppEmptyState(
            title: l10n?.cricketEmptyTitle ?? 'No matches',
            message: l10n?.cricketEmptyMessage ??
                'There are no matches to show right now.',
            icon: AppIcons.sports,
          );
        }
        final showSampleBanner = matches.any((m) => m.isSampleData);
        final bannerText = l10n?.cricketSampleDataBanner ??
            'Sample data — live scores require a licensed provider.';
        return RefreshIndicator(
          onRefresh: () async => ref.invalidate(cricketMatchesProvider(status)),
          child: ListView(
            padding: AppSpacing.pagePadding,
            children: [
              if (showSampleBanner) ...[
                AppBanner(
                  message: bannerText,
                  semanticLabel: bannerText,
                  tone: AppBannerTone.information,
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
              ...matches.map(
                (match) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                  child: CricketMatchCard(
                    matchId: match.id,
                    homeTeam: match.teamA.name,
                    awayTeam: match.teamB.name,
                    homeScore: match.teamA.score ?? '',
                    awayScore: match.teamB.score ?? '',
                    status: match.statusText,
                    isLive: match.status == 'live',
                    venue: match.venue,
                    series: match.series,
                    onTap: () {},
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
