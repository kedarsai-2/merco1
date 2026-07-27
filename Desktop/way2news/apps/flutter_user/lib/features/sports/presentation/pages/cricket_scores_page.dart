import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/design_system/design_system.dart';
import '../widgets/cricket_match_card.dart';
import '../widgets/cricket_scorecard.dart';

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
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: Text(
          'Cricket Scores',
          style: AppTextStyles.sectionHeadline,
        ),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.brand,
          unselectedLabelColor: AppColors.onSurfaceSecondary,
          indicatorColor: AppColors.brand,
          isScrollable: true,
          tabs: const [
            Tab(text: 'Live'),
            Tab(text: 'Recent'),
            Tab(text: 'Upcoming'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildLiveMatches(),
          _buildRecentMatches(),
          _buildUpcomingMatches(),
        ],
      ),
    );
  }

  Widget _buildLiveMatches() {
    return ListView.builder(
      padding: AppSpacing.pagePadding,
      itemCount: 3,
      itemBuilder: (context, index) {
        return Padding(
          padding: EdgeInsets.only(bottom: AppSpacing.lg),
          child: CricketMatchCard(
            matchId: 'match_${index + 1}',
            homeTeam: index == 0 ? 'India' : 'Australia',
            awayTeam: index == 0 ? 'England' : 'South Africa',
            homeScore: index == 0 ? '286/7' : '0',
            awayScore: index == 0 ? '267/9' : '0',
            status: index == 0 ? 'Live - 45.2 overs' : 'Starting soon',
            isLive: index == 0,
            venue: 'Mumbai Cricket Stadium',
            series: 'ICC World Cup 2026',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CricketScorecardPage(
                    matchId: 'match_${index + 1}',
                    homeTeam: index == 0 ? 'India' : 'Australia',
                    awayTeam: index == 0 ? 'England' : 'South Africa',
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildRecentMatches() {
    return ListView.builder(
      padding: AppSpacing.pagePadding,
      itemCount: 5,
      itemBuilder: (context, index) {
        return Padding(
          padding: EdgeInsets.only(bottom: AppSpacing.lg),
          child: CricketMatchCard(
            matchId: 'recent_match_${index + 1}',
            homeTeam: index == 0 ? 'India' : 'Australia',
            awayTeam: index == 0 ? 'Pakistan' : 'New Zealand',
            homeScore: index == 0 ? '302/6' : '250/8',
            awayScore: index == 0 ? '285' : '240/10',
            status: 'Finished',
            isLive: false,
            venue: 'Chennai Stadium',
            series: 'Asia Cup 2026',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CricketScorecardPage(
                    matchId: 'recent_match_${index + 1}',
                    homeTeam: index == 0 ? 'India' : 'Australia',
                    awayTeam: index == 0 ? 'Pakistan' : 'New Zealand',
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildUpcomingMatches() {
    return ListView.builder(
      padding: AppSpacing.pagePadding,
      itemCount: 4,
      itemBuilder: (context, index) {
        final date = DateTime.now().add(Duration(days: index + 1));
        final formattedDate = DateFormat('dd MMM yyyy').format(date);

        return Padding(
          padding: EdgeInsets.only(bottom: AppSpacing.lg),
          child: CricketMatchCard(
            matchId: 'upcoming_match_${index + 1}',
            homeTeam: index == 0 ? 'India' : 'England',
            awayTeam: index == 0 ? 'Australia' : 'West Indies',
            homeScore: '',
            awayScore: '',
            status: 'Scheduled - $formattedDate',
            isLive: false,
            venue: 'Delhi Cricket Stadium',
            series: 'ICC Test Series 2026',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CricketScorecardPage(
                    matchId: 'upcoming_match_${index + 1}',
                    homeTeam: index == 0 ? 'India' : 'England',
                    awayTeam: index == 0 ? 'Australia' : 'West Indies',
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
