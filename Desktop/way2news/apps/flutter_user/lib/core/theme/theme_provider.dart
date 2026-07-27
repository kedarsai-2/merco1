import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../storage/storage_providers.dart';

/// Theme mode provider — persists choice via SharedPreferences.
final themeModeProvider =
    StateNotifierProvider<ThemeModeNotifier, ThemeMode>((ref) {
  final prefs = ref.watch(preferencesStorageProvider);
  return ThemeModeNotifier(prefs);
});

class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  ThemeModeNotifier(this._prefs) : super(_prefs.themeMode) {
    _prefs.setThemeMode(state);
  }

  final PreferencesStorage _prefs;

  void setMode(ThemeMode mode) {
    state = mode;
    _prefs.setThemeMode(mode);
  }
}
