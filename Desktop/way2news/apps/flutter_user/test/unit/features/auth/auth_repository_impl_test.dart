import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_user/core/features/auth/data/datasources/auth_api_service.dart';
import 'package:flutter_user/core/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:flutter_user/core/storage/storage_providers.dart';

void main() {
  late Dio dio;
  late _ScriptedAdapter adapter;
  late AuthRepositoryImpl repository;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    adapter = _ScriptedAdapter();
    dio = Dio(BaseOptions(baseUrl: 'http://api.local'))
      ..httpClientAdapter = adapter;
    repository = AuthRepositoryImpl(
      apiService: AuthApiService(dio),
      tokenStorage: TokenStorage(
        FlutterSecureKeyValueStore(const FlutterSecureStorage()),
      ),
    );
  });

  test('updateProfile PATCHes /users/me with only the provided fields',
      () async {
    adapter.respondWith(jsonEncode({
      'id': 'u1',
      'email': 'user@test.com',
      'name': 'Test User',
      'interests': ['politics'],
      'preferredLanguages': ['te'],
      'district': 'Guntur',
      'state': 'Andhra Pradesh',
    }));

    final result = await repository.updateProfile(
      interests: ['politics'],
      preferredLanguages: ['te'],
      district: 'Guntur',
      state: 'Andhra Pradesh',
    );

    expect(adapter.lastRequest!.method, 'PATCH');
    expect(adapter.lastRequest!.path, '/users/me');
    expect(adapter.lastRequest!.data, {
      'interests': ['politics'],
      'preferredLanguages': ['te'],
      'district': 'Guntur',
      'state': 'Andhra Pradesh',
    });

    expect(result.isRight, isTrue);
    result.fold(
      (_) => fail('expected success'),
      (user) {
        expect(user.district, 'Guntur');
        expect(user.state, 'Andhra Pradesh');
        expect(user.interests, ['politics']);
      },
    );
  });

  test('updateProfile omits null fields from the request body entirely',
      () async {
    adapter.respondWith(jsonEncode({
      'id': 'u1',
      'email': 'user@test.com',
      'name': 'Test User',
    }));

    await repository.updateProfile(district: 'Guntur');

    expect(adapter.lastRequest!.data, {'district': 'Guntur'});
  });

  test('updateProfile maps a validation failure (400) to a Left', () async {
    adapter.respondWith(
      jsonEncode({'message': 'interests must contain a supported value'}),
      statusCode: 400,
    );

    final result = await repository.updateProfile(interests: ['not-real']);

    expect(result.isLeft, isTrue);
  });
}

class _ScriptedAdapter implements HttpClientAdapter {
  String _body = '{}';
  int _statusCode = 200;
  RequestOptions? lastRequest;

  void respondWith(String body, {int statusCode = 200}) {
    _body = body;
    _statusCode = statusCode;
  }

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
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
