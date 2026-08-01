import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../core/constants/api_constants.dart';
import 'mobile_services.dart';

/// Registers real FCM tokens after authentication and keeps rotations synced.
abstract final class DeviceTokenRegistrar {
  DeviceTokenRegistrar._();

  static StreamSubscription<String>? _refreshSubscription;

  static Future<void> registerIfConfigured(Dio dio) async {
    final token = await MobileServices.getToken();
    if (token == null || token.isEmpty) return;

    await _register(dio, token);
    _refreshSubscription ??= MobileServices.tokenRefreshes.listen(
      (refreshedToken) => _register(dio, refreshedToken),
    );
  }

  static Future<void> _register(Dio dio, String token) async {
    try {
      await dio.post(
        '${ApiConstants.me}/device-tokens',
        data: {
          'token': token,
          'platform': _platform,
        },
      );
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Device token registration skipped: $e');
      }
    }
  }

  static String get _platform {
    if (kIsWeb) return 'web';
    return switch (defaultTargetPlatform) {
      TargetPlatform.android => 'android',
      TargetPlatform.iOS => 'ios',
      _ => 'unknown',
    };
  }
}
