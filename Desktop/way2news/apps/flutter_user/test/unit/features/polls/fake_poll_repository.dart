import 'package:flutter_user/core/error/failures.dart';
import 'package:flutter_user/core/error/typedefs.dart';
import 'package:flutter_user/features/polls/domain/models/poll.dart';
import 'package:flutter_user/features/polls/domain/repositories/poll_repository.dart';

class FakePollRepository implements PollRepository {
  FakePollRepository({
    this.poll,
    this.getPollError,
    this.castVoteError,
    this.castVoteDelay = Duration.zero,
  });

  Poll? poll;
  Failure? getPollError;
  Failure? castVoteError;
  Duration castVoteDelay;

  final List<String> getPollCalls = [];
  final List<String> castVoteCalls = [];

  @override
  ResultFuture<Poll> getPoll(String pollId) async {
    getPollCalls.add(pollId);
    if (getPollError != null) return Left(getPollError!);
    return Right(poll!);
  }

  @override
  ResultFuture<Poll> castVote(String pollId, String optionId) async {
    castVoteCalls.add(optionId);
    if (castVoteDelay > Duration.zero) {
      await Future<void>.delayed(castVoteDelay);
    }
    if (castVoteError != null) return Left(castVoteError!);
    final updated = poll!.copyWith(
      userVoteOptionId: optionId,
      totalVotes: poll!.totalVotes + 1,
      options: poll!.options
          .map((o) => o.id == optionId ? o.copyWith(votes: o.votes + 1) : o)
          .toList(),
    );
    poll = updated;
    return Right(updated);
  }
}

Poll samplePoll({
  bool isVotable = true,
  String? userVoteOptionId,
  PollStatus status = PollStatus.active,
}) {
  return Poll(
    id: 'poll-1',
    question: 'Who will win?',
    options: const [
      PollOption(id: 'opt-1', text: 'India', votes: 3, percentage: 75),
      PollOption(id: 'opt-2', text: 'Australia', votes: 1, percentage: 25),
    ],
    totalVotes: 4,
    userVoteOptionId: userVoteOptionId,
    status: status,
    isVotable: isVotable,
    category: 'Sports',
  );
}
