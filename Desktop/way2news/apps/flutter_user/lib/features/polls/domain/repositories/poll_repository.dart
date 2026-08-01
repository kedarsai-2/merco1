import '../../../../core/error/typedefs.dart';
import '../models/poll.dart';

abstract interface class PollRepository {
  /// Fetches a poll with server-computed vote totals/percentages. When the
  /// caller is authenticated, includes their own vote (if any) — never any
  /// other user's.
  ResultFuture<Poll> getPoll(String pollId);

  /// Casts (or safely re-submits) a vote for [optionId]. The backend
  /// enforces one vote per user per poll, idempotent duplicate submission,
  /// and option/poll validity — this call is a thin passthrough.
  ResultFuture<Poll> castVote(String pollId, String optionId);
}
