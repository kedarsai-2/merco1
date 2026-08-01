import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_user/core/error/failures.dart';

void main() {
  group('failureFromStatusCode', () {
    test('maps common HTTP statuses', () {
      expect(failureFromStatusCode(400), isA<ValidationFailure>());
      expect(failureFromStatusCode(401), isA<UnauthorizedFailure>());
      expect(failureFromStatusCode(403), isA<ForbiddenFailure>());
      expect(failureFromStatusCode(404), isA<NotFoundFailure>());
      expect(failureFromStatusCode(409), isA<ConflictFailure>());
      expect(failureFromStatusCode(422), isA<ValidationFailure>());
      expect(failureFromStatusCode(429), isA<RateLimitFailure>());
      expect(failureFromStatusCode(500), isA<ServerFailure>());
      expect(failureFromStatusCode(418), isA<UnknownFailure>());
    });

    test('preserves message when provided', () {
      final failure = failureFromStatusCode(404, 'Article missing');
      expect(failure, const Failure.notFound(message: 'Article missing'));
    });
  });
}
