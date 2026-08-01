import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_user/core/error/failure_user_message.dart';
import 'package:flutter_user/core/error/failures.dart';

void main() {
  group('FailureUserMessage', () {
    test('uses API message when present', () {
      const failure = ValidationFailure(message: 'Email is required');
      expect(failure.userMessage, 'Email is required');
    });

    test('falls back when message is empty', () {
      const failure = NetworkFailure();
      expect(failure.userMessage, contains('internet'));
    });

    test('never exposes Failure.toString style text', () {
      const failure = UnknownFailure(message: 'Failure.unknown(message: raw)');
      expect(failure.userMessage, isNot(contains('Failure.')));
      expect(failure.userMessage, 'Something went wrong. Please try again.');
    });

    test('userTitle is stable per type', () {
      expect(const NetworkFailure().userTitle, 'No connection');
      expect(const UnauthorizedFailure().userTitle, 'Sign in required');
    });
  });
}
