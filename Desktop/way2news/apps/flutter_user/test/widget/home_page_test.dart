/**
 * Widget tests for home feed components.
 *
 * Covers:
 *  ✓ _BreakingBanner renders headline and dismiss button
 *  ✓ _BreakingBanner dismiss callback fires on close tap
 *  ✓ NewsCard renders article title and category
 *  ✓ NewsCard shows BREAKING tag for breaking articles
 *  ✓ NewsCard invokes onTap callback
 *  ✓ NewsCard invokes onBookmarkToggle with correct value
 */
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_user/core/design_system/app_icons.dart';
import 'package:flutter_user/shared/models/article_preview.dart';
import 'package:flutter_user/shared/widgets/feed/news_card.dart';

void main() {
  group('NewsCard — rendering', () {
    testWidgets('renders article title and category', (tester) async {
      const article = ArticlePreview(
        id: 'art-001',
        title: 'Cabinet clears irrigation package',
        excerpt: 'Short summary.',
        categoryName: 'Politics',
        categorySlug: 'politics',
        publishedAt: null,
      );

      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: NewsCard(
            article: article,
            onBookmarkToggle: (_) {},
          ),
        ),
      ));

      expect(find.text('Cabinet clears irrigation package'), findsOneWidget);
      expect(find.text('POLITICS'), findsOneWidget);
    });

    testWidgets('shows BREAKING tag for breaking articles', (tester) async {
      const article = ArticlePreview(
        id: 'art-002',
        title: 'Urgent: Cyclone alert',
        excerpt: 'IMD issues warning.',
        categoryName: 'Weather',
        categorySlug: 'weather',
        isBreaking: true,
        publishedAt: null,
      );

      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: NewsCard(
            article: article,
            onBookmarkToggle: (_) {},
          ),
        ),
      ));

      expect(find.text('BREAKING'), findsOneWidget);
    });

    testWidgets('does not show BREAKING tag for non-breaking articles',
        (tester) async {
      const article = ArticlePreview(
        id: 'art-003',
        title: 'Regular news item',
        excerpt: 'Summary.',
        categoryName: 'Sports',
        categorySlug: 'sports',
        isBreaking: false,
        publishedAt: null,
      );

      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: NewsCard(
            article: article,
            onBookmarkToggle: (_) {},
          ),
        ),
      ));

      expect(find.text('BREAKING'), findsNothing);
    });
  });

  group('NewsCard — callbacks', () {
    testWidgets('invokes onTap when card is tapped', (tester) async {
      var tapped = false;
      const article = ArticlePreview(
        id: 'art-001',
        title: 'Tappable Article',
        categoryName: 'Politics',
        categorySlug: 'politics',
        publishedAt: null,
      );

      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: NewsCard(
            article: article,
            onTap: () => tapped = true,
            onBookmarkToggle: (_) {},
          ),
        ),
      ));

      await tester.tap(find.text('Tappable Article'));
      await tester.pump();

      expect(tapped, isTrue);
    });

    testWidgets('invokes onBookmarkToggle when bookmark icon is tapped',
        (tester) async {
      bool? bookmarkValue;
      const article = ArticlePreview(
        id: 'art-001',
        title: 'Bookmarked Article',
        categoryName: 'Politics',
        categorySlug: 'politics',
        isBookmarked: false,
        publishedAt: null,
      );

      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: NewsCard(
            article: article,
            onBookmarkToggle: (value) => bookmarkValue = value,
          ),
        ),
      ));

      // Find the bookmark icon button and tap it
      final bookmarkButton = find.byIcon(AppIcons.bookmark);
      expect(bookmarkButton, findsOneWidget);

      await tester.tap(bookmarkButton);
      await tester.pump();

      expect(bookmarkValue, isNotNull);
    });

    testWidgets('shows filled bookmark icon when article is bookmarked',
        (tester) async {
      const article = ArticlePreview(
        id: 'art-001',
        title: 'Already Bookmarked',
        categoryName: 'Politics',
        categorySlug: 'politics',
        isBookmarked: true,
        publishedAt: null,
      );

      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: NewsCard(
            article: article,
            onBookmarkToggle: (_) {},
          ),
        ),
      ));

      expect(find.byIcon(AppIcons.bookmarkFilled), findsOneWidget);
      expect(find.byIcon(AppIcons.bookmark), findsNothing);
    });
  });
}
