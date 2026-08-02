import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/analytics/differentiation_analytics.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/features/content/domain/entities/content_entities.dart';
import '../../../l10n/app_localizations.dart';

/// Renders the practical, act-on-it-now impacts attached to a story
/// (service interruptions, closures, deadlines, exam schedules, …).
///
/// Non-expired impacts are shown first; expired or cancelled ones collapse into
/// a "Past impacts" section at the bottom. When [isOffline] is true a notice
/// tells the reader to confirm current status at the official source, because
/// cached impact data may be stale.
class LocalImpactSection extends ConsumerStatefulWidget {
  const LocalImpactSection({
    super.key,
    required this.impacts,
    this.isOffline = false,
    this.articleId,
  });

  final List<LocalImpact> impacts;
  final bool isOffline;
  final String? articleId;

  @override
  ConsumerState<LocalImpactSection> createState() => _LocalImpactSectionState();
}

class _LocalImpactSectionState extends ConsumerState<LocalImpactSection> {
  bool _viewLogged = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _viewLogged) return;
      _viewLogged = true;
      ref
          .read(differentiationAnalyticsProvider)
          .trackEvent('local_impact_opened', articleId: widget.articleId);
    });
  }

  Future<void> _openOfficialSource(String rawUrl) async {
    final uri = Uri.tryParse(rawUrl.trim());
    if (uri == null || (uri.scheme != 'http' && uri.scheme != 'https')) return;
    ref.read(differentiationAnalyticsProvider).trackEvent(
          'local_impact_official_source_opened',
          articleId: widget.articleId,
        );
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _callOfficial(String phone) async {
    final digits = phone.replaceAll(RegExp(r'[^\d+]'), '');
    if (digits.isEmpty) return;
    await launchUrl(Uri(scheme: 'tel', path: digits));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = AppColors.semanticOf(context);

    final active = widget.impacts.where((i) => !i.isExpired).toList();
    final past = widget.impacts.where((i) => i.isExpired).toList();
    if (active.isEmpty && past.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.localImpact,
          style: AppTextStyles.sectionHeadline.copyWith(
            color: colors.textPrimary,
          ),
        ),
        if (widget.isOffline) ...[
          const SizedBox(height: AppSpacing.sm),
          _OfflineNotice(text: l10n.localImpactOfflineNotice),
        ],
        const SizedBox(height: AppSpacing.md),
        for (final impact in active)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: _ImpactCard(
              impact: impact,
              onSourceTap: _openOfficialSource,
              onCallTap: _callOfficial,
            ),
          ),
        if (past.isNotEmpty)
          Theme(
            data: Theme.of(context)
                .copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              tilePadding: EdgeInsets.zero,
              childrenPadding: EdgeInsets.zero,
              title: Text(
                l10n.localImpactPastImpacts,
                style: AppTextStyles.titleSmall.copyWith(
                  color: colors.textSecondary,
                ),
              ),
              children: [
                for (final impact in past)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: _ImpactCard(
                      impact: impact,
                      onSourceTap: _openOfficialSource,
                      onCallTap: _callOfficial,
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _ImpactCard extends StatelessWidget {
  const _ImpactCard({
    required this.impact,
    required this.onSourceTap,
    required this.onCallTap,
  });

  final LocalImpact impact;
  final Future<void> Function(String url) onSourceTap;
  final Future<void> Function(String phone) onCallTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = AppColors.semanticOf(context);
    final cancelled = impact.status == ImpactStatus.cancelled;

    return Container(
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        color: colors.surfaceSubtle,
        borderRadius: AppRadius.card,
        border: Border.all(color: colors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Type + status header.
          Row(
            children: [
              Icon(_iconFor(impact.impactType),
                  size: 20, color: colors.textSecondary),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  _typeLabel(l10n, impact.impactType),
                  style: AppTextStyles.caption.copyWith(
                    color: colors.textSecondary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              _StatusChip(status: impact.status),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          // Title.
          Text(
            impact.title,
            style: AppTextStyles.titleMedium.copyWith(
              color: colors.textPrimary,
              fontWeight: FontWeight.w800,
              height: 1.3,
              decoration: cancelled ? TextDecoration.lineThrough : null,
            ),
          ),
          if (_hasText(impact.whoIsAffected)) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              '${l10n.localImpactWhoAffected}: ${impact.whoIsAffected!.trim()}',
              style: AppTextStyles.bodySmall
                  .copyWith(color: colors.textSecondary, height: 1.35),
            ),
          ],
          if (impact.effectiveAt != null) ...[
            const SizedBox(height: AppSpacing.xs),
            _MetaLine(
              icon: Icons.event_available_outlined,
              text:
                  '${l10n.localImpactEffectiveAt}: ${_formatDateTime(impact.effectiveAt!)}',
            ),
          ],
          if (impact.deadlineAt != null) ...[
            const SizedBox(height: AppSpacing.xs),
            _DeadlineLine(deadline: impact.deadlineAt!, label: l10n.localImpactDeadline),
          ],
          if (impact.locations.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (final loc in impact.locations)
                  _LocationChip(label: loc.locationLabel),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.localImpactVerified(_relativeTime(impact.verifiedAt)),
            style: AppTextStyles.caption.copyWith(color: colors.textMuted),
          ),
          Text(
            l10n.localImpactTimezoneNote,
            style: AppTextStyles.caption.copyWith(color: colors.textMuted),
          ),
          if (_hasText(impact.officialUrl) || _hasText(impact.officialPhone)) ...[
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: [
                if (_hasText(impact.officialUrl))
                  TextButton.icon(
                    onPressed: () => onSourceTap(impact.officialUrl!),
                    icon: const Icon(Icons.open_in_new_rounded, size: 16),
                    label: Text(l10n.localImpactOfficialSource),
                  ),
                if (_hasText(impact.officialPhone))
                  TextButton.icon(
                    onPressed: () => onCallTap(impact.officialPhone!),
                    icon: const Icon(Icons.phone_outlined, size: 16),
                    label: Text(
                      impact.officialContactName?.trim().isNotEmpty == true
                          ? impact.officialContactName!.trim()
                          : l10n.localImpactOfficialContact,
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _DeadlineLine extends StatelessWidget {
  const _DeadlineLine({required this.deadline, required this.label});

  final DateTime deadline;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.semanticOf(context);
    final now = DateTime.now();
    final remaining = deadline.difference(now);
    final Color color;
    if (remaining.isNegative || remaining < const Duration(hours: 24)) {
      color = AppColors.error;
    } else if (remaining < const Duration(hours: 72)) {
      color = AppColors.warning;
    } else {
      color = colors.textSecondary;
    }
    final formatted = DateFormat('EEE, d MMM y, h:mm a').format(deadline.toLocal());

    return Semantics(
      label: '$label $formatted',
      child: ExcludeSemantics(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.alarm_rounded, size: 16, color: color),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                '$label: $formatted',
                style: AppTextStyles.bodySmall.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                  height: 1.35,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetaLine extends StatelessWidget {
  const _MetaLine({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.semanticOf(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: colors.textMuted),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            text,
            style: AppTextStyles.bodySmall
                .copyWith(color: colors.textSecondary, height: 1.35),
          ),
        ),
      ],
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});
  final ImpactStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = AppColors.semanticOf(context);
    final (Color bg, Color fg, String label) = switch (status) {
      ImpactStatus.announced => (
          AppColors.infoLight,
          AppColors.information,
          l10n.localImpactAnnounced,
        ),
      ImpactStatus.confirmed => (
          AppColors.successLight,
          AppColors.success,
          l10n.localImpactConfirmed,
        ),
      ImpactStatus.changed => (
          AppColors.warningLight,
          AppColors.warningDark,
          l10n.localImpactChanged,
        ),
      ImpactStatus.cancelled => (
          colors.surfaceSubtle,
          colors.textSecondary,
          l10n.localImpactCancelled,
        ),
      ImpactStatus.expired => (
          colors.surfaceSubtle,
          colors.textMuted,
          l10n.localImpactExpired,
        ),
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

class _LocationChip extends StatelessWidget {
  const _LocationChip({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.semanticOf(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: AppRadius.chip,
        border: Border.all(color: colors.divider),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(AppIcons.location, size: 12, color: colors.textMuted),
          const SizedBox(width: AppSpacing.xxs),
          Text(
            label,
            style: AppTextStyles.caption.copyWith(color: colors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _OfflineNotice extends StatelessWidget {
  const _OfflineNotice({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: text,
      child: ExcludeSemantics(
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: AppColors.warningLight,
            borderRadius: AppRadius.chip,
            border: Border.all(color: AppColors.warning),
          ),
          child: Row(
            children: [
              const Icon(Icons.cloud_off_outlined,
                  size: 16, color: AppColors.warningDark),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  text,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.warningDark,
                    fontWeight: FontWeight.w700,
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

IconData _iconFor(ImpactType type) {
  switch (type) {
    case ImpactType.serviceInterruption:
      return Icons.power_off;
    case ImpactType.roadClosure:
      return Icons.block;
    case ImpactType.weatherAlert:
      return Icons.thunderstorm;
    case ImpactType.deadline:
      return Icons.alarm;
    case ImpactType.examSchedule:
      return Icons.school;
    case ImpactType.schoolUpdate:
      return Icons.school;
    case ImpactType.transportChange:
      return Icons.directions_bus;
    case ImpactType.governmentService:
      return Icons.account_balance;
    case ImpactType.publicSafety:
      return Icons.warning_amber;
    case ImpactType.event:
      return Icons.event;
    case ImpactType.other:
      return Icons.info_outline;
  }
}

String _typeLabel(AppLocalizations l10n, ImpactType type) {
  switch (type) {
    case ImpactType.serviceInterruption:
      return l10n.localImpactServiceInterruption;
    case ImpactType.roadClosure:
      return l10n.localImpactRoadClosure;
    case ImpactType.weatherAlert:
      return l10n.localImpactWeatherAlert;
    case ImpactType.deadline:
      return l10n.localImpactDeadlineType;
    case ImpactType.examSchedule:
      return l10n.localImpactExamSchedule;
    case ImpactType.schoolUpdate:
      return l10n.localImpactSchoolUpdate;
    case ImpactType.transportChange:
      return l10n.localImpactTransportChange;
    case ImpactType.governmentService:
      return l10n.localImpactGovService;
    case ImpactType.publicSafety:
      return l10n.localImpactPublicSafety;
    case ImpactType.event:
      return l10n.localImpactEvent;
    case ImpactType.other:
      return l10n.localImpactOther;
  }
}

String _formatDateTime(DateTime date) =>
    DateFormat('d MMM y, h:mm a').format(date.toLocal());

String _relativeTime(DateTime time) {
  final diff = DateTime.now().difference(time);
  if (diff.inSeconds < 60) return 'just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes}m';
  if (diff.inHours < 24) return '${diff.inHours}h';
  return '${diff.inDays}d';
}

bool _hasText(String? value) => value != null && value.trim().isNotEmpty;
