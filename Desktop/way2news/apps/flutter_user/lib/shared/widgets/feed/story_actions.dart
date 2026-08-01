import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/design_system/design_system.dart';
import '../../../l10n/app_localizations.dart';
import '../../models/article_preview.dart';

class StoryActions extends StatelessWidget {
  const StoryActions({
    super.key,
    required this.article,
    required this.onSaveToggle,
    required this.onReactToggle,
    required this.onShare,
    required this.onReadMore,
    this.onMore,
  });

  final ArticlePreview article;
  final FutureOr<void> Function(bool nextValue) onSaveToggle;
  final FutureOr<void> Function(bool nextValue) onReactToggle;
  final FutureOr<void> Function() onShare;
  final VoidCallback onReadMore;
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.semanticOf(context);
    final l10n = AppLocalizations.of(context);
    final textScale = MediaQuery.textScalerOf(context).scale(1);

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 360 || textScale > 1.3;
        final actions = [
          Expanded(
            child: _StoryActionButton(
              icon: article.isBookmarked
                  ? AppIcons.bookmarkFilled
                  : AppIcons.bookmark,
              label: article.isBookmarked ? 'Saved' : 'Save',
              semanticLabel:
                  article.isBookmarked ? 'Remove saved story' : 'Save story',
              selected: article.isBookmarked,
              onTap: () => onSaveToggle(!article.isBookmarked),
            ),
          ),
          Expanded(
            child: _StoryActionButton(
              icon: article.isLiked ? AppIcons.likeFilled : AppIcons.like,
              label: _reactionLabel(article),
              semanticLabel: article.isLiked ? 'Remove reaction' : 'React',
              selected: article.isLiked,
              onTap: () => onReactToggle(!article.isLiked),
            ),
          ),
          Expanded(
            child: _StoryActionButton(
              icon: AppIcons.share,
              label: 'Share',
              semanticLabel: 'Share story',
              onTap: onShare,
            ),
          ),
          if (onMore != null)
            _StoryActionButton(
              icon: AppIcons.more,
              label: '',
              semanticLabel: l10n?.feedMoreActionsSemantic ?? 'More actions',
              onTap: onMore!,
            ),
        ];

        return DecoratedBox(
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: AppRadius.card,
            border: Border.all(color: colors.divider, width: 0.5),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.xs,
            ),
            child: compact
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(children: actions),
                      const SizedBox(height: AppSpacing.xs),
                      AppButton.primary(
                        label: 'Read more',
                        icon: AppIcons.forward,
                        expand: true,
                        onPressed: onReadMore,
                      ),
                    ],
                  )
                : Row(
                    children: [
                      ...actions,
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: AppButton.primary(
                          label: 'Read more',
                          icon: AppIcons.forward,
                          expand: true,
                          onPressed: onReadMore,
                        ),
                      ),
                    ],
                  ),
          ),
        );
      },
    );
  }
}

class _StoryActionButton extends StatefulWidget {
  const _StoryActionButton({
    required this.icon,
    required this.label,
    required this.semanticLabel,
    required this.onTap,
    this.selected = false,
  });

  final IconData icon;
  final String label;
  final String semanticLabel;
  final FutureOr<void> Function() onTap;
  final bool selected;

  @override
  State<_StoryActionButton> createState() => _StoryActionButtonState();
}

class _StoryActionButtonState extends State<_StoryActionButton> {
  bool _busy = false;

  Future<void> _handleTap() async {
    if (_busy) return;
    HapticFeedback.lightImpact();
    setState(() => _busy = true);
    try {
      await widget.onTap();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.semanticOf(context);
    final foreground = widget.selected ? colors.primary : colors.textSecondary;
    final background =
        widget.selected ? colors.primaryContainer : Colors.transparent;

    return Semantics(
      button: true,
      toggled: widget.selected,
      label: widget.semanticLabel,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
        child: Material(
          color: background,
          borderRadius: AppRadius.button,
          child: InkWell(
            onTap: _busy ? null : _handleTap,
            borderRadius: AppRadius.button,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minWidth: AppTouchTarget.min,
                minHeight: AppTouchTarget.min,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(widget.icon, color: foreground, size: 21),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      widget.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.metadata.copyWith(
                        color: foreground,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

String _reactionLabel(ArticlePreview article) {
  final count = article.likeCount;
  if (count <= 0) return 'React';
  if (count >= 1000000) return '${(count / 1000000).toStringAsFixed(1)}M';
  if (count >= 1000) return '${(count / 1000).toStringAsFixed(1)}K';
  return '$count';
}
