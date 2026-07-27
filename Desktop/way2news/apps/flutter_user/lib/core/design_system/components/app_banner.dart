import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../design_tokens.dart';

enum AppBannerTone { offline, information, success, error, breaking }

class AppBanner extends StatelessWidget {
  const AppBanner({
    super.key,
    required this.message,
    required this.semanticLabel,
    this.tone = AppBannerTone.information,
    this.actionLabel,
    this.onAction,
  });

  final String message;
  final String semanticLabel;
  final AppBannerTone tone;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.semanticOf(context);
    final resolved = _resolve(colors);

    return Semantics(
      container: true,
      liveRegion: tone == AppBannerTone.error || tone == AppBannerTone.offline,
      label: semanticLabel,
      child: ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: resolved.background,
            borderRadius: AppRadius.card,
            border: Border.all(color: resolved.border),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.base,
              vertical: AppSpacing.md,
            ),
            child: Row(
              children: [
                Icon(resolved.icon, color: resolved.foreground),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    message,
                    style: AppTypography.bodySmall.copyWith(
                      color: resolved.foreground,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (actionLabel != null && onAction != null) ...[
                  const SizedBox(width: AppSpacing.sm),
                  TextButton(
                    onPressed: onAction,
                    child: Text(actionLabel!),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  ({
    Color background,
    Color foreground,
    Color border,
    IconData icon,
  }) _resolve(AppThemeColors colors) {
    return switch (tone) {
      AppBannerTone.offline => (
          background: colors.accentContainer,
          foreground: colors.textPrimary,
          border: colors.accent.withValues(alpha: 0.35),
          icon: Icons.wifi_off_rounded,
        ),
      AppBannerTone.information => (
          background: colors.information.withValues(alpha: 0.12),
          foreground: colors.textPrimary,
          border: colors.information.withValues(alpha: 0.35),
          icon: Icons.info_outline_rounded,
        ),
      AppBannerTone.success => (
          background: colors.success.withValues(alpha: 0.12),
          foreground: colors.textPrimary,
          border: colors.success.withValues(alpha: 0.35),
          icon: Icons.check_circle_outline_rounded,
        ),
      AppBannerTone.error => (
          background: colors.error.withValues(alpha: 0.12),
          foreground: colors.textPrimary,
          border: colors.error.withValues(alpha: 0.35),
          icon: Icons.error_outline_rounded,
        ),
      AppBannerTone.breaking => (
          background: colors.breakingNews.withValues(alpha: 0.12),
          foreground: colors.textPrimary,
          border: colors.breakingNews.withValues(alpha: 0.35),
          icon: Icons.bolt_rounded,
        ),
    };
  }
}
