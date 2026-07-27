import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_user/core/design_system/design_system.dart';
import 'package:flutter_user/core/theme/app_theme.dart';
import 'package:flutter_user/shared/models/article_preview.dart';
import 'package:flutter_user/shared/widgets/feed/news_card.dart';

void main() {
  const article = ArticlePreview(
    id: 'golden-001',
    title: 'Cabinet clears irrigation package for drought-hit districts',
    excerpt:
        'Special package targets canal repair and micro-irrigation support.',
    categoryName: 'Politics',
    categorySlug: 'politics',
    isBreaking: true,
    publishedAt: null,
  );

  Widget buildSubject() {
    return MaterialApp(
      theme: buildLightTheme(),
      home: Scaffold(
        backgroundColor: AppColors.surface,
        body: Center(
          child: SizedBox(
            width: 360,
            child: NewsCard(
              article: article,
              compact: true,
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('NewsCard golden — light theme', (tester) async {
    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(NewsCard),
      matchesGoldenFile('goldens/news_card_light.png'),
    );
  });

  testWidgets('NewsCard golden — dark theme', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildDarkTheme(),
        home: Scaffold(
          backgroundColor: AppColors.surfaceDark,
          body: Center(
            child: SizedBox(
              width: 360,
              child: NewsCard(article: article, compact: true),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(NewsCard),
      matchesGoldenFile('goldens/news_card_dark.png'),
    );
  });
}
