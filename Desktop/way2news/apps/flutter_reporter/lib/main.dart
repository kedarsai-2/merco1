import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app.dart';
import 'core/storage/storage_providers.dart';

export 'app.dart';
export 'core/features/auth/auth_providers.dart';
export 'core/features/reporter/data/local_reporter_repository.dart';
export 'core/features/reporter/data/reporter_api_client.dart';
export 'core/features/reporter/domain/models.dart';
export 'core/features/reporter/presentation/reporter_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const ReporterApp(),
    ),
  );
}
