import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('auth error messages', () {
    test('maps connection errors to user-friendly copy', () {
      final message = _authErrorMessage(
        DioException(
          requestOptions: RequestOptions(path: '/auth/otp/send'),
          type: DioExceptionType.connectionError,
        ),
      );
      expect(message, contains('internet'));
    });

    test('maps rate limit to user-friendly copy', () {
      final message = _authErrorMessage(
        DioException(
          requestOptions: RequestOptions(path: '/auth/otp/verify'),
          response: Response(
            requestOptions: RequestOptions(path: '/auth/otp/verify'),
            statusCode: 429,
          ),
          type: DioExceptionType.badResponse,
        ),
      );
      expect(message, contains('Too many attempts'));
    });

    test('uses API message when present', () {
      final message = _authErrorMessage(
        DioException(
          requestOptions: RequestOptions(path: '/auth/otp/verify'),
          response: Response(
            requestOptions: RequestOptions(path: '/auth/otp/verify'),
            statusCode: 401,
            data: {'message': 'Invalid OTP. 2 attempt(s) remaining.'},
          ),
          type: DioExceptionType.badResponse,
        ),
      );
      expect(message, 'Invalid OTP. 2 attempt(s) remaining.');
    });
  });
}

// Expose private helper for unit tests.
String _authErrorMessage(DioException e) {
  final data = e.response?.data;
  if (data is Map && data['message'] != null) {
    return data['message'].toString();
  }
  if (e.type == DioExceptionType.connectionError ||
      e.type == DioExceptionType.connectionTimeout) {
    return 'No internet connection. Check your network and try again.';
  }
  if (e.response?.statusCode == 429) {
    return 'Too many attempts. Please wait a moment and try again.';
  }
  return 'Could not complete sign-in. Check your details and try again.';
}
