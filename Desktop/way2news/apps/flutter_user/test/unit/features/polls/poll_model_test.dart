import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_user/features/polls/domain/models/poll.dart';

Map<String, dynamic> _json({
  String status = 'active',
  bool isVotable = true,
  String? userVote,
  List<Map<String, dynamic>>? options,
  int totalVotes = 4,
}) {
  return {
    'id': 'poll-1',
    'question': 'Who will win?',
    'category': 'Sports',
    'status': status,
    'isVotable': isVotable,
    'userVote': userVote,
    'totalVotes': totalVotes,
    'options': options ??
        [
          {'id': 'opt-1', 'text': 'India', 'votes': 3, 'percentage': 75.0},
          {'id': 'opt-2', 'text': 'Australia', 'votes': 1, 'percentage': 25.0},
        ],
  };
}

void main() {
  group('Poll.fromJson', () {
    test('parses options, totals, and status from the backend contract', () {
      final poll = Poll.fromJson(_json());

      expect(poll.id, 'poll-1');
      expect(poll.question, 'Who will win?');
      expect(poll.category, 'Sports');
      expect(poll.status, PollStatus.active);
      expect(poll.totalVotes, 4);
      expect(poll.options, hasLength(2));
      expect(poll.options.first.votes, 3);
      expect(poll.options.first.percentage, 75.0);
    });

    test('defaults userVoteOptionId to null when the field is absent', () {
      final poll = Poll.fromJson(_json());

      expect(poll.hasVoted, isFalse);
      expect(poll.userVoteOptionId, isNull);
    });

    test('surfaces the caller\'s own vote when present', () {
      final poll = Poll.fromJson(_json(userVote: 'opt-1'));

      expect(poll.hasVoted, isTrue);
      expect(poll.userVoteOptionId, 'opt-1');
    });

    test('maps an unrecognized status string to draft rather than throwing',
        () {
      final poll = Poll.fromJson(_json(status: 'weird'));

      expect(poll.status, PollStatus.draft);
    });

    test('trusts the server-computed isVotable flag rather than deriving it',
        () {
      final open = Poll.fromJson(_json(status: 'active', isVotable: true));
      final closed = Poll.fromJson(_json(status: 'active', isVotable: false));

      expect(open.isVotable, isTrue);
      expect(closed.isVotable, isFalse);
    });
  });

  group('Poll.canVote', () {
    test('is true only when votable and the user has not already voted', () {
      final votable = Poll.fromJson(_json(isVotable: true, userVote: null));
      final alreadyVoted =
          Poll.fromJson(_json(isVotable: true, userVote: 'opt-1'));
      final notVotable = Poll.fromJson(_json(isVotable: false, userVote: null));

      expect(votable.canVote, isTrue);
      expect(alreadyVoted.canVote, isFalse);
      expect(notVotable.canVote, isFalse);
    });
  });

  group('Poll.isClosed', () {
    test('reflects only the explicit closed status', () {
      final closed = Poll.fromJson(_json(status: 'closed', isVotable: false));
      final draft = Poll.fromJson(_json(status: 'draft', isVotable: false));

      expect(closed.isClosed, isTrue);
      expect(draft.isClosed, isFalse);
    });
  });
}
