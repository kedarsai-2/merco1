import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_user/core/features/content/data/api_content_repository.dart';
import 'package:flutter_user/core/features/content/domain/entities/content_entities.dart';
import 'package:flutter_user/shared/models/article_preview.dart';

void main() {
  late _StubAdapter adapter;
  late ApiContentRepository repo;

  setUp(() {
    adapter = _StubAdapter();
    final dio = Dio(BaseOptions(baseUrl: 'http://api.local'))
      ..httpClientAdapter = adapter;
    repo = ApiContentRepository(dio);
  });

  group('ApiContentRepository — isLiked propagation', () {
    test('feed articles with isLiked: true from API surface as isLiked: true',
        () async {
      adapter.response = jsonEncode({
        'articles': [
          {
            'id': 'art-1',
            'title': 'Breaking news',
            'slug': 'breaking-news',
            'content': 'content body here',
            'categoryId': 'cat-1',
            'isLiked': true,
          }
        ]
      });

      final result = await repo.getFeed();
      expect(result.isRight, isTrue);
      final articles = result.fold((_) => <ArticlePreview>[], (r) => r);
      expect(articles, hasLength(1));
      expect(articles.first.isLiked, isTrue);
    });

    test('feed articles with isLiked: false from API surface as isLiked: false',
        () async {
      adapter.response = jsonEncode({
        'articles': [
          {
            'id': 'art-2',
            'title': 'Story two',
            'slug': 'story-two',
            'content': 'content body here',
            'categoryId': 'cat-1',
            'isLiked': false,
          }
        ]
      });

      final result = await repo.getFeed();
      final articles = result.fold((_) => <ArticlePreview>[], (r) => r);
      expect(articles.first.isLiked, isFalse);
    });

    test('feed articles with missing isLiked field default to false', () async {
      adapter.response = jsonEncode({
        'articles': [
          {
            'id': 'art-3',
            'title': 'Story three',
            'slug': 'story-three',
            'content': 'content body here',
            'categoryId': 'cat-1',
          }
        ]
      });

      final result = await repo.getFeed();
      final articles = result.fold((_) => <ArticlePreview>[], (r) => r);
      expect(articles.first.isLiked, isFalse);
    });

    test('getArticleById parses isLiked: true from article-detail response',
        () async {
      adapter.response = jsonEncode({
        'id': 'art-1',
        'title': 'Detail story',
        'slug': 'detail-story',
        'content': 'full content body for the article detail view',
        'categoryId': 'cat-1',
        'isLiked': true,
      });

      final result = await repo.getArticleById('art-1');
      expect(result.isRight, isTrue);
      final detail =
          result.fold((_) => throw StateError('no detail'), (r) => r);
      expect(detail.isLiked, isTrue);
    });

    test('getArticleById defaults isLiked to false when absent', () async {
      adapter.response = jsonEncode({
        'id': 'art-2',
        'title': 'Detail story two',
        'slug': 'detail-story-two',
        'content': 'full content body for the article detail view',
        'categoryId': 'cat-1',
      });

      final result = await repo.getArticleById('art-2');
      final detail =
          result.fold((_) => throw StateError('no detail'), (r) => r);
      expect(detail.isLiked, isFalse);
    });

    test('alternate liked field name is also recognised', () async {
      adapter.response = jsonEncode({
        'articles': [
          {
            'id': 'art-4',
            'title': 'Liked via liked field',
            'slug': 'liked-field',
            'content': 'some content',
            'categoryId': 'cat-1',
            'liked': true,
          }
        ]
      });

      final result = await repo.getFeed();
      final articles = result.fold((_) => <ArticlePreview>[], (r) => r);
      expect(articles.first.isLiked, isTrue);
    });

    test('SampleContentCatalog.toPreview preserves isLiked from ArticleDetail',
        () async {
      adapter.response = jsonEncode({
        'articles': [
          {
            'id': 'art-5',
            'title': 'Preview liked',
            'slug': 'preview-liked',
            'content': 'some content for preview test',
            'categoryId': 'cat-1',
            'isLiked': true,
          }
        ]
      });

      final result = await repo.getFeed();
      final articles = result.fold((_) => <ArticlePreview>[], (r) => r);
      expect(articles.first.isLiked, isTrue,
          reason: 'toPreview() must propagate isLiked from ArticleDetail');
    });

    test('ArticleDetail entity has isLiked field defaulting to false', () {
      const detail = ArticleDetail(
        id: 'test',
        title: 'Test',
        slug: 'test',
        content: 'content',
        categoryId: 'cat',
        categoryName: 'Category',
        categorySlug: 'category',
      );
      expect(detail.isLiked, isFalse);
    });

    test('ArticleDetail can be constructed with isLiked: true', () {
      const detail = ArticleDetail(
        id: 'test',
        title: 'Test',
        slug: 'test',
        content: 'content',
        categoryId: 'cat',
        categoryName: 'Category',
        categorySlug: 'category',
        isLiked: true,
      );
      expect(detail.isLiked, isTrue);
    });
  });
}

class _StubAdapter implements HttpClientAdapter {
  String response = '{}';

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return ResponseBody.fromString(
      response,
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
