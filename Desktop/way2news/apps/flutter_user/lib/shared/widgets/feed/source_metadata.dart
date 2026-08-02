import 'package:flutter/material.dart';

import '../../../core/design_system/design_system.dart';
import '../../../core/features/content/domain/entities/content_entities.dart';
import '../../models/article_preview.dart';
import '../article/trust_indicator.dart';

class SourceMetadata extends StatelessWidget {
  const SourceMetadata({
    super.key,
    required this.article,
    this.showTrustIndicator = true,
  });

  final ArticlePreview article;
  final bool showTrustIndicator;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.semanticOf(context);
    final parts = <Widget>[];

    if (article.authorName?.isNotEmpty == true) {
      // Source name paired with a calm, state-driven trust marker. On the feed
      // card the indicator is display-only (tap opens detail, not the sheet)
      // so it never intercepts the page-flip gesture.
      parts.add(_SourceWithTrust(
        name: article.authorName!,
        state: showTrustIndicator ? article.verificationState : null,
      ));
    }
    if (article.locationName?.isNotEmpty == true) {
      parts.add(_MetadataItem(
        icon: AppIcons.location,
        label: article.locationName!,
      ));
    }
    if (article.publishedAt != null) {
      parts.add(_MetadataItem(
        icon: AppIcons.schedule,
        label: _relativeTime(article.publishedAt!),
      ));
    }

    return Semantics(
      label: _semanticLabel(),
      child: ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colors.surfaceSubtle,
            borderRadius: AppRadius.chip,
            border: Border.all(color: colors.divider, width: 0.5),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            child: Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: parts,
            ),
          ),
        ),
      ),
    );
  }

  String _semanticLabel() {
    final segments = <String>[];
    if (article.authorName?.isNotEmpty == true) {
      segments.add('Source ${article.authorName}');
    }
    if (article.locationName?.isNotEmpty == true) {
      segments.add('Location ${article.locationName}');
    }
    if (article.publishedAt != null) {
      segments.add('Published ${_relativeTime(article.publishedAt!)}');
    }
    return segments.join('. ');
  }
}

class _SourceWithTrust extends StatelessWidget {
  const _SourceWithTrust({required this.name, required this.state});

  final String name;
  final VerificationState? state;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.semanticOf(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(AppIcons.approve, size: 14, color: colors.textMuted),
        const SizedBox(width: AppSpacing.xxs),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 132),
          child: Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.metadata.copyWith(color: colors.textMuted),
          ),
        ),
        if (state != null) TrustIndicator(state: state!, size: 14),
      ],
    );
  }
}

class _MetadataItem extends StatelessWidget {
  const _MetadataItem({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.semanticOf(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: colors.textMuted),
        const SizedBox(width: AppSpacing.xxs),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 132),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.metadata.copyWith(color: colors.textMuted),
          ),
        ),
      ],
    );
  }
}

String _relativeTime(DateTime time) {
  final diff = DateTime.now().difference(time);
  if (diff.inMinutes < 1) return 'Just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
  if (diff.inHours < 24) return '${diff.inHours}h ago';
  return '${diff.inDays}d ago';
}
