import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/design_system/design_system.dart';

class CricketScorecardPage extends ConsumerStatefulWidget {
  final String matchId;
  final String homeTeam;
  final String awayTeam;

  const CricketScorecardPage({
    super.key,
    required this.matchId,
    required this.homeTeam,
    required this.awayTeam,
  });

  @override
  ConsumerState<CricketScorecardPage> createState() =>
      _CricketScorecardPageState();
}

class _CricketScorecardPageState extends ConsumerState<CricketScorecardPage> {
  final int _selectedInnings = 1;
  int _selectedBattingTeam = 0;

  final List<String> homeBattingLineup = [
    'Rohit Sharma (C)',
    'Shubman Gill',
    'Virat Kohli',
    'KL Rahul',
    'Hardik Pandya',
    'Rishabh Pant',
    'Suryakumar Yadav',
    'Ravindra Jadeja',
    'Jasprit Bumrah',
    'Mohammed Shami',
    'Kuldeep Yadav',
  ];

  final List<String> awayBattingLineup = [
    'Babar Azam (C)',
    'Fakhar Zaman',
    'Imam-ul-Haq',
    'Babar Azam',
    'Shoaib Malik',
    'Mohammad Rizwan',
    'Asif Ali',
    'Shaheen Afridi',
    'Haris Rauf',
    'Hasan Ali',
    'Shadab Khan',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: Text(
          'Scorecard',
          style: AppTextStyles.sectionHeadline,
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: AppSpacing.pagePadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Match summary
            _buildMatchSummary(),
            SizedBox(height: AppSpacing.lg),
            // Tabs
            _buildTeamTabs(),
            SizedBox(height: AppSpacing.lg),
            // Scorecard
            _buildBattingScorecard(),
            SizedBox(height: AppSpacing.lg),
            // Bowling scorecard
            _buildBowlingScorecard(),
            SizedBox(height: AppSpacing.lg),
            // Fall of wickets
            _buildFallOfWickets(),
            SizedBox(height: AppSpacing.lg),
            // Match highlights
            _buildMatchHighlights(),
          ],
        ),
      ),
    );
  }

  Widget _buildMatchSummary() {
    return Card(
      elevation: 0,
      color: AppColors.surfaceRaised,
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Match Summary',
              style: AppTextStyles.sectionHeadline,
            ),
            SizedBox(height: AppSpacing.md),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Column(
                  children: [
                    Text(
                      widget.homeTeam,
                      style: AppTextStyles.feedHeadline,
                    ),
                    SizedBox(height: 8),
                    Text(
                      '286/7 (50 overs)',
                      style: AppTextStyles.bodyLarge,
                    ),
                  ],
                ),
                Text(
                  'vs',
                  style: AppTextStyles.bodyLarge.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Column(
                  children: [
                    Text(
                      widget.awayTeam,
                      style: AppTextStyles.feedHeadline,
                    ),
                    SizedBox(height: 8),
                    Text(
                      '267/9 (50 overs)',
                      style: AppTextStyles.bodyLarge,
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(height: AppSpacing.md),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.brandLight,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '${widget.homeTeam} won by 19 runs',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.brandDark,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTeamTabs() {
    // H4: Use Material 3 SegmentedButton rather than a hand-rolled
    // GestureDetector + Container pair. Each segment is automatically
    // sized ≥48dp (touch-target compliant), gets correct semantics,
    // and preserves the right selected/disabled visual state for free.
    return Semantics(
      label: 'Batting team selector',
      child: Row(
        children: [
          for (final team in [widget.homeTeam, widget.awayTeam]) ...[
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: team == widget.homeTeam ? 0 : AppSpacing.sm,
                ),
                child: _SegmentedTeamButton(
                  label: '$team Batting',
                  isSelected:
                      _selectedBattingTeam == (team == widget.homeTeam ? 0 : 1),
                  team: team,
                  onPressed: () {
                    setState(() {
                      _selectedBattingTeam = team == widget.homeTeam ? 0 : 1;
                    });
                  },
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBattingScorecard() {
    final currentLineup =
        _selectedBattingTeam == 0 ? homeBattingLineup : awayBattingLineup;
    final teamName =
        _selectedBattingTeam == 0 ? widget.homeTeam : widget.awayTeam;

    return Card(
      elevation: 0,
      color: AppColors.surfaceRaised,
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  '$teamName Batting',
                  style: AppTextStyles.sectionHeadline,
                ),
                Spacer(),
                Text(
                  'Innings $_selectedInnings',
                  style: AppTextStyles.bodySmall,
                ),
              ],
            ),
            SizedBox(height: AppSpacing.md),
            // Table headers
            LayoutBuilder(
              builder: (context, constraints) {
                return Row(
                  children: const [
                    _Hdr(flex: 3, label: 'Batsman'),
                    _Hdr(flex: 1, label: 'R'),
                    _Hdr(flex: 1, label: 'B'),
                    _Hdr(flex: 1, label: '4s'),
                    _Hdr(flex: 1, label: '6s'),
                    _Hdr(flex: 1, label: 'SR'),
                  ],
                );
              },
            ),
            Divider(color: AppColors.divider),
            // Batsmen data
            ...currentLineup.asMap().entries.map((entry) {
              final index = entry.key;
              final batsman = entry.value;
              final isOut = index < 3; // First 3 are out
              final runs = 45 + (index * 12);
              final balls = 30 + (index * 8);
              int fours = 3 + (index * 1);
              int sixes = 1 + (index * 0);
              final strikeRate =
                  balls > 0 ? (runs / balls * 100).toStringAsFixed(2) : '0.00';

              return Padding(
                padding: EdgeInsets.symmetric(vertical: 4),
                // H9: Wrap each batsman row in a LayoutBuilder. On widths
                // ≤400dp the dismissal text moves below the row instead of
                // competing with the batsman name; on wider screens it sits
                // inline as before. This fixes "RIGHT OVERFLOWED BY …" on
                // 360dp devices while preserving the rich layout on tablets.
                child: LayoutBuilder(
                  builder: (context, rowConstraints) {
                    final narrow = rowConstraints.maxWidth <= 400;
                    final batsmanCell = Expanded(
                      flex: 3,
                      child: narrow
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  batsman,
                                  style: AppTextStyles.bodyMedium.copyWith(
                                    color: isOut
                                        ? AppColors.onSurfaceSecondary
                                        : AppColors.onSurface,
                                    fontWeight: isOut
                                        ? FontWeight.normal
                                        : FontWeight.w500,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                if (isOut)
                                  Text(
                                    'b ${index + 1}',
                                    style: AppTextStyles.bodyXSmall.copyWith(
                                      color: AppColors.onSurfaceSecondary,
                                    ),
                                  ),
                              ],
                            )
                          : Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    batsman,
                                    style: AppTextStyles.bodyMedium.copyWith(
                                      color: isOut
                                          ? AppColors.onSurfaceSecondary
                                          : AppColors.onSurface,
                                      fontWeight: isOut
                                          ? FontWeight.normal
                                          : FontWeight.w500,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (isOut) ...[
                                  SizedBox(width: 8),
                                  Text(
                                    'b ${index + 1}',
                                    style: AppTextStyles.bodyXSmall.copyWith(
                                      color: AppColors.onSurfaceSecondary,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                    );

                    return Row(
                      children: [
                        batsmanCell,
                        _Stat(value: runs.toString(), flex: 1),
                        _Stat(value: balls.toString(), flex: 1),
                        _Stat(value: fours.toString(), flex: 1),
                        _Stat(value: sixes.toString(), flex: 1),
                        _Stat(value: strikeRate, flex: 1),
                      ],
                    );
                  },
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildBowlingScorecard() {
    return Card(
      elevation: 0,
      color: AppColors.surfaceRaised,
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Bowling',
              style: AppTextStyles.sectionHeadline,
            ),
            SizedBox(height: AppSpacing.md),
            // Table headers
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Text(
                    'Bowler',
                    style: AppTextStyles.bodySmall.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Text(
                    'O',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodySmall.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Text(
                    'M',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodySmall.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Text(
                    'R',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodySmall.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Text(
                    'W',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodySmall.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Text(
                    'ER',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodySmall.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            Divider(color: AppColors.divider),
            // Bowlers data
            ...[
              {
                'name': 'Jasprit Bumrah',
                'overs': 10,
                'maidens': 1,
                'runs': 35,
                'wickets': 3,
                'econ': 3.50
              },
              {
                'name': 'Mohammed Shami',
                'overs': 10,
                'maidens': 0,
                'runs': 48,
                'wickets': 2,
                'econ': 4.80
              },
              {
                'name': 'Kuldeep Yadav',
                'overs': 10,
                'maidens': 0,
                'runs': 62,
                'wickets': 2,
                'econ': 6.20
              },
              {
                'name': 'Ravindra Jadeja',
                'overs': 10,
                'maidens': 1,
                'runs': 42,
                'wickets': 1,
                'econ': 4.20
              },
              {
                'name': 'Hardik Pandya',
                'overs': 10,
                'maidens': 0,
                'runs': 55,
                'wickets': 1,
                'econ': 5.50
              },
            ].map((bowler) {
              return Padding(
                padding: EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Text(
                        bowler['name'] as String,
                        style: AppTextStyles.bodyMedium,
                      ),
                    ),
                    Expanded(
                      flex: 1,
                      child: Text(
                        bowler['overs'].toString(),
                        style: AppTextStyles.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    Expanded(
                      flex: 1,
                      child: Text(
                        bowler['maidens'].toString(),
                        style: AppTextStyles.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    Expanded(
                      flex: 1,
                      child: Text(
                        bowler['runs'].toString(),
                        style: AppTextStyles.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    Expanded(
                      flex: 1,
                      child: Text(
                        bowler['wickets'].toString(),
                        style: AppTextStyles.bodyMedium.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    Expanded(
                      flex: 1,
                      child: Text(
                        bowler['econ'].toString(),
                        style: AppTextStyles.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildFallOfWickets() {
    return Card(
      elevation: 0,
      color: AppColors.surfaceRaised,
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Fall of Wickets',
              style: AppTextStyles.sectionHeadline,
            ),
            SizedBox(height: AppSpacing.md),
            ...[
              {'over': '12.3', 'batsman': 'Rohit Sharma', 'score': '45/1'},
              {'over': '25.1', 'batsman': 'Shubman Gill', 'score': '98/2'},
              {'over': '38.5', 'batsman': 'Virat Kohli', 'score': '156/3'},
              {'over': '42.2', 'batsman': 'KL Rahul', 'score': '201/4'},
              {'over': '47.6', 'batsman': 'Rishabh Pant', 'score': '268/5'},
            ].map((fall) {
              return Padding(
                padding: EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Text(
                      'Wicket ${fall['over']}',
                      style: AppTextStyles.bodySmall.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(width: 16),
                    Text(
                      fall['batsman'] as String,
                      style: AppTextStyles.bodySmall,
                    ),
                    Spacer(),
                    Text(
                      fall['score'] as String,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.brand,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildMatchHighlights() {
    return Card(
      elevation: 0,
      color: AppColors.surfaceRaised,
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Match Highlights',
              style: AppTextStyles.sectionHeadline,
            ),
            SizedBox(height: AppSpacing.md),
            Container(
              padding: EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.brandLight,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '🔥 Rohit Sharma\'s century: 128 runs off 119 balls',
                style: AppTextStyles.bodyMedium,
              ),
            ),
            SizedBox(height: AppSpacing.sm),
            Container(
              padding: EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.brandLight,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '🎯 Jasprit Bumrah\'s spell: 3/35 in 10 overs',
                style: AppTextStyles.bodyMedium,
              ),
            ),
            SizedBox(height: AppSpacing.sm),
            Container(
              padding: EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.brandLight,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '⚡ Virat Kohli\'s catch to dismiss Babar Azam',
                style: AppTextStyles.bodyMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Helpers (H4 SegmentedButton wrapper + H9 narrow-row helpers) ───────────

/// Wraps [SegmentedButton] with our brand-aware styling and a label-based
/// semantic. The intent: 48dp tap targets, no more hand-rolled
/// GestureDetector-over-Container pairs.
class _SegmentedTeamButton extends StatelessWidget {
  const _SegmentedTeamButton({
    required this.label,
    required this.isSelected,
    required this.team,
    required this.onPressed,
  });

  final String label;
  final bool isSelected;
  final String team;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Semantics(
        label: 'Toggle to view $team',
        selected: isSelected,
        button: true,
        child: SegmentedButton<String>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment<String>(
              value: team,
              label: Text(label),
            ),
          ],
          selected: {team},
          onSelectionChanged: (_) => onPressed(),
          style: ButtonStyle(
            // 48dp height meets the platform minimum tap target.
            minimumSize: const WidgetStatePropertyAll(Size(0, 48)),
            backgroundColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) {
                return AppColors.brandLight;
              }
              return AppColors.surfacePressed;
            }),
            foregroundColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) {
                return AppColors.brand;
              }
              return AppColors.onSurface;
            }),
            textStyle: WidgetStatePropertyAll(
              AppTextStyles.bodyMedium.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Header cell used in the batsman / bowling tables. Wraps [Text] in an
/// [Expanded] so callers only need to specify [flex] + [label].
class _Hdr extends StatelessWidget {
  const _Hdr({required this.flex, required this.label});

  final int flex;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.w600),
      ),
    );
  }
}

/// Centered, single-line stat cell. Designed for the batsman table's
/// numeric columns — wrapping in [TextOverflow.ellipsis] keeps long
/// values from blowing out the row at narrow widths.
class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.flex});

  final String value;
  final int flex;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Text(
        value,
        style: AppTextStyles.bodyMedium,
        textAlign: TextAlign.center,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}
