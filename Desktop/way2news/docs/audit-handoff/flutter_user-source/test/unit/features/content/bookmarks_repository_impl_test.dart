import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dio/dio.dart';
import 'package:flutter_user/core/features/content/data/bookmarks_repository_impl.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('BookmarksRepositoryImpl', () {
    late BookmarksRepositoryImpl repository;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      repository = BookmarksRepositoryImpl(prefs, Dio());
    });

    test('starts empty and toggles bookmark state', () async {
      expect(repository.getBookmarkedIds(), isEmpty);
      expect(repository.isBookmarked('art-001'), isFalse);

      await repository.toggleBookmark('art-001');
      expect(repository.isBookmarked('art-001'), isTrue);
      expect(repository.getBookmarkedIds(), {'art-001'});

      await repository.toggleBookmark('art-001');
      expect(repository.isBookmarked('art-001'), isFalse);
      expect(repository.getBookmarkedIds(), isEmpty);
    });

    test('returns bookmarked articles from sample catalog', () async {
      await repository.toggleBookmark('art-001');
      final result = await repository.getBookmarkedArticles();

      result.fold((_) => fail('expected bookmarked articles'), (articles) {
        expect(articles, hasLength(1));
        expect(articles.first.id, 'art-001');
        expect(articles.first.isBookmarked, isTrue);
      });
    });
  });
}
