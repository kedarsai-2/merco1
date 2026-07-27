import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_user/shared/models/article_preview.dart';
import 'package:flutter_user/shared/widgets/feed/news_card.dart';

void main() {
  const article = ArticlePreview(
    id: 'art-001',
    title: 'Cabinet clears irrigation package',
    excerpt: 'Special package targets drought-hit districts.',
    categoryName: 'Politics',
    categorySlug: 'politics',
    isBreaking: true,
    isBookmarked: false,
    publishedAt: null,
  );

  testWidgets('NewsCard renders headline and breaking tag', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: NewsCard(
            article: article,
            onBookmarkToggle: (_) {},
          ),
        ),
      ),
    );

    expect(find.text('Cabinet clears irrigation package'), findsOneWidget);
    expect(find.text('BREAKING'), findsOneWidget);
    expect(find.text('POLITICS'), findsOneWidget);
  });

  testWidgets('NewsCard invokes tap and bookmark callbacks', (tester) async {
    var tapped = false;
    var bookmarked = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: NewsCard(
            article: article,
            onTap: () => tapped = true,
            onBookmarkToggle: (value) => bookmarked = value,
          ),
        ),
      ),
    );

    await tester.tap(find.text('Cabinet clears irrigation package'));
    await tester.pump();
    expect(tapped, isTrue);

    await tester.tap(find.byType(IconButton));
    await tester.pump();
    expect(bookmarked, isTrue);
  });

  testWidgets('NewsCard compact mode hides excerpt', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: NewsCard(
            article: article,
            compact: true,
          ),
        ),
      ),
    );

    expect(find.text('Special package targets drought-hit districts.'),
        findsNothing);
  });
}
