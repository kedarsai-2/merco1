import 'package:hive_flutter/hive_flutter.dart';
import '../constants/app_constants.dart';

/// Initialises Hive boxes used throughout the app.
/// Call during app startup before any providers are read.
Future<void> initHive() async {
  await Hive.initFlutter();

  // Register TypeAdapters here (e.g. HiveArticleAdapter) in Phase 8
  // Hive.registerAdapter(HiveArticleAdapter());
  // Hive.registerAdapter(HiveCategoryAdapter());

  await Hive.openBox(AppConstants.authBox);
  await Hive.openBox(AppConstants.articlesBox);
  await Hive.openBox(AppConstants.cacheBox);
  await Hive.openBox(AppConstants.preferencesBox);
}
