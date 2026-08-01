import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_user/features/polls/data/api_poll_repository.dart';

void main() {
  late Dio dio;
  late _ScriptedAdapter adapter;
  late ApiPollRepository repo;

  setUp(() {
    adapter = _ScriptedAdapter();
    dio = Dio(BaseOptions(baseUrl: 'http://api.local'))
      ..httpClientAdapter = adapter;
    repo = ApiPollRepository(dio);
  });

  group('getPoll', () {
    test('GETs /polls/:id and parses the poll', () async {
      adapter.respond(
        '{"id":"poll-1","question":"Who wins?","status":"active",'
        '"isVotable":true,"totalVotes":2,"options":['
        '{"id":"opt-1","text":"India","votes":2,"percentage":100.0}]}',
        200,
      );

      final result = await repo.getPoll('poll-1');

      expect(adapter.lastRequest!.method, 'GET');
      expect(adapter.lastRequest!.path, '/polls/poll-1');
      result.fold(
        (_) => fail('expected success'),
        (poll) {
          expect(poll.id, 'poll-1');
          expect(poll.totalVotes, 2);
        },
      );
    });

    test('maps a 404 (missing poll) to a Left', () async {
      adapter.respond('{"message":"Poll poll-x not found"}', 404);

      final result = await repo.getPoll('poll-x');

      expect(result.isLeft, isTrue);
    });

    test('maps a connection error to a network Left rather than throwing',
        () async {
      adapter.throwOnFetch = true;

      final result = await repo.getPoll('poll-1');

      expect(result.isLeft, isTrue);
    });
  });

  group('castVote', () {
    test('POSTs the optionId to /polls/:id/votes', () async {
      adapter.respond(
        '{"id":"poll-1","question":"Who wins?","status":"active",'
        '"isVotable":true,"userVote":"opt-1","totalVotes":1,"options":['
        '{"id":"opt-1","text":"India","votes":1,"percentage":100.0}]}',
        200,
      );

      final result = await repo.castVote('poll-1', 'opt-1');

      expect(adapter.lastRequest!.method, 'POST');
      expect(adapter.lastRequest!.path, '/polls/poll-1/votes');
      expect(adapter.lastRequest!.data, {'optionId': 'opt-1'});
      result.fold(
        (_) => fail('expected success'),
        (poll) => expect(poll.userVoteOptionId, 'opt-1'),
      );
    });

    test('maps a 409 (already voted for a different option) to a Left',
        () async {
      adapter.respond('{"message":"You have already voted in this poll"}', 409);

      final result = await repo.castVote('poll-1', 'opt-2');

      expect(result.isLeft, isTrue);
    });

    test('maps a 400 (option not on this poll) to a Left', () async {
      adapter.respond(
        '{"message":"Selected option does not belong to this poll"}',
        400,
      );

      final result = await repo.castVote('poll-1', 'opt-from-elsewhere');

      expect(result.isLeft, isTrue);
    });

    test('resubmitting the same vote twice is idempotent — both succeed',
        () async {
      adapter.respond(
        '{"id":"poll-1","question":"Who wins?","status":"active",'
        '"isVotable":true,"userVote":"opt-1","totalVotes":1,"options":[]}',
        200,
      );

      final first = await repo.castVote('poll-1', 'opt-1');
      final second = await repo.castVote('poll-1', 'opt-1');

      expect(first.isRight, isTrue);
      expect(second.isRight, isTrue);
      expect(adapter.requestCount, 2);
    });
  });
}

class _ScriptedAdapter implements HttpClientAdapter {
  String _body = '{}';
  int _statusCode = 200;
  bool throwOnFetch = false;
  RequestOptions? lastRequest;
  int requestCount = 0;

  void respond(String body, int statusCode) {
    _body = body;
    _statusCode = statusCode;
  }

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requestCount++;
    lastRequest = options;
    if (throwOnFetch) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'connection refused',
      );
    }
    return ResponseBody.fromString(
      _body,
      _statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
