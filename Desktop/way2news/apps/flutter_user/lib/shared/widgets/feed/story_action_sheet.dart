import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/design_system/design_tokens.dart';
import '../../../core/design_system/app_icons.dart';
import '../../../l10n/app_localizations.dart';

/// Modal bottom sheet with story action options.
/// Fully theme-aware — adapts to light/dark mode.
class StoryActionSheet {
  static Future<void> show({
    required BuildContext context,
    required VoidCallback onBookmark,
    required bool isBookmarked,
    VoidCallback? onHide,
    VoidCallback? onWhyThisStory,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _SheetContent(
        onBookmark: onBookmark,
        isBookmarked: isBookmarked,
        onHide: onHide,
        onWhyThisStory: onWhyThisStory,
      ),
    );
  }
}

class _SheetContent extends StatelessWidget {
  const _SheetContent({
    required this.onBookmark,
    required this.isBookmarked,
    this.onHide,
    this.onWhyThisStory,
  });

  final VoidCallback onBookmark;
  final bool isBookmarked;
  final VoidCallback? onHide;
  final VoidCallback? onWhyThisStory;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface =
        isDark ? AppColors.surfaceDarkRaised : AppColors.surfaceRaised;
    final onSurfaceMuted =
        isDark ? AppColors.onSurfaceDarkMuted : AppColors.onSurfaceMuted;

    return Container(
      decoration: BoxDecoration(
        color: surface,
        borderRadius:
            const BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      padding: EdgeInsets.only(
        left: AppSpacing.base,
        right: AppSpacing.base,
        top: AppSpacing.md,
        bottom: MediaQuery.paddingOf(context).bottom + AppSpacing.base,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Close button row
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(
                icon: Icon(Icons.close, color: onSurfaceMuted),
                tooltip: l10n.feedActionClose,
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          _OptionTile(
            icon: isBookmarked ? Icons.bookmark : Icons.bookmark_border_rounded,
            iconColor: AppColors.brand,
            title: isBookmarked
                ? l10n.feedActionRemoveBookmark
                : l10n.feedActionBookmark,
            subtitle: isBookmarked
                ? l10n.feedActionRemoveSaved
                : l10n.feedActionSaveOffline,
            semanticLabel:
                isBookmarked ? l10n.feedRemoveSemantic : l10n.feedSaveSemantic,
            onTap: () {
              Navigator.pop(context);
              onBookmark();
            },
          ),
          if (onWhyThisStory != null)
            _OptionTile(
              icon: AppIcons.info,
              iconColor: AppColors.onSurfaceMuted,
              title: l10n.whyThisStory,
              subtitle: l10n.whyGeneralFeed,
              semanticLabel: l10n.whyThisStory,
              onTap: () {
                Navigator.pop(context);
                onWhyThisStory!();
              },
            ),
          if (onHide != null)
            _OptionTile(
              icon: AppIcons.notInterested,
              iconColor: AppColors.onSurfaceMuted,
              title: l10n.feedNotInterestedAction,
              subtitle: l10n.feedNotInterestedSubtitle,
              semanticLabel: l10n.a11yNotInterested,
              onTap: () {
                Navigator.pop(context);
                onHide!();
              },
            ),
        ],
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.semanticLabel,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final String semanticLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final onSurface = isDark ? AppColors.onSurfaceDark : AppColors.onSurface;
    final onSurfaceSecondary = isDark
        ? AppColors.onSurfaceDarkSecondary
        : AppColors.onSurfaceSecondary;

    return Semantics(
      button: true,
      label: semanticLabel,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.base,
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Icon(icon, color: iconColor, size: 22),
              ),
              const SizedBox(width: AppSpacing.base),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTextStyles.labelLarge.copyWith(
                        color: onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: onSurfaceSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
