import 'failures.dart';

/// User-facing copy for [Failure] — never expose `toString()` in UI.
extension FailureUserMessage on Failure {
  String get userMessage => map(
        server: (f) => _preferApi(
            f.message, 'Our servers are having trouble. Try again shortly.'),
        network: (f) => _preferApi(
          f.message,
          'No internet connection. Check your network and try again.',
        ),
        unauthorized: (f) =>
            _preferApi(f.message, 'Please sign in to continue.'),
        forbidden: (f) =>
            _preferApi(f.message, "You don't have access to this."),
        notFound: (f) =>
            _preferApi(f.message, "This story isn't available anymore."),
        validation: (f) =>
            _preferApi(f.message, 'Please check your input and try again.'),
        conflict: (f) =>
            _preferApi(f.message, 'This action conflicts with existing data.'),
        rateLimit: (f) =>
            _preferApi(f.message, 'Too many requests. Please wait a moment.'),
        cache: (f) => _preferApi(f.message, 'Local data is unavailable.'),
        mfaRequired: (_) => 'Additional verification is required.',
        refreshTokenExpired: (_) =>
            'Your session expired. Please sign in again.',
        unknown: (f) =>
            _preferApi(f.message, 'Something went wrong. Please try again.'),
      );

  String get userTitle => map(
        server: (_) => 'Server error',
        network: (_) => 'No connection',
        unauthorized: (_) => 'Sign in required',
        forbidden: (_) => 'Access denied',
        notFound: (_) => 'Not found',
        validation: (_) => 'Invalid input',
        conflict: (_) => 'Conflict',
        rateLimit: (_) => 'Slow down',
        cache: (_) => 'Storage error',
        mfaRequired: (_) => 'Verification required',
        refreshTokenExpired: (_) => 'Session expired',
        unknown: (_) => 'Something went wrong',
      );
}

String _preferApi(String? apiMessage, String fallback) {
  final trimmed = apiMessage?.trim();
  if (trimmed == null || trimmed.isEmpty) return fallback;
  if (trimmed.startsWith('Failure.')) return fallback;
  return trimmed;
}
