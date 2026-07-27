import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/design_system/design_system.dart';
import '../widgets/achievements_section.dart';
import '../widgets/reading_streak_section.dart';
import '../widgets/leaderboard_section.dart';
import '../widgets/points_section.dart';

class GamificationHomePage extends ConsumerStatefulWidget {
  const GamificationHomePage({super.key});

  @override
  ConsumerState<GamificationHomePage> createState() =>
      _GamificationHomePageState();
}

class _GamificationHomePageState extends ConsumerState<GamificationHomePage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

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
          'Achievements',
          style: AppTextStyles.sectionHeadline,
        ),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.brand,
          unselectedLabelColor: AppColors.onSurfaceSecondary,
          indicatorColor: AppColors.brand,
          isScrollable: false,
          tabs: const [
            Tab(text: 'Achievements'),
            Tab(text: 'Leaderboard'),
            Tab(text: 'Stats'),
          ],
        ),
      ),
      body: Column(
        children: [
          // Points summary
          Container(
            padding: AppSpacing.pagePadding,
            decoration: BoxDecoration(
              color: AppColors.brandLight,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(16),
                bottomRight: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: AppColors.brand,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.brand.withValues(alpha: 0.3),
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.star,
                    color: Colors.white,
                    size: 32,
                  ),
                ),
                SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total Points',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.brandDark,
                        ),
                      ),
                      Text(
                        '2,450',
                        style: AppTextStyles.heroHeadline.copyWith(
                          color: AppColors.brandDark,
                        ),
                      ),
                      Text(
                        'Level 12 • Progress to next level: 350/500',
                        style: AppTextStyles.bodyXSmall.copyWith(
                          color: AppColors.brandDark,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: AppColors.brand,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '+50',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // H1: Each TabBarView child must be independently scrollable
          // (ListView / SingleChildScrollView). The previous version
          // wrapped the page in `Column > Expanded(DefaultTabController > TabBarView)`
          // with each child being another SingleChildScrollView — this caused
          // "RIGHT OVERFLOWED BY …" stripes on ≤640dp because the inner
          // scroll views got unbounded parent height. Using `Expanded`
          // with a `TabBarView` whose children are scrollable gives
          // each tab a finite height so vertical scrolling works;
          // padding is what we lost from `AppSpacing.pagePadding`.
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildAchievements(),
                _buildLeaderboard(),
                _buildStats(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAchievements() {
    return ListView(
      padding: AppSpacing.pagePadding,
      children: [
        Text(
          'Your Achievements',
          style: AppTextStyles.sectionHeadline,
        ),
        SizedBox(height: AppSpacing.md),
        AchievementsSection(),
        SizedBox(height: AppSpacing.lg),
        ReadingStreakSection(),
      ],
    );
  }

  Widget _buildLeaderboard() {
    return ListView(
      padding: AppSpacing.pagePadding,
      children: [
        Text(
          'Leaderboard',
          style: AppTextStyles.sectionHeadline,
        ),
        SizedBox(height: AppSpacing.md),
        LeaderboardSection(),
      ],
    );
  }

  Widget _buildStats() {
    return ListView(
      padding: AppSpacing.pagePadding,
      children: [
        Text(
          'Your Stats',
          style: AppTextStyles.sectionHeadline,
        ),
        SizedBox(height: AppSpacing.md),
        PointsSection(),
      ],
    );
  }
}
