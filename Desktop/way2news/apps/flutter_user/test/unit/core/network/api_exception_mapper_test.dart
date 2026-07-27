import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_user/core/error/exceptions.dart';
import 'package:flutter_user/core/error/failures.dart';
import 'package:flutter_user/core/network/api_exception_mapper.dart';

void main() {
  group('mapDioExceptionToFailure', () {
    test('maps timeout errors to network failure', () {
      final failure = mapDioExceptionToFailure(
        DioException(
          requestOptions: RequestOptions(path: '/feed'),
          type: DioExceptionType.connectionTimeout,
        ),
      );
      expect(failure, isA<NetworkFailure>());
    });

    test('maps bad response using status code', () {
      final failure = mapDioExceptionToFailure(
        DioException(
          requestOptions: RequestOptions(path: '/articles/1'),
          type: DioExceptionType.badResponse,
          response: Response(
            requestOptions: RequestOptions(path: '/articles/1'),
            statusCode: 404,
            data: {'message': 'Article missing'},
          ),
        ),
      );
      expect(failure, const Failure.notFound(message: 'Article missing'));
    });

    test('maps cancelled requests to unknown failure', () {
      final failure = mapDioExceptionToFailure(
        DioException(
          requestOptions: RequestOptions(path: '/feed'),
          type: DioExceptionType.cancel,
        ),
      );
      expect(failure, const Failure.unknown(message: 'Request cancelled'));
    });
  });

  group('mapDioExceptionToException', () {
    test('converts unauthorized failure to unauthorized exception', () {
      final exception = mapDioExceptionToException(
        DioException(
          requestOptions: RequestOptions(path: '/me'),
          type: DioExceptionType.badResponse,
          response: Response(
            requestOptions: RequestOptions(path: '/me'),
            statusCode: 401,
            data: {'message': 'Token expired'},
          ),
        ),
      );
      expect(exception, isA<UnauthorizedException>());
      expect(exception.message, 'Token expired');
    });
  });
}
