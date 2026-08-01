import 'package:dio/dio.dart';
import '../error/exceptions.dart';
import '../error/failures.dart';

/// Maps [DioException] and API payloads to domain [Failure] types.
Failure mapDioExceptionToFailure(DioException error) {
  switch (error.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.connectionError:
      return const Failure.network();
    case DioExceptionType.badResponse:
      final statusCode = error.response?.statusCode;
      final message = _extractMessage(error.response?.data);
      if (statusCode != null) {
        return failureFromStatusCode(statusCode, message);
      }
      return Failure.unknown(message: message);
    case DioExceptionType.cancel:
      return const Failure.unknown(message: 'Request cancelled');
    case DioExceptionType.badCertificate:
      return const Failure.network(message: 'Invalid SSL certificate');
    case DioExceptionType.unknown:
      return Failure.unknown(message: error.message);
    case DioExceptionType.transformTimeout:
      return const Failure.network(message: 'Response transform timeout');
  }
}

AppException mapDioExceptionToException(DioException error) {
  final failure = mapDioExceptionToFailure(error);
  return switch (failure) {
    NetworkFailure(:final message) =>
      NetworkException(message ?? 'No internet connection'),
    UnauthorizedFailure(:final message) =>
      UnauthorizedException(message ?? 'Unauthorized'),
    ForbiddenFailure(:final message) =>
      ForbiddenException(message ?? 'Access denied'),
    NotFoundFailure(:final message) =>
      NotFoundException(message ?? 'Resource not found'),
    ValidationFailure(:final message, :final field) => ValidationException(
        message ?? 'Validation error',
        field: field,
      ),
    ConflictFailure(:final message) =>
      ConflictException(message ?? 'Resource already exists'),
    RateLimitFailure(:final message) =>
      RateLimitException(message ?? 'Too many requests'),
    ServerFailure(:final message) =>
      ServerException(message ?? 'Server error'),
    _ => ServerException(error.message ?? 'Unknown error'),
  };
}

String? _extractMessage(dynamic data) {
  if (data is Map<String, dynamic>) {
    if (data['message'] is String) return data['message'] as String;
    if (data['error'] is String) return data['error'] as String;
    if (data['data'] is Map && data['data']['message'] is String) {
      return data['data']['message'] as String;
    }
  }
  return null;
}
