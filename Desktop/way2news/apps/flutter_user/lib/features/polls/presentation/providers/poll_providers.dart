import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/error/failure_user_message.dart';
import '../../../../core/network/dio_client.dart';
import '../../data/api_poll_repository.dart';
import '../../domain/models/poll.dart';
import '../../domain/repositories/poll_repository.dart';

final pollRepositoryProvider = Provider<PollRepository>((ref) {
  return ApiPollRepository(ref.watch(dioProvider));
});

/// Page-level load status. `empty` covers a poll that doesn't exist (or is
/// no longer available) — there is simply nothing to show, distinct from a
/// transient offline/server issue.
enum PollLoadStatus { loading, success, empty, offline, serverError }

enum PollVoteIssueKind { validation, conflict, offline, server }

class PollVoteIssue {
  const PollVoteIssue({required this.kind, required this.message});

  final PollVoteIssueKind kind;
  final String message;

  factory PollVoteIssue.fromFailure(Failure failure) {
    return PollVoteIssue(
      kind: switch (failure) {
        NetworkFailure() => PollVoteIssueKind.offline,
        ValidationFailure() => PollVoteIssueKind.validation,
        ConflictFailure() => PollVoteIssueKind.conflict,
        _ => PollVoteIssueKind.server,
      },
      message: failure.userMessage,
    );
  }
}

class PollState {
  const PollState({
    this.poll,
    this.status = PollLoadStatus.loading,
    this.loadErrorMessage,
    this.isVoting = false,
    this.voteIssue,
  });

  final Poll? poll;
  final PollLoadStatus status;
  final String? loadErrorMessage;
  final bool isVoting;
  final PollVoteIssue? voteIssue;

  PollState copyWith({
    Poll? poll,
    PollLoadStatus? status,
    String? loadErrorMessage,
    bool? isVoting,
    PollVoteIssue? voteIssue,
    bool clearVoteIssue = false,
  }) {
    return PollState(
      poll: poll ?? this.poll,
      status: status ?? this.status,
      loadErrorMessage: loadErrorMessage,
      isVoting: isVoting ?? this.isVoting,
      voteIssue: clearVoteIssue ? null : voteIssue ?? this.voteIssue,
    );
  }
}

final pollProvider =
    StateNotifierProvider.family<PollNotifier, PollState, String>(
        (ref, pollId) {
  return PollNotifier(pollId, ref.watch(pollRepositoryProvider));
});

class PollNotifier extends StateNotifier<PollState> {
  PollNotifier(this._pollId, this._repo)
      : super(const PollState(status: PollLoadStatus.loading)) {
    load();
  }

  final String _pollId;
  final PollRepository _repo;
  int _requestId = 0;

  Future<void> load() async {
    final requestId = ++_requestId;
    state = state.copyWith(
      status: PollLoadStatus.loading,
      clearVoteIssue: true,
    );
    final result = await _repo.getPoll(_pollId);
    if (!mounted || requestId != _requestId) return;
    result.fold(
      (failure) => state = PollState(
        status: _statusForLoadFailure(failure),
        loadErrorMessage: failure.userMessage,
      ),
      (poll) => state = PollState(poll: poll, status: PollLoadStatus.success),
    );
  }

  /// Casts a vote for [optionId]. Safe to call more than once: if the user
  /// already voted for this exact option, it's a client-side no-op (the
  /// server would also treat a resubmission as idempotent, but there's no
  /// reason to round-trip for it). Voting for a *different* option once
  /// already voted is rejected — this product doesn't support changing a
  /// vote — and is left for the server to enforce authoritatively.
  Future<bool> vote(String optionId) async {
    final current = state.poll;
    if (current == null || state.isVoting) return false;
    if (current.userVoteOptionId == optionId) return true;
    if (current.hasVoted || !current.isVotable) return false;

    state = state.copyWith(isVoting: true, clearVoteIssue: true);
    final result = await _repo.castVote(_pollId, optionId);
    if (!mounted) return false;
    return result.fold(
      (failure) {
        state = state.copyWith(
          isVoting: false,
          voteIssue: PollVoteIssue.fromFailure(failure),
        );
        return false;
      },
      (poll) {
        state = PollState(poll: poll, status: PollLoadStatus.success);
        return true;
      },
    );
  }

  PollLoadStatus _statusForLoadFailure(Failure failure) {
    return switch (failure) {
      NetworkFailure() => PollLoadStatus.offline,
      NotFoundFailure() => PollLoadStatus.empty,
      _ => PollLoadStatus.serverError,
    };
  }
}
