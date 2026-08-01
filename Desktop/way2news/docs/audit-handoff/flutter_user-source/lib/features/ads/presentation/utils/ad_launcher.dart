import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/utils/safe_navigator.dart';

/// Centralized helper for ad tap-throughs.
///
/// Every ad widget should funnel its `onAdTapped` callback through
/// [AdLauncher.open]. That keeps three things consistent across the app:
///
/// 1. **Validation** — refuse to launch empty or non-http(s) schemes.
/// 2. **External-app mode** — open in the browser rather than in-app so the
///    user keeps their place in the feed when they return.
/// 3. **Logging** — one line per tap gives us a reliable metric for ad CTR.
abstract final class AdLauncher {
  AdLauncher._();

  /// Opens [targetUrl] in an external application.
  ///
  /// Returns `true` if the URL was accepted by the platform, `false`
  /// otherwise (and logs why). Pass the host widget's [BuildContext] so the
  /// call is skipped when the screen has already been disposed.
  static Future<bool> open(
    BuildContext context,
    String targetUrl,
  ) async {
    if (targetUrl.isEmpty) {
      _log('skip: empty url');
      return false;
    }

    final uri = Uri.tryParse(targetUrl);
    if (uri == null || (uri.scheme != 'http' && uri.scheme != 'https')) {
      _log('skip: bad scheme ($targetUrl)');
      return false;
    }

    final ok = await SafeNavigator.launchUri(context, uri);
    if (!ok) {
      _log('launch failed: $targetUrl');
    }
    return ok;
  }

  static void _log(String message) {
    if (kDebugMode) {
      debugPrint('[AdLauncher] $message');
    }
  }
}
