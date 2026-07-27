import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart' as ul;

/// Async-safe navigation primitives.
///
/// `BuildContext` becomes invalid once the State is disposed (e.g. when a
/// timer or future resolves after the screen is gone). Calling
/// `Navigator.of(context)` against a disposed context throws
/// "Looking up a deactivated widget's ancestor".
///
/// Always route navigation/snackbar/launches through these helpers.
abstract final class SafeNavigator {
  SafeNavigator._();

  /// Pushes [route] only if [context] is still mounted.
  ///
  /// Returns `null` when the context is no longer mounted — matching the
  /// signature of [Navigator.push] so call-sites can keep their `await`.
  static Future<T?> push<T>(BuildContext context, Route<T> route) async {
    if (!context.mounted) return null;
    return Navigator.of(context).push(route);
  }

  /// Pops only if the navigator is still mounted.
  static void pop<T>(BuildContext context, [T? result]) {
    if (!context.mounted) return;
    Navigator.of(context).pop(result);
  }

  /// Pops until the first route, gated on mounted state.
  static void popUntilFirst(BuildContext context) {
    if (!context.mounted) return;
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  /// Shows a snackbar only if [context] is still mounted.
  ///
  /// Use this from `setState`, async callbacks, or `Timer` callbacks — any
  /// place where a `BuildContext` may outlive the State.
  static void showSnackBar(
    BuildContext context,
    SnackBar snackBar,
  ) {
    if (!context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(snackBar);
  }

  /// Launches a URL via `url_launcher`, gating on the caller's mounted
  /// state first. Returns `false` when the launch was suppressed, the host
  /// cannot be reached, or the caller is gone.
  static Future<bool> launchUri(
    BuildContext context,
    Uri uri, {
    ul.LaunchMode mode = ul.LaunchMode.externalApplication,
  }) async {
    if (!context.mounted) return false;
    return ul.launchUrl(uri, mode: mode);
  }
}
