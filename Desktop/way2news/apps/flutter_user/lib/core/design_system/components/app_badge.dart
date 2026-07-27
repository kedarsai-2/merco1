import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../design_tokens.dart';

enum AppBadgeTone { neutral, primary, accent, breaking, error, success, info }

class AppBadge extends StatelessWidget {
  const AppBadge({
    super.key,
    required this.label,
    this.tone = AppBadgeTone.neutral,
    this.icon,
  });

  final String label;
  final AppBadgeTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.semanticOf(context);
    final maxLabelWidth =
        (MediaQuery.sizeOf(context).width - 112).clamp(120.0, 260.0);
    final resolved = _resolve(
      colors,
      Theme.of(context).brightness == Brightness.dark,
    );

    return Semantics(
      label: label,
      child: ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: resolved.background,
            borderRadius: AppRadius.chip,
            border: Border.all(color: resolved.border),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.xxs,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 14, color: resolved.foreground),
                  const SizedBox(width: AppSpacing.xs),
                ],
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxLabelWidth),
                  child: Text(
                    label,
                    style: AppTextStyles.label.copyWith(
                      color: resolved.foreground,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  ({Color background, Color foreground, Color border}) _resolve(
    AppThemeColors colors,
    bool isDark,
  ) {
    final foreground = switch (tone) {
      AppBadgeTone.neutral => colors.textSecondary,
      AppBadgeTone.primary => isDark ? colors.textPrimary : colors.primary,
      AppBadgeTone.accent => colors.textPrimary,
      AppBadgeTone.breaking => colors.breakingNews,
      AppBadgeTone.error => colors.error,
      AppBadgeTone.success => colors.success,
      AppBadgeTone.info => colors.information,
    };
    final background = switch (tone) {
      AppBadgeTone.neutral => colors.surfaceSubtle,
      AppBadgeTone.primary => colors.primaryContainer,
      AppBadgeTone.accent => colors.accentContainer,
      AppBadgeTone.breaking => colors.breakingNews.withValues(alpha: 0.12),
      AppBadgeTone.error => colors.error.withValues(alpha: 0.12),
      AppBadgeTone.success => colors.success.withValues(alpha: 0.12),
      AppBadgeTone.info => colors.information.withValues(alpha: 0.12),
    };
    return (
      background: background,
      foreground: foreground,
      border: foreground.withValues(alpha: 0.18),
    );
  }
}
