import 'package:flutter/material.dart';

/// Scaffold template for screens with appbar + tab content.
///
/// Use this anywhere you'd otherwise reach for `Scaffold` +
/// `Column > DefaultTabController > TabBar + Expanded(TabBarView(SingleChildScrollView))`.
///
/// Why this exists:
///   * Mixing `Column` and `TabBarView(children: [SingleChildScrollView])`
///     causes `RIGHT OVERFLOWED BY …px` on ≤640dp devices, landscape
///     rotation, and split-screen layouts because each tab's scroll view
///     gets unbounded width in the column layout pass.
///   * This template fixes the layout by mandating that each tab builder
///     returns a *scrollable* widget (e.g. [ListView] / [SingleChildScrollView]),
///     and the page itself is laid out as `Column → TabBar → Expanded(TabBarView)`,
///     which gives every tab a finite height and lets it scroll internally.
///     The outer appbar and inner tab-bar are pinned so they never disappear
///     mid-scroll.
///
/// Usage:
/// ```dart
/// SliverScaffoldPage(
///   title: 'Achievements',
///   tabs: const [
///     SliverScaffoldTab(label: 'Achievements'),
///     SliverScaffoldTab(label: 'Leaderboard'),
///     SliverScaffoldTab(label: 'Stats'),
///   ],
///   tabBuilders: [
///     (ctx) => AchievementsSection(),
///     (ctx) => LeaderboardSection(),
///     (ctx) => PointsSection(),
///   ],
///   hero: const _PointsHero(), // optional sliver header above the tabs
/// )
/// ```
class SliverScaffoldPage extends StatefulWidget {
  const SliverScaffoldPage({
    super.key,
    required this.title,
    required this.tabs,
    required this.tabBuilders,
    this.actions,
    this.hero,
    this.initialIndex = 0,
    this.backgroundColor,
  });

  /// App bar title.
  final String title;

  /// Tab definitions — one per tab.
  final List<SliverScaffoldTab> tabs;

  /// One builder per tab. Each builder must return a scrollable widget
  /// that can be embedded in a [TabBarView] (e.g. [ListView] or
  /// [SingleChildScrollView]).
  final List<WidgetBuilder> tabBuilders;

  /// App bar actions.
  final List<Widget>? actions;

  /// Optional sliver rendered above the tabs. Use this for a hero block
  /// (e.g. points summary) that should always be visible.
  final Widget? hero;

  /// Initial tab index.
  final int initialIndex;

  /// Background color for the page. Falls back to the theme scaffold color.
  final Color? backgroundColor;

  @override
  State<SliverScaffoldPage> createState() => _SliverScaffoldPageState();
}

class _SliverScaffoldPageState extends State<SliverScaffoldPage>
    with SingleTickerProviderStateMixin {
  late final TabController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TabController(
      length: widget.tabs.length,
      vsync: this,
      initialIndex: widget.initialIndex,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: widget.backgroundColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _TopBar(title: widget.title, actions: widget.actions),
            Expanded(
              child: Column(
                children: [
                  if (widget.hero != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                      child: widget.hero!,
                    ),
                  TabBar(
                    controller: _controller,
                    tabs: [
                      for (final t in widget.tabs)
                        Tab(
                          text: t.label,
                          icon: t.icon != null ? Icon(t.icon) : null,
                        ),
                    ],
                  ),
                  Expanded(
                    child: TabBarView(
                      controller: _controller,
                      children: [
                        for (final builder in widget.tabBuilders)
                          builder(context),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.title, this.actions});

  final String title;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          if (actions != null) ...actions!,
        ],
      ),
    );
  }
}

/// Tab descriptor for [SliverScaffoldPage].
class SliverScaffoldTab {
  const SliverScaffoldTab({required this.label, this.icon});

  final String label;
  final IconData? icon;
}
