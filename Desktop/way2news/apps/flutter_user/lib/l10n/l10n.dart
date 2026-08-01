import 'package:flutter/material.dart';

/// Supported locales for NexVaani regional news platform.
abstract final class AppL10n {
  AppL10n._();

  static const Locale english = Locale('en');
  static const Locale hindi = Locale('hi');
  static const Locale telugu = Locale('te');
  static const Locale tamil = Locale('ta');
  static const Locale kannada = Locale('kn');
  static const Locale malayalam = Locale('ml');
  static const Locale marathi = Locale('mr');
  static const Locale bengali = Locale('bn');
  static const Locale gujarati = Locale('gu');

  static const List<Locale> supportedLocales = [
    english,
    hindi,
    telugu,
    tamil,
    kannada,
    malayalam,
    marathi,
    bengali,
    gujarati,
  ];

  static const Map<String, String> languageNames = {
    'en': 'English',
    'hi': 'हिन्दी',
    'te': 'తెలుగు',
    'ta': 'தமிழ்',
    'kn': 'ಕನ್ನಡ',
    'ml': 'മലയാളം',
    'mr': 'मराठी',
    'bn': 'বাংলা',
    'gu': 'ગુજરાતી',
  };

  static String getLanguageName(String code) => languageNames[code] ?? code;
}
