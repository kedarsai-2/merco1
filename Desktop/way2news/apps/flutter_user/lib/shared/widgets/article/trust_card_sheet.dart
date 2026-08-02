// Trust Card — shows publisher info, verification state, source links, correction history.
// Opened by tapping the trust indicator on the story card or via the story action sheet.
// All content comes from ArticleDetail.trustData — never fabricated or inferred.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/analytics/differentiation_analytics.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/features/content/domain/entities/content_entities.dart';
import '../../../l10n/app_localizations.dart';

/// Bottom sheet presenting the provenance and trust signals for a story.
///
/// Every section is omitted when its underlying data is null or empty — there
/// are no empty placeholder containers. A null [ArticleDetail.trustData] means
/// trust data was never loaded (e.g. offline), which is rendered distinctly
/// from "loaded but has no corrections".
class TrustCardSheet extends ConsumerStatefulWidget {
  const TrustCardSheet._({required this.article});

  final ArticleDetail article;

  /// Opens the Trust Card for [article]. Safe to call for any article — when
  /// trust data is missing it degrades to a minimal, honest view rather than
  /// crashing the caller.
  static Future<void> show(BuildContext context, ArticleDetail article) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => TrustCardSheet._(article: article),
    );
  }

  @override
  ConsumerState<TrustCardSheet> createState() => _TrustCardSheetState();
}

class _TrustCardSheetState extends ConsumerState<TrustCardSheet> {
  bool _sourcesExpanded = false;
  bool _correctionsLogged = false;

  ArticleDetail get _article => widget.article;
  TrustData? get _trust => _article.trustData;

  @override
  void initState() {
    super.initState();
    ref
        .read(differentiationAnalyticsProvider)
        .trackEvent('trust_indicator_opened', articleId: _article.id);
  }

  Future<void> _openUrl(String raw) async {
    final uri = Uri.tryParse(raw.trim());
    if (uri == null || (uri.scheme != 'http' && uri.scheme != 'https')) return;
    ref
        .read(differentiationAnalyticsProvider)
        .trackEvent('supporting_source_opened', articleId: _article.id);
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = AppColors.semanticOf(context);

    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _Header(l10n: l10n),
              Flexible(
                child: ListView(
                  controller: scrollController,
                  padding: EdgeInsets.only(
                    left: AppSpacing.base,
                    right: AppSpacing.base,
                    bottom: MediaQuery.paddingOf(context).bottom +
                        AppSpacing.xl,
                  ),
                  children: [
                    _PublisherRow(article: _article, trust: _trust),
                    ..._timelineSection(context, l10n),
                    ..._authorSection(l10n),
                    ..._developingBanner(context, l10n),
                    ..._sponsoredSection(context, l10n),
                    ..._sourcesSection(context, l10n),
                    const SizedBox(height: AppSpacing.lg),
                    _VerificationBadge(
                      state: _verificationState,
                      loaded: _trust != null,
                    ),
                    ..._correctionsSection(context, l10n),
                    ..._lastVerifiedSection(context, l10n),
                    const SizedBox(height: AppSpacing.lg),
                    _ReportButton(
                      label: l10n.trustReportContent,
                      onTap: () => Navigator.of(context).pop(),
                    ),
                    if (_trust == null) ...[
                      const SizedBox(height: AppSpacing.md),
                      _OfflineNotice(text: l10n.trustOfflineUnavailable),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  VerificationState get _verificationState =>
      _trust?.verificationState ?? VerificationState.unverified;

  // ── Publication timeline ──────────────────────────────────────────────────
  List<Widget> _timelineSection(BuildContext context, AppLocalizations l10n) {
    final published = _article.publishedAt;
    if (published == null) return const [];
    final updated = _article.updatedAt;
    final showUpdated = updated != null &&
        updated.difference(published).abs() > const Duration(minutes: 5);
    return [
      const SizedBox(height: AppSpacing.lg),
      _InfoRow(
        icon: Icons.schedule_rounded,
        label: '${l10n.trustOriginalPublication}: ${_formatDateTime(published)}',
      ),
      if (showUpdated) ...[
        const SizedBox(height: AppSpacing.xs),
        _InfoRow(
          icon: Icons.update_rounded,
          label: '${l10n.trustLastUpdated}: ${_formatDateTime(updated)}',
        ),
      ],
    ];
  }

  // ── Author ────────────────────────────────────────────────────────────────
  List<Widget> _authorSection(AppLocalizations l10n) {
    final author = _article.authorName?.trim();
    if (author == null || author.isEmpty) return const [];
    return [
      const SizedBox(height: AppSpacing.xs),
      _InfoRow(
        icon: Icons.person_outline_rounded,
        label: l10n.trustReportedBy(author),
      ),
    ];
  }

  // ── Developing banner ─────────────────────────────────────────────────────
  List<Widget> _developingBanner(BuildContext context, AppLocalizations l10n) {
    if (_trust?.isDeveloping != true) return const [];
    return [
      const SizedBox(height: AppSpacing.lg),
      _AmberBanner(
        icon: Icons.timelapse_rounded,
        text: l10n.trustDevelopingBanner,
      ),
    ];
  }

  // ── Sponsored ─────────────────────────────────────────────────────────────
  List<Widget> _sponsoredSection(BuildContext context, AppLocalizations l10n) {
    if (_trust?.isSponsored != true) return const [];
    final colors = AppColors.semanticOf(context);
    final disclosure = _trust?.sponsorDisclosure?.trim();
    return [
      const SizedBox(height: AppSpacing.lg),
      Semantics(
        label: l10n.trustSponsored,
        child: Container(
          width: double.infinity,
          padding: AppSpacing.cardPadding,
          decoration: BoxDecoration(
            color: colors.surfaceSubtle,
            borderRadius: AppRadius.card,
            border: Border.all(color: colors.divider),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.trustSponsored,
                style: AppTextStyles.labelLarge
                    .copyWith(color: colors.textPrimary),
              ),
              if (disclosure != null && disclosure.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  disclosure,
                  style: AppTextStyles.bodySmall
                      .copyWith(color: colors.textSecondary, height: 1.4),
                ),
              ],
            ],
          ),
        ),
      ),
    ];
  }

  // ── Sources ───────────────────────────────────────────────────────────────
  List<Widget> _sourcesSection(BuildContext context, AppLocalizations l10n) {
    final links = _trust?.sourceLinks ?? const <SourceLink>[];
    if (links.isEmpty) return const [];
    final hasPrimary = links.any((l) => l.isPrimary);
    final heading =
        hasPrimary ? l10n.trustPrimarySource : l10n.trustSupportingSources;
    final visible = _sourcesExpanded ? links : links.take(3).toList();
    final overflow = links.length - 3;

    return [
      const SizedBox(height: AppSpacing.lg),
      _SectionHeading(text: heading),
      const SizedBox(height: AppSpacing.sm),
      for (final link in visible) _SourceTile(link: link, onTap: _openUrl),
      if (overflow > 0) ...[
        const SizedBox(height: AppSpacing.xs),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton(
            onPressed: () =>
                setState(() => _sourcesExpanded = !_sourcesExpanded),
            child: Text(
              _sourcesExpanded
                  ? l10n.trustShowFewerSources
                  : l10n.trustShowMoreSources(overflow),
            ),
          ),
        ),
      ],
    ];
  }

  // ── Corrections ───────────────────────────────────────────────────────────
  List<Widget> _correctionsSection(
    BuildContext context,
    AppLocalizations l10n,
  ) {
    // Only rendered when trust data was successfully loaded — a null trust
    // object means we cannot honestly speak to correction state.
    final trust = _trust;
    if (trust == null) return const [];

    if (!_correctionsLogged) {
      _correctionsLogged = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ref
            .read(differentiationAnalyticsProvider)
            .trackEvent('correction_history_opened', articleId: _article.id);
      });
    }

    final colors = AppColors.semanticOf(context);
    final corrections = _article.corrections ?? const <ArticleCorrection>[];

    final Widget body;
    if (trust.correctionCount == 0 && corrections.isEmpty) {
      body = Text(
        l10n.trustNoCorrections,
        style: AppTextStyles.bodySmall.copyWith(color: colors.textSecondary),
      );
    } else if (corrections.isNotEmpty) {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final c in corrections) ...[
            Text(
              c.correctionText,
              style: AppTextStyles.bodyMedium
                  .copyWith(color: colors.textPrimary, height: 1.4),
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              _formatDateTime(c.correctedAt),
              style:
                  AppTextStyles.caption.copyWith(color: colors.textMuted),
            ),
            if (c != corrections.last) const SizedBox(height: AppSpacing.md),
          ],
        ],
      );
    } else {
      // Count known but the full list wasn't loaded with this view.
      body = Text(
        l10n.trustCorrectionsPending(trust.correctionCount),
        style: AppTextStyles.bodySmall.copyWith(color: colors.textSecondary),
      );
    }

    return [
      const SizedBox(height: AppSpacing.lg),
      _SectionHeading(text: l10n.trustCorrections),
      const SizedBox(height: AppSpacing.sm),
      Semantics(container: true, child: body),
    ];
  }

  // ── Last verified ─────────────────────────────────────────────────────────
  List<Widget> _lastVerifiedSection(
    BuildContext context,
    AppLocalizations l10n,
  ) {
    final changed = _trust?.verificationChangedAt;
    if (changed == null) return const [];
    return [
      const SizedBox(height: AppSpacing.md),
      _InfoRow(
        icon: Icons.verified_user_outlined,
        label: '${l10n.trustLastVerified}: ${_relativeTime(changed)}',
      ),
    ];
  }
}

// ── Header ────────────────────────────────────────────────────────────────
class _Header extends StatelessWidget {
  const _Header({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.semanticOf(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.base,
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.sm,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              l10n.trustCard,
              style: AppTextStyles.sectionHeadline
                  .copyWith(color: colors.textPrimary),
            ),
          ),
          IconButton(
            icon: Icon(Icons.close_rounded, color: colors.textMuted),
            tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}

// ── Publisher row ─────────────────────────────────────────────────────────
class _PublisherRow extends StatelessWidget {
  const _PublisherRow({required this.article, required this.trust});

  final ArticleDetail article;
  final TrustData? trust;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = AppColors.semanticOf(context);
    final publisher = trust?.publisher;
    final name = publisher?.name.trim().isNotEmpty == true
        ? publisher!.name.trim()
        : (article.sourceName?.trim().isNotEmpty == true
            ? article.sourceName!.trim()
            : l10n.trustUnknownSource);

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: Semantics(
        container: true,
        label: '$name. ${_sourceTypeLabel(l10n, trust?.verificationState)}',
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _PublisherAvatar(logoUrl: publisher?.logoUrl, name: name),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: AppTextStyles.titleMedium.copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  _SourceTypeChip(state: trust?.verificationState),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PublisherAvatar extends StatelessWidget {
  const _PublisherAvatar({required this.logoUrl, required this.name});

  final String? logoUrl;
  final String name;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.semanticOf(context);
    final initials = _initials(name);
    final fallback = Container(
      width: 44,
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        shape: BoxShape.circle,
      ),
      child: Text(
        initials,
        style: AppTextStyles.labelLarge.copyWith(color: colors.primary),
      ),
    );

    final url = logoUrl?.trim();
    if (url == null || url.isEmpty) return fallback;

    return ClipOval(
      child: Image.network(
        url,
        width: 44,
        height: 44,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => fallback,
      ),
    );
  }

  String _initials(String value) {
    final parts =
        value.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) {
      return parts.first.characters.take(2).toString().toUpperCase();
    }
    return (parts.first.characters.first + parts[1].characters.first)
        .toUpperCase();
  }
}

class _SourceTypeChip extends StatelessWidget {
  const _SourceTypeChip({required this.state});

  final VerificationState? state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = AppColors.semanticOf(context);
    final resolved = state ?? VerificationState.unverified;
    final label = _sourceTypeLabel(l10n, resolved);

    final (Color bg, Color fg) = switch (resolved) {
      VerificationState.verifiedSource ||
      VerificationState.officialSource =>
        (colors.primaryContainer, colors.primary),
      VerificationState.disputed => (
          AppColors.accentContainer,
          AppColors.warning,
        ),
      _ => (colors.surfaceSubtle, colors.textSecondary),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(color: bg, borderRadius: AppRadius.chip),
      child: Text(
        label,
        style: AppTextStyles.caption
            .copyWith(color: fg, fontWeight: FontWeight.w800),
      ),
    );
  }
}

// ── Verification badge ────────────────────────────────────────────────────
class _VerificationBadge extends StatelessWidget {
  const _VerificationBadge({required this.state, required this.loaded});

  final VerificationState state;
  final bool loaded;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = AppColors.semanticOf(context);
    final explanation = _verificationExplanation(l10n, state);
    final label = _sourceTypeLabel(l10n, state);
    final (IconData icon, Color tint) = switch (state) {
      VerificationState.verifiedSource => (Icons.verified_rounded, colors.primary),
      VerificationState.officialSource => (Icons.shield_rounded, colors.primary),
      VerificationState.partnerSource => (Icons.handshake_outlined, colors.primary),
      VerificationState.communityReport => (Icons.groups_outlined, colors.textSecondary),
      VerificationState.developing => (Icons.timelapse_rounded, AppColors.warning),
      VerificationState.disputed => (Icons.report_problem_rounded, AppColors.warning),
      VerificationState.unverified => (Icons.help_outline_rounded, colors.textMuted),
    };

    return Semantics(
      container: true,
      label: '$label. $explanation',
      child: Container(
        width: double.infinity,
        padding: AppSpacing.cardPadding,
        decoration: BoxDecoration(
          color: colors.surfaceSubtle,
          borderRadius: AppRadius.card,
          border: Border.all(color: colors.divider),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: tint, size: 22),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: AppTextStyles.labelLarge
                        .copyWith(color: colors.textPrimary),
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    explanation,
                    style: AppTextStyles.bodySmall
                        .copyWith(color: colors.textSecondary, height: 1.4),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Small building blocks ─────────────────────────────────────────────────
class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.semanticOf(context);
    return Text(
      text,
      style: AppTextStyles.titleSmall.copyWith(
        color: colors.textPrimary,
        fontWeight: FontWeight.w800,
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.semanticOf(context);
    return Semantics(
      label: label,
      child: ExcludeSemantics(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 16, color: colors.textMuted),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                label,
                style: AppTextStyles.bodySmall
                    .copyWith(color: colors.textSecondary, height: 1.35),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SourceTile extends StatelessWidget {
  const _SourceTile({required this.link, required this.onTap});
  final SourceLink link;
  final Future<void> Function(String url) onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.semanticOf(context);
    final display = link.label?.trim().isNotEmpty == true
        ? link.label!.trim()
        : (Uri.tryParse(link.url)?.host ?? link.url);
    return Semantics(
      button: true,
      link: true,
      label: display,
      child: Tooltip(
        message: link.url,
        child: InkWell(
          borderRadius: AppRadius.chip,
          onTap: () => onTap(link.url),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Row(
              children: [
                Icon(Icons.link_rounded, size: 18, color: colors.primary),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    display,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Icon(Icons.open_in_new_rounded,
                    size: 16, color: colors.textMuted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AmberBanner extends StatelessWidget {
  const _AmberBanner({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: text,
      child: ExcludeSemantics(
        child: Container(
          width: double.infinity,
          padding: AppSpacing.cardPadding,
          decoration: BoxDecoration(
            color: AppColors.warningLight,
            borderRadius: AppRadius.card,
            border: Border.all(color: AppColors.warning),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 18, color: AppColors.warningDark),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  text,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.warningDark,
                    fontWeight: FontWeight.w600,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OfflineNotice extends StatelessWidget {
  const _OfflineNotice({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.semanticOf(context);
    return Row(
      children: [
        Icon(Icons.cloud_off_outlined, size: 16, color: colors.textMuted),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            text,
            style: AppTextStyles.caption.copyWith(color: colors.textMuted),
          ),
        ),
      ],
    );
  }
}

class _ReportButton extends StatelessWidget {
  const _ReportButton({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: onTap,
        icon: const Icon(Icons.flag_outlined, size: 18),
        label: Text(label),
      ),
    );
  }
}

// ── Shared label + formatting helpers ─────────────────────────────────────
String _sourceTypeLabel(AppLocalizations l10n, VerificationState? state) {
  switch (state ?? VerificationState.unverified) {
    case VerificationState.verifiedSource:
      return l10n.trustVerifiedSource;
    case VerificationState.officialSource:
      return l10n.trustOfficialSource;
    case VerificationState.partnerSource:
      return l10n.trustPartnerSource;
    case VerificationState.communityReport:
      return l10n.trustCommunityReport;
    case VerificationState.developing:
      return l10n.trustDeveloping;
    case VerificationState.disputed:
      return l10n.trustDisputed;
    case VerificationState.unverified:
      return l10n.trustUnverified;
  }
}

String _verificationExplanation(AppLocalizations l10n, VerificationState state) {
  switch (state) {
    case VerificationState.verifiedSource:
      return l10n.verificationExplainVerified;
    case VerificationState.officialSource:
      return l10n.verificationExplainOfficial;
    case VerificationState.partnerSource:
      return l10n.verificationExplainPartner;
    case VerificationState.communityReport:
      return l10n.verificationExplainCommunity;
    case VerificationState.developing:
      return l10n.verificationExplainDeveloping;
    case VerificationState.disputed:
      return l10n.verificationExplainDisputed;
    case VerificationState.unverified:
      return l10n.verificationExplainUnverified;
  }
}

String _formatDateTime(DateTime date) =>
    DateFormat('d MMM y, h:mm a').format(date.toLocal());

String _relativeTime(DateTime time) {
  final diff = DateTime.now().difference(time);
  if (diff.inSeconds < 60) return 'just now';
  if (diff.inMinutes < 60) {
    return '${diff.inMinutes} minute${diff.inMinutes == 1 ? '' : 's'} ago';
  }
  if (diff.inHours < 24) {
    return '${diff.inHours} hour${diff.inHours == 1 ? '' : 's'} ago';
  }
  if (diff.inDays < 30) {
    return '${diff.inDays} day${diff.inDays == 1 ? '' : 's'} ago';
  }
  return DateFormat('d MMM y').format(time.toLocal());
}
