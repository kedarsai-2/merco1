import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../domain/models/poll.dart';
import '../providers/poll_providers.dart';

class PollPage extends ConsumerWidget {
  final String pollId;

  const PollPage({
    super.key,
    required this.pollId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(pollProvider(pollId));
    final notifier = ref.read(pollProvider(pollId).notifier);

    ref.listen(pollProvider(pollId), (previous, next) {
      final issue = next.voteIssue;
      if (issue != null && issue != previous?.voteIssue) {
        AppSnackbar.show(
          context,
          message: issue.message,
          type: issue.kind == PollVoteIssueKind.conflict
              ? AppSnackbarType.warning
              : AppSnackbarType.error,
        );
      }
    });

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
          if (state.poll?.isClosed == true)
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
      body: _buildBody(context, state, notifier),
    );
  }

  Widget _buildBody(
    BuildContext context,
    PollState state,
    PollNotifier notifier,
  ) {
    switch (state.status) {
      case PollLoadStatus.loading:
        return const AppLoadingView(message: 'Loading poll');
      case PollLoadStatus.offline:
        return AppNetworkErrorView(onRetry: notifier.load);
      case PollLoadStatus.serverError:
        return AppErrorView(
          title: 'Poll unavailable',
          message: state.loadErrorMessage ??
              'Something went wrong. Please try again.',
          onRetry: notifier.load,
        );
      case PollLoadStatus.empty:
        return AppEmptyState(
          title: 'Poll not available',
          message: state.loadErrorMessage ??
              "This poll doesn't exist or is no longer available.",
          icon: Icons.how_to_vote_outlined,
        );
      case PollLoadStatus.success:
        final poll = state.poll!;
        return RefreshIndicator(
          onRefresh: notifier.load,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: AppSpacing.cardPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildPollHeader(poll),
                SizedBox(height: AppSpacing.lg),
                poll.canVote
                    ? _buildPollOptions(poll, state.isVoting, notifier)
                    : _buildPollResults(poll),
                SizedBox(height: AppSpacing.lg),
                _buildPollStats(poll),
              ],
            ),
          ),
        );
    }
  }

  Widget _buildPollHeader(Poll poll) {
    return Card(
      elevation: 0,
      color: AppColors.surfaceRaised,
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              poll.question,
              style: AppTextStyles.feedHeadline,
            ),
            SizedBox(height: AppSpacing.md),
            Row(
              children: [
                if (poll.category.isNotEmpty)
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
                      poll.category,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.brand,
                      ),
                    ),
                  ),
                SizedBox(width: AppSpacing.md),
                if (poll.isVotable && poll.closesAt != null)
                  Text(
                    'Expires in ${_timeRemaining(poll.closesAt!)}',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.warning,
                    ),
                  ),
                if (!poll.isVotable)
                  Text(
                    poll.status == PollStatus.draft
                        ? 'Voting opens soon'
                        : 'Poll closed',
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

  Widget _buildPollOptions(
    Poll poll,
    bool isVoting,
    PollNotifier notifier,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Cast your vote',
          style: AppTextStyles.sectionHeadline,
        ),
        SizedBox(height: AppSpacing.md),
        ...poll.options.map((option) {
          return _buildPollOption(option, isVoting, notifier);
        }),
      ],
    );
  }

  Widget _buildPollOption(
    PollOption option,
    bool isVoting,
    PollNotifier notifier,
  ) {
    return Card(
      elevation: 0,
      color: AppColors.surfaceRaised,
      child: InkWell(
        onTap: isVoting ? null : () => notifier.vote(option.id),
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
                child: isVoting
                    ? Padding(
                        padding: const EdgeInsets.all(4),
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.brand,
                        ),
                      )
                    : null,
              ),
              SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  option.text,
                  style: AppTextStyles.bodyMedium,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPollResults(Poll poll) {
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
              '${poll.totalVotes} votes',
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.onSurfaceSecondary,
              ),
            ),
          ],
        ),
        SizedBox(height: AppSpacing.md),
        ...poll.options.map((option) {
          return _buildPollResult(option, poll.userVoteOptionId == option.id);
        }),
      ],
    );
  }

  Widget _buildPollResult(PollOption option, bool isSelected) {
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
                    option.text,
                    style: AppTextStyles.bodyMedium,
                  ),
                ),
                Text(
                  '${option.percentage}%',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.brand,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            SizedBox(height: 8),
            Container(
              height: 8,
              decoration: BoxDecoration(
                color: AppColors.surfacePressed,
                borderRadius: BorderRadius.circular(AppRadius.xs),
              ),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: (option.percentage / 100).clamp(0.0, 1.0),
                child: Container(
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.brand : AppColors.brandLight,
                    borderRadius: BorderRadius.circular(AppRadius.xs),
                  ),
                ),
              ),
            ),
            SizedBox(height: 4),
            Text(
              '${option.votes} votes',
              style: AppTextStyles.bodyXSmall.copyWith(
                color: AppColors.onSurfaceSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPollStats(Poll poll) {
    final leading = poll.options.isEmpty
        ? null
        : poll.options.reduce((a, b) => a.votes > b.votes ? a : b);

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
            if (leading != null && poll.totalVotes > 0)
              Row(
                children: [
                  Icon(
                    Icons.emoji_events,
                    color: AppColors.warning,
                    size: 20,
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Leading: ${leading.text}',
                      style: AppTextStyles.bodyMedium,
                    ),
                  ),
                  Text(
                    '${leading.percentage}%',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.warning,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Icon(
                  poll.isVotable ? Icons.how_to_vote : Icons.lock_clock,
                  color: AppColors.info,
                  size: 20,
                ),
                SizedBox(width: 8),
                Text(
                  'Status',
                  style: AppTextStyles.bodyMedium,
                ),
                Spacer(),
                Text(
                  poll.isVotable ? 'Open for voting' : 'Not open for voting',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color:
                        poll.isVotable ? AppColors.success : AppColors.danger,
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

  String _timeRemaining(DateTime expiresAt) {
    final difference = expiresAt.difference(DateTime.now());
    if (difference.isNegative) return 'less than a minute';
    if (difference.inDays > 0) return '${difference.inDays} days';
    if (difference.inHours > 0) return '${difference.inHours} hours';
    if (difference.inMinutes > 0) return '${difference.inMinutes} minutes';
    return 'less than a minute';
  }
}
