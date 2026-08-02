import 'package:flutter/material.dart';

import '../../../core/design_system/design_system.dart';
import '../../../core/features/content/domain/entities/content_entities.dart';
import '../../../l10n/app_localizations.dart';

/// A small, calm trust marker shown inline with the source name.
///
/// Only the strongest, most actionable states surface a glyph — absence is
/// deliberately neutral (an unverified story is not flagged as untrustworthy).
/// The widget renders nothing for [VerificationState.unverified],
/// [VerificationState.partnerSource] and [VerificationState.communityReport].
///
/// On the feed card it is display-only ([onTap] null) so it never competes with
/// the page-flip gesture; on the detail page [onTap] opens the Trust Card.
class TrustIndicator extends StatelessWidget {
  const TrustIndicator({
    super.key,
    required this.state,
    this.onTap,
    this.size = 15,
  });

  final VerificationState state;
  final VoidCallback? onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final config = _resolve(context, l10n);
    if (config == null) return const SizedBox.shrink();

    final child = Padding(
      padding: const EdgeInsets.only(left: AppSpacing.xs),
      child: config.pill
          ? _LivePill(text: config.label, color: config.color)
          : Icon(config.icon, size: size, color: config.color),
    );

    final semantic = Semantics(
      label: config.semantics,
      button: onTap != null,
      child: ExcludeSemantics(child: child),
    );

    if (onTap == null) return semantic;
    return InkResponse(
      onTap: onTap,
      radius: size + AppSpacing.sm,
      child: semantic,
    );
  }

  _IndicatorConfig? _resolve(BuildContext context, AppLocalizations l10n) {
    final colors = AppColors.semanticOf(context);
    switch (state) {
      case VerificationState.verifiedSource:
        return _IndicatorConfig(
          icon: Icons.verified_rounded,
          color: colors.primary,
          semantics: l10n.trustIndicatorVerified,
        );
      case VerificationState.officialSource:
        return _IndicatorConfig(
          icon: Icons.shield_rounded,
          color: colors.primary,
          semantics: l10n.trustIndicatorOfficial,
        );
      case VerificationState.disputed:
        return _IndicatorConfig(
          icon: Icons.report_problem_rounded,
          color: AppColors.warning,
          semantics: l10n.trustIndicatorDisputed,
        );
      case VerificationState.developing:
        return _IndicatorConfig(
          icon: Icons.timelapse_rounded,
          color: AppColors.warning,
          semantics: l10n.trustIndicatorDeveloping,
          pill: true,
          label: l10n.trustDeveloping,
        );
      case VerificationState.partnerSource:
      case VerificationState.communityReport:
      case VerificationState.unverified:
        return null;
    }
  }
}

class _IndicatorConfig {
  const _IndicatorConfig({
    required this.icon,
    required this.color,
    required this.semantics,
    this.pill = false,
    this.label = '',
  });

  final IconData icon;
  final Color color;
  final String semantics;
  final bool pill;
  final String label;
}

class _LivePill extends StatelessWidget {
  const _LivePill({required this.text, required this.color});
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: 1,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Text(
        text.toUpperCase(),
        style: AppTextStyles.badge.copyWith(color: color, fontSize: 9),
      ),
    );
  }
}
