import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_client.dart';
import '../../../../core/storage/storage_providers.dart';

/// The twelve zodiac signs, slug + display label. Slugs match the backend
/// articles.zodiac_sign allow-list.
const zodiacSigns = <(String slug, String label)>[
  ('aries', 'Aries'),
  ('taurus', 'Taurus'),
  ('gemini', 'Gemini'),
  ('cancer', 'Cancer'),
  ('leo', 'Leo'),
  ('virgo', 'Virgo'),
  ('libra', 'Libra'),
  ('scorpio', 'Scorpio'),
  ('sagittarius', 'Sagittarius'),
  ('capricorn', 'Capricorn'),
  ('aquarius', 'Aquarius'),
  ('pisces', 'Pisces'),
];

@immutable
class HoroscopeReading {
  const HoroscopeReading({
    required this.title,
    required this.body,
    this.publishedAt,
  });

  final String title;
  final String body;
  final DateTime? publishedAt;
}

/// The user's saved zodiac sign (device-local; also synced to the backend
/// preference when signed in).
final selectedZodiacProvider = StateProvider<String?>(
    (ref) => ref.watch(preferencesStorageProvider).zodiacSign);

/// Today's reading for a sign, delivered through the articles system
/// (horoscope category + zodiac_sign filter). Returns null when nothing is
/// published for the sign — the UI shows an "unavailable" state, never a
/// fabricated prediction.
final horoscopeReadingProvider =
    FutureProvider.family<HoroscopeReading?, String>((ref, sign) async {
  final dio = ref.watch(dioProvider);
  final response = await dio.get<dynamic>(
    '/articles',
    queryParameters: {
      'categorySlug': 'horoscope',
      'zodiacSign': sign,
      'status': 'published',
      'limit': '1',
    },
  );

  final articles = _extractArticles(response.data);
  if (articles.isEmpty) return null;
  final first = articles.first;
  return HoroscopeReading(
    title: first['title']?.toString() ?? '',
    body: (first['content'] ?? first['excerpt'] ?? '').toString(),
    publishedAt: DateTime.tryParse(first['publishedAt']?.toString() ?? ''),
  );
});

List<Map<String, dynamic>> _extractArticles(dynamic data) {
  if (data is List) return data.whereType<Map<String, dynamic>>().toList();
  if (data is Map && data['articles'] is List) {
    return (data['articles'] as List)
        .whereType<Map<String, dynamic>>()
        .toList();
  }
  if (data is Map && data['data'] is List) {
    return (data['data'] as List).whereType<Map<String, dynamic>>().toList();
  }
  return const [];
}
