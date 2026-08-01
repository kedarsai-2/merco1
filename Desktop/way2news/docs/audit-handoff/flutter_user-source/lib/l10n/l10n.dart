import 'package:flutter/material.dart';

/// Supported locales for Way2News regional news platform.
abstract final class AppL10n {
  AppL10n._();

  static const Locale english = Locale('en');
  static const Locale hindi = Locale('hi');
  static const Locale tamil = Locale('ta');
  static const Locale telugu = Locale('te');
  static const Locale bengali = Locale('bn');
  static const Locale marathi = Locale('mr');
  static const Locale kannada = Locale('kn');
  static const Locale malayalam = Locale('ml');

  static const List<Locale> supportedLocales = [
    english,
  ];

  static const Map<String, String> languageNames = {
    'en': 'English',
    'hi': 'हिंदी',
    'ta': 'தமிழ்',
    'te': 'తెలుగు',
    'bn': 'বাংলা',
    'mr': 'मराठी',
    'kn': 'ಕನ್ನಡ',
    'ml': 'മലയാളം',
  };

  static String getLanguageName(String code) => languageNames[code] ?? code;
}
