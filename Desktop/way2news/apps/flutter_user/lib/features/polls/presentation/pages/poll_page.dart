import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/design_system/design_system.dart';
import '../../domain/models/poll.dart';

class PollPage extends ConsumerStatefulWidget {
  final String pollId;

  const PollPage({
    super.key,
    required this.pollId,
  });

  @override
  ConsumerState<PollPage> createState() => _PollPageState();
}

class _PollPageState extends ConsumerState<PollPage> {
  late Poll _poll;

  @override
  void initState() {
    super.initState();
    // Initialize with mock data
    _poll = Poll(
      id: widget.pollId,
      question: 'Who will win the upcoming Cricket World Cup?',
      options: [
        PollOption(id: '1', text: 'India', votes: 2450),
        PollOption(id: '2', text: 'Australia', votes: 1890),
        PollOption(id: '3', text: 'England', votes: 1340),
        PollOption(id: '4', text: 'Other', votes: 680),
      ],
      totalVotes: 6360,
      userVote: null, // User hasn't voted yet
      isClosed: false,
      createdAt: DateTime.now().subtract(Duration(days: 2)),
      expiresAt: DateTime.now().add(Duration(days: 3)),
      relatedArticleId: 'article_123',
      category: 'Sports',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: Text(
          'Poll',
          style: AppTextStyles.sectionHeadline,
        ),
        centerTitle: true,
        actions: [
          if (_poll.isClosed)
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.brandLight,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                'Closed',
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.danger,
                ),
              ),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: AppSpacing.cardPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Poll header
            _buildPollHeader(),
            SizedBox(height: AppSpacing.lg),

            // Poll options
            (!_poll.isClosed && !_poll.hasVoted)
                ? _buildPollOptions()
                : _buildPollResults(),

            SizedBox(height: AppSpacing.lg),

            // Poll statistics
            _buildPollStats(),

            SizedBox(height: AppSpacing.lg),

            // Related articles
            _buildRelatedArticles(),
          ],
        ),
      ),
    );
  }

  Widget _buildPollHeader() {
    return Card(
      elevation: 0,
      color: AppColors.surfaceRaised,
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _poll.question,
              style: AppTextStyles.feedHeadline,
            ),
            SizedBox(height: AppSpacing.md),
            // Category and timing info
            Row(
              children: [
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.brandLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _poll.category,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.brand,
                    ),
                  ),
                ),
                SizedBox(width: AppSpacing.md),
                if (!_poll.isClosed)
                  Text(
                    'Expires in ${_getTimeRemaining()}',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.warning,
                    ),
                  ),
                if (_poll.isClosed)
                  Text(
                    'Poll closed',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.onSurfaceSecondary,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPollOptions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Cast your vote',
          style: AppTextStyles.sectionHeadline,
        ),
        SizedBox(height: AppSpacing.md),
        ..._poll.options.map((option) {
          return _buildPollOption(option);
        }),
      ],
    );
  }

  Widget _buildPollOption(PollOption option) {
    return Card(
      elevation: 0,
      color: AppColors.surfaceRaised,
      child: InkWell(
        onTap: () => _voteForOption(option.id),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.brand),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.check,
                  color: AppColors.brand,
                  size: 18,
                ),
              ),
              SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  option.text,
                  style: AppTextStyles.bodyMedium,
                ),
              ),
              Text(
                '${option.votes} votes',
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.onSurfaceSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPollResults() {
    final results = _poll.getResults();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Results',
              style: AppTextStyles.sectionHeadline,
            ),
            SizedBox(width: AppSpacing.sm),
            Text(
              '${_poll.totalVotes} votes',
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.onSurfaceSecondary,
              ),
            ),
          ],
        ),
        SizedBox(height: AppSpacing.md),
        ...results.map((result) {
          return _buildPollResult(result);
        }),
      ],
    );
  }

  Widget _buildPollResult(PollResult result) {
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
                Expanded(
                  child: Text(
                    result.option.text,
                    style: AppTextStyles.bodyMedium,
                  ),
                ),
                Text(
                  '${result.percentage}%',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.brand,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            SizedBox(height: 8),
            // Progress bar
            Container(
              height: 8,
              decoration: BoxDecoration(
                color: AppColors.surfacePressed,
                borderRadius: BorderRadius.circular(AppRadius.xs),
              ),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: result.percentage / 100,
                child: Container(
                  decoration: BoxDecoration(
                    color: result.isSelected
                        ? AppColors.brand
                        : AppColors.brandLight,
                    borderRadius: BorderRadius.circular(AppRadius.xs),
                  ),
                ),
              ),
            ),
            SizedBox(height: 4),
            Text(
              '${result.votes} votes',
              style: AppTextStyles.bodyXSmall.copyWith(
                color: AppColors.onSurfaceSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPollStats() {
    return Card(
      elevation: 0,
      color: AppColors.surfaceRaised,
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Poll Statistics',
              style: AppTextStyles.sectionHeadline,
            ),
            SizedBox(height: AppSpacing.md),
            // Most voted option
            Row(
              children: [
                Icon(
                  Icons.emoji_events,
                  color: AppColors.warning,
                  size: 20,
                ),
                SizedBox(width: 8),
                Text(
                  'Leading: ${_poll.options.reduce((a, b) => a.votes > b.votes ? a : b).text}',
                  style: AppTextStyles.bodyMedium,
                ),
                Spacer(),
                Text(
                  '${(_poll.getResults().firstWhere((r) => r.option.id == _poll.options.reduce((a, b) => a.votes > b.votes ? a : b).id).percentage)}%',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.warning,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            SizedBox(height: AppSpacing.md),
            // Voting participation
            Row(
              children: [
                Icon(
                  Icons.people,
                  color: AppColors.info,
                  size: 20,
                ),
                SizedBox(width: 8),
                Text(
                  'Participation Rate',
                  style: AppTextStyles.bodyMedium,
                ),
                Spacer(),
                Text(
                  'Active',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.success,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRelatedArticles() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Related Articles',
          style: AppTextStyles.sectionHeadline,
        ),
        SizedBox(height: AppSpacing.md),
        // Mock related articles
        ...[
          {
            'title': 'Cricket World Cup 2026: Preview and Predictions',
            'category': 'Sports',
            'readTime': '5 min read',
            'isBookmarked': false,
          },
          {
            'title': 'Team Analysis: India\'s Chances at World Cup',
            'category': 'Sports',
            'readTime': '7 min read',
            'isBookmarked': true,
          },
        ].map((article) {
          return Card(
            elevation: 0,
            color: AppColors.surfaceRaised,
            child: Padding(
              padding: EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: AppColors.surfacePressed,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.article,
                      color: AppColors.onSurfaceSecondary,
                    ),
                  ),
                  SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          article['title'] as String,
                          style: AppTextStyles.feedHeadline,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: 4),
                        Row(
                          children: [
                            Text(
                              article['category'] as String,
                              style: AppTextStyles.bodyXSmall.copyWith(
                                color: AppColors.brand,
                              ),
                            ),
                            SizedBox(width: AppSpacing.sm),
                            Text(
                              article['readTime'] as String,
                              style: AppTextStyles.bodyXSmall.copyWith(
                                color: AppColors.onSurfaceSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    (article['isBookmarked'] as bool)
                        ? Icons.bookmark
                        : Icons.bookmark_border,
                    color: (article['isBookmarked'] as bool)
                        ? AppColors.brand
                        : AppColors.onSurfaceSecondary,
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  void _voteForOption(String optionId) {
    if (_poll.isClosed || _poll.hasVoted) return;

    // H5: this page is run against in-memory mock data; there is no
    // pollRepository wired up yet. The old code unconditionally fired
    // ScaffoldMessenger with a fake "Vote recorded successfully!" which
    // would be a lie once the user looks at the network log.
    //
    // Behaviour is now: optimistically update the local state (which is
    // all we can do) and tell the user *exactly* what happened via an
    // honest warning-style SnackBar. When a real
    // `PollRepository.castVote(...)` lands, wire it before this fallback
    // and replace the warning with `AppSnackbar.success`.
    setState(() {
      _poll = _voteMutatedPoll(optionId);
    });
    AppSnackbar.show(
      context,
      message: 'Vote saved locally — sync pending (backend not wired)',
      type: AppSnackbarType.warning,
    );
  }

  Poll _voteMutatedPoll(String optionId) {
    return _poll.copyWith(
      userVote: optionId,
      options: _poll.options.map((option) {
        if (option.id == optionId) {
          return option.copyWith(votes: option.votes + 1);
        }
        return option;
      }).toList(),
      totalVotes: _poll.totalVotes + 1,
    );
  }

  String _getTimeRemaining() {
    final now = DateTime.now();
    final difference = _poll.expiresAt.difference(now);

    if (difference.inDays > 0) {
      return '${difference.inDays} days';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hours';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} minutes';
    } else {
      return 'Less than a minute';
    }
  }
}
