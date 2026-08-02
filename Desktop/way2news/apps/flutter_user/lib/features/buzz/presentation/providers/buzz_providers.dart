import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/features/content/presentation/providers/content_providers.dart';
import '../../../../shared/models/article_preview.dart';

/// Buzz is the entertainment/viral vertical, served by the existing category
/// feed under the `buzz` slug. Returns an empty list on failure so the page
/// can present an empty state rather than an error for a not-yet-seeded slug.
final buzzFeedProvider = FutureProvider<List<ArticlePreview>>((ref) async {
  final result =
      await ref.watch(contentRepositoryProvider).getFeed(categorySlug: 'buzz');
  return result.fold((_) => const [], (articles) => articles);
});
