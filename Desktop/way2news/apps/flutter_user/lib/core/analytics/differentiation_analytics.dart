import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../network/dio_client.dart';

/// Fire-and-forget analytics for the Phase 1 differentiation features
/// (Trust Card, Why This Story, Local Impact).
///
/// Design guarantees:
/// - Never throws and never blocks the UI: callers invoke [trackEvent]
///   synchronously and continue immediately; the network call runs detached
///   and swallows every error.
/// - Privacy-preserving by construction: only the small, non-identifying set
///   of fields wired below is ever sent. Callers must not pass full article
///   text, emails, auth tokens, precise GPS, sensitive interest names, or raw
///   personalization scores in [eventData].
class DifferentiationAnalytics {
  const DifferentiationAnalytics(this._dio);

  final Dio _dio;

  static const _endpoint = '/events/differentiation';

  /// Records a differentiation interaction. Returns immediately; the POST is
  /// dispatched in the background and any failure is silently ignored so
  /// analytics can never degrade the reading experience.
  void trackEvent(
    String eventType, {
    String? articleId,
    String? sessionId,
    Map<String, dynamic>? eventData,
  }) {
    if (eventType.isEmpty) return;
    // No await: fire-and-forget. `.catchError` guarantees no unhandled async
    // error escapes even if Dio rejects synchronously-scheduled work.
    _dio.post<void>(
      _endpoint,
      data: {
        'eventType': eventType,
        if (articleId != null && articleId.isNotEmpty) 'articleId': articleId,
        if (sessionId != null && sessionId.isNotEmpty) 'sessionId': sessionId,
        if (eventData != null && eventData.isNotEmpty) 'eventData': eventData,
      },
    ).catchError((Object _) => Response<void>(
          requestOptions: RequestOptions(path: _endpoint),
        ));
  }
}

final differentiationAnalyticsProvider =
    Provider<DifferentiationAnalytics>((ref) {
  return DifferentiationAnalytics(ref.watch(dioProvider));
});
