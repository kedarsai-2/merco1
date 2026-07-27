import 'package:freezed_annotation/freezed_annotation.dart';

part 'failures.freezed.dart';

/// Failure types matching the API error codes documented in the backend spec.
@freezed
class Failure with _$Failure {
  const factory Failure.server({String? message, String? code}) = ServerFailure;
  const factory Failure.network({String? message}) = NetworkFailure;
  const factory Failure.unauthorized({String? message}) = UnauthorizedFailure;
  const factory Failure.forbidden({String? message}) = ForbiddenFailure;
  const factory Failure.notFound({String? message}) = NotFoundFailure;
  const factory Failure.validation({
    String? message,
    String? field,
  }) = ValidationFailure;
  const factory Failure.conflict({String? message}) = ConflictFailure;
  const factory Failure.rateLimit({String? message}) = RateLimitFailure;
  const factory Failure.cache({String? message}) = CacheFailure;
  const factory Failure.mfaRequired({
    required String mfaToken,
    required List<String> methods,
  }) = MfaRequiredFailure;
  const factory Failure.refreshTokenExpired() = RefreshTokenExpiredFailure;
  const factory Failure.unknown({String? message}) = UnknownFailure;
}

/// Converts a raw HTTP status code to a [Failure] type.
Failure failureFromStatusCode(int statusCode, [String? message]) {
  return switch (statusCode) {
    400 => Failure.validation(message: message),
    401 => Failure.unauthorized(message: message),
    403 => Failure.forbidden(message: message),
    404 => Failure.notFound(message: message),
    409 => Failure.conflict(message: message),
    422 => Failure.validation(message: message),
    429 => Failure.rateLimit(message: message),
    500 || 502 || 503 => Failure.server(message: message),
    _ => Failure.unknown(message: message ?? 'Unknown error'),
  };
}
