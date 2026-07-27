/// Application-level exceptions mapped to API error codes from the backend.
sealed class AppException implements Exception {
  const AppException(this.message, [this.code]);
  final String message;
  final String? code;

  @override
  String toString() => 'AppException($code): $message';
}

class ServerException extends AppException {
  const ServerException(super.message, [super.code = 'SERVER_ERROR']);
}

class NetworkException extends AppException {
  const NetworkException([super.message = 'No internet connection']);
}

class UnauthorizedException extends AppException {
  const UnauthorizedException([super.message = 'Unauthorized']);
}

class ForbiddenException extends AppException {
  const ForbiddenException([super.message = 'Access denied']);
}

class NotFoundException extends AppException {
  const NotFoundException([super.message = 'Resource not found']);
}

class ValidationException extends AppException {
  const ValidationException(
    String message, {
    this.field,
    String code = 'VALIDATION_ERROR',
  }) : super(message, code);
  final String? field;
}

class ConflictException extends AppException {
  const ConflictException([super.message = 'Resource already exists']);
}

class RateLimitException extends AppException {
  const RateLimitException(
      [super.message = 'Too many requests. Please try again later.']);
}

class CacheException extends AppException {
  const CacheException([super.message = 'Cache error']);
}

class MfaRequiredException extends AppException {
  MfaRequiredException({
    required this.mfaToken,
    required List<String> methods,
  })  : mfaMethods = methods,
        super('MFA verification required', 'MFA_REQUIRED');
  final String mfaToken;
  final List<String> mfaMethods;
}

class RefreshTokenExpiredException extends AppException {
  const RefreshTokenExpiredException()
      : super('Refresh token expired', 'REFRESH_TOKEN_EXPIRED');
}
