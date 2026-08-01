import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_user/core/features/content/data/api_content_repository.dart';

void main() {
  late Dio dio;
  late _ScriptedAdapter adapter;
  late ApiContentRepository repo;

  setUp(() {
    adapter = _ScriptedAdapter();
    dio = Dio(BaseOptions(baseUrl: 'http://api.local'))
      ..httpClientAdapter = adapter;
    repo = ApiContentRepository(dio);
  });

  group('markNotificationRead', () {
    test('POSTs to /notifications/:id/read and succeeds', () async {
      adapter.respond('{}', 200);

      final result = await repo.markNotificationRead('n1');

      expect(adapter.lastRequest!.method, 'POST');
      expect(adapter.lastRequest!.path, '/notifications/n1/read');
      expect(result.isRight, isTrue);
    });

    test('maps a 404 (deleted/unknown/foreign notification) to a Left',
        () async {
      adapter.respond('{"message":"Notification n1 not found"}', 404);

      final result = await repo.markNotificationRead('n1');

      expect(result.isLeft, isTrue);
    });

    test('repeating the call is idempotent — both calls succeed', () async {
      adapter.respond('{}', 200);

      final first = await repo.markNotificationRead('n1');
      final second = await repo.markNotificationRead('n1');

      expect(first.isRight, isTrue);
      expect(second.isRight, isTrue);
      expect(adapter.requestCount, 2);
    });
  });

  group('markAllNotificationsRead', () {
    test('POSTs to /notifications/read-all and returns the updated count',
        () async {
      adapter.respond('{"updated":3}', 200);

      final result = await repo.markAllNotificationsRead();

      expect(adapter.lastRequest!.method, 'POST');
      expect(adapter.lastRequest!.path, '/notifications/read-all');
      result.fold(
        (_) => fail('expected success'),
        (updated) => expect(updated, 3),
      );
    });

    test('a repeat call with nothing left unread still succeeds with 0',
        () async {
      adapter.respond('{"updated":0}', 200);

      final result = await repo.markAllNotificationsRead();

      result.fold(
          (_) => fail('expected success'), (updated) => expect(updated, 0));
    });
  });

  group('getUnreadNotificationsCount', () {
    test('GETs /notifications/unread-count and returns the backend count',
        () async {
      adapter.respond('{"count":7}', 200);

      final result = await repo.getUnreadNotificationsCount();

      expect(adapter.lastRequest!.method, 'GET');
      expect(adapter.lastRequest!.path, '/notifications/unread-count');
      result.fold((_) => fail('expected success'), (count) => expect(count, 7));
    });

    test('maps a server failure to a Left rather than throwing', () async {
      adapter.respond('{"message":"boom"}', 500);

      final result = await repo.getUnreadNotificationsCount();

      expect(result.isLeft, isTrue);
    });
  });
}

class _ScriptedAdapter implements HttpClientAdapter {
  String _body = '{}';
  int _statusCode = 200;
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
