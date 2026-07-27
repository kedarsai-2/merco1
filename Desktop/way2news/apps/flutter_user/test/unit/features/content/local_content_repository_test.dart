import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_user/core/features/content/data/local_content_repository.dart';

void main() {
  late LocalContentRepository repository;

  setUp(() {
    repository = LocalContentRepository();
  });

  group('LocalContentRepository', () {
    test('returns categories from sample catalog', () async {
      final result = await repository.getCategories();
      expect(result.isRight, isTrue);
      result.fold((_) => fail('expected categories'), (categories) {
        expect(categories, isNotEmpty);
        expect(categories.first.slug, isNotEmpty);
      });
    });

    test('paginates feed using cursor offsets', () async {
      final first = await repository.getFeed(limit: 2, cursor: '0');
      final second = await repository.getFeed(limit: 2, cursor: '2');

      first.fold((_) => fail('expected first page'), (page1) {
        second.fold((_) => fail('expected second page'), (page2) {
          expect(page1, hasLength(2));
          expect(page2, hasLength(2));
          expect(page1.first.id, isNot(page2.first.id));
        });
      });
    });

    test('filters feed by category slug', () async {
      final result =
          await repository.getFeed(categorySlug: 'sports', limit: 20);
      result.fold((_) => fail('expected sports feed'), (articles) {
        expect(articles, isNotEmpty);
        expect(articles.every((a) => a.categorySlug == 'sports'), isTrue);
      });
    });

    test('searches articles by title and category', () async {
      final result = await repository.searchArticles('cabinet');
      result.fold((_) => fail('expected search results'), (articles) {
        expect(articles, isNotEmpty);
      });
    });

    test('returns not found for unknown article id', () async {
      final result = await repository.getArticleById('missing-id');
      expect(result.isLeft, isTrue);
    });

    test('returns breaking headline when available', () {
      expect(repository.getBreakingHeadline(), isNotNull);
    });
  });
}
