import 'dart:async';

import 'package:flutter/material.dart';

import '../../models/article_preview.dart';
import 'story_page.dart';

class FullStoryPage extends StatelessWidget {
  const FullStoryPage({
    super.key,
    required this.article,
    this.body,
    this.isLoadingBody = false,
    this.onBookmarkToggle,
    this.onReactToggle,
    this.onShareTap,
    this.onReadMoreTap,
    this.onMoreTap,
    this.onActionSheetTap,
    this.pageLabel,
    this.pageIndex,
    this.pageCount,
    this.expandedImage = false,
    this.readersCount,
    this.isLive = false,
  });

  final ArticlePreview article;
  final String? body;
  final bool isLoadingBody;
  final FutureOr<void> Function(bool nextValue)? onBookmarkToggle;
  final FutureOr<void> Function(bool nextValue)? onReactToggle;
  final FutureOr<void> Function()? onShareTap;
  final VoidCallback? onReadMoreTap;

  /// Retained for callers that still pass the legacy sheet action.
  final VoidCallback? onMoreTap;

  /// Opens the story action sheet (not interested / hide).
  final VoidCallback? onActionSheetTap;

  final String? pageLabel;
  final int? pageIndex;
  final int? pageCount;

  /// Retained for source compatibility. Phase 3 uses a fixed story image ratio.
  final bool expandedImage;
  final String? readersCount;
  final bool isLive;

  String get _resolvedBody => body ?? article.content ?? article.excerpt ?? '';

  @override
  Widget build(BuildContext context) {
    return StoryPage(
      article: article,
      body: _resolvedBody,
      isLoadingBody: isLoadingBody,
      pageIndex: pageIndex ?? 0,
      pageCount: pageCount ?? 1,
      onSaveToggle: onBookmarkToggle ?? (_) {},
      onReactToggle: onReactToggle ?? (_) {},
      onShare: onShareTap ?? () {},
      onReadMore: onReadMoreTap ?? onMoreTap ?? () {},
      onMore: onActionSheetTap,
    );
  }
}
