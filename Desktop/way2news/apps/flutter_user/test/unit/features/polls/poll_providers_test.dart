import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_user/core/error/failures.dart';
import 'package:flutter_user/features/polls/presentation/providers/poll_providers.dart';

import 'fake_poll_repository.dart';

void main() {
  group('PollNotifier.load — status mapping', () {
    test('starts in loading, then success once the poll resolves', () async {
      final repo = FakePollRepository(poll: samplePoll());
      final notifier = PollNotifier('poll-1', repo);
      addTearDown(notifier.dispose);

      expect(notifier.state.status, PollLoadStatus.loading);

      await Future<void>.delayed(Duration.zero);

      expect(notifier.state.status, PollLoadStatus.success);
      expect(notifier.state.poll, isNotNull);
    });

    test('maps a NetworkFailure to offline', () async {
      final repo = FakePollRepository(
        getPollError: const Failure.network(message: 'no connection'),
      );
      final notifier = PollNotifier('poll-1', repo);
      addTearDown(notifier.dispose);

      await Future<void>.delayed(Duration.zero);

      expect(notifier.state.status, PollLoadStatus.offline);
    });

    test('maps a NotFoundFailure (missing/deleted poll) to empty', () async {
      final repo = FakePollRepository(
        getPollError: const Failure.notFound(message: 'Poll not found'),
      );
      final notifier = PollNotifier('poll-1', repo);
      addTearDown(notifier.dispose);

      await Future<void>.delayed(Duration.zero);

      expect(notifier.state.status, PollLoadStatus.empty);
    });

    test('maps a ServerFailure to serverError', () async {
      final repo = FakePollRepository(
        getPollError: const Failure.server(message: 'boom'),
      );
      final notifier = PollNotifier('poll-1', repo);
      addTearDown(notifier.dispose);

      await Future<void>.delayed(Duration.zero);

      expect(notifier.state.status, PollLoadStatus.serverError);
    });
  });

  group('PollNotifier.vote', () {
    test('optimistically flips isVoting, then applies the returned poll',
        () async {
      final repo = FakePollRepository(
        poll: samplePoll(),
        castVoteDelay: const Duration(milliseconds: 10),
      );
      final notifier = PollNotifier('poll-1', repo);
      addTearDown(notifier.dispose);
      await Future<void>.delayed(Duration.zero);

      final future = notifier.vote('opt-1');
      expect(notifier.state.isVoting, isTrue);

      final result = await future;

      expect(result, isTrue);
      expect(notifier.state.isVoting, isFalse);
      expect(notifier.state.poll!.userVoteOptionId, 'opt-1');
      expect(notifier.state.poll!.hasVoted, isTrue);
    });

    test(
        'does not call the repository again when re-voting for the same option (idempotent client-side)',
        () async {
      final repo = FakePollRepository(poll: samplePoll());
      final notifier = PollNotifier('poll-1', repo);
      addTearDown(notifier.dispose);
      await Future<void>.delayed(Duration.zero);

      await notifier.vote('opt-1');
      expect(repo.castVoteCalls, ['opt-1']);

      final second = await notifier.vote('opt-1');

      expect(second, isTrue);
      // Still just the one network call — the second vote() short-circuits.
      expect(repo.castVoteCalls, ['opt-1']);
    });

    test(
        'refuses to vote for a different option once already voted, without hitting the network',
        () async {
      final repo = FakePollRepository(
        poll: samplePoll(userVoteOptionId: 'opt-1'),
      );
      final notifier = PollNotifier('poll-1', repo);
      addTearDown(notifier.dispose);
      await Future<void>.delayed(Duration.zero);

      final result = await notifier.vote('opt-2');

      expect(result, isFalse);
      expect(repo.castVoteCalls, isEmpty);
    });

    test(
        'refuses to vote on a poll that is not votable, without hitting the network',
        () async {
      final repo = FakePollRepository(poll: samplePoll(isVotable: false));
      final notifier = PollNotifier('poll-1', repo);
      addTearDown(notifier.dispose);
      await Future<void>.delayed(Duration.zero);

      final result = await notifier.vote('opt-1');

      expect(result, isFalse);
      expect(repo.castVoteCalls, isEmpty);
    });

    test('surfaces a validation vote issue without discarding the loaded poll',
        () async {
      final repo = FakePollRepository(
        poll: samplePoll(),
        castVoteError: const Failure.validation(message: 'Invalid option'),
      );
      final notifier = PollNotifier('poll-1', repo);
      addTearDown(notifier.dispose);
      await Future<void>.delayed(Duration.zero);

      final result = await notifier.vote('opt-1');

      expect(result, isFalse);
      expect(notifier.state.voteIssue?.kind, PollVoteIssueKind.validation);
      // The already-loaded poll/results must still be visible — a failed
      // vote must not blank the screen.
      expect(notifier.state.poll, isNotNull);
    });

    test(
        'surfaces a conflict vote issue (already voted server-side) without discarding the poll',
        () async {
      final repo = FakePollRepository(
        poll: samplePoll(),
        castVoteError: const Failure.conflict(
          message: 'You have already voted in this poll',
        ),
      );
      final notifier = PollNotifier('poll-1', repo);
      addTearDown(notifier.dispose);
      await Future<void>.delayed(Duration.zero);

      await notifier.vote('opt-1');

      expect(notifier.state.voteIssue?.kind, PollVoteIssueKind.conflict);
      expect(notifier.state.poll, isNotNull);
    });

    test('surfaces an offline vote issue', () async {
      final repo = FakePollRepository(
        poll: samplePoll(),
        castVoteError: const Failure.network(message: 'offline'),
      );
      final notifier = PollNotifier('poll-1', repo);
      addTearDown(notifier.dispose);
      await Future<void>.delayed(Duration.zero);

      await notifier.vote('opt-1');

      expect(notifier.state.voteIssue?.kind, PollVoteIssueKind.offline);
    });

    test('surfaces a server vote issue', () async {
      final repo = FakePollRepository(
        poll: samplePoll(),
        castVoteError: const Failure.server(message: 'boom'),
      );
      final notifier = PollNotifier('poll-1', repo);
      addTearDown(notifier.dispose);
      await Future<void>.delayed(Duration.zero);

      await notifier.vote('opt-1');

      expect(notifier.state.voteIssue?.kind, PollVoteIssueKind.server);
    });

    test('ignores a second vote tap while the first is still in flight',
        () async {
      final repo = FakePollRepository(
        poll: samplePoll(),
        castVoteDelay: const Duration(milliseconds: 20),
      );
      final notifier = PollNotifier('poll-1', repo);
      addTearDown(notifier.dispose);
      await Future<void>.delayed(Duration.zero);

      final first = notifier.vote('opt-1');
      final second = await notifier.vote('opt-2');

      expect(second, isFalse);
      await first;
      expect(repo.castVoteCalls, ['opt-1']);
    });
  });
}
