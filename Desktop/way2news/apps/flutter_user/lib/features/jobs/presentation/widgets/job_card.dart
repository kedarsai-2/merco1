import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/models/job.dart';

class JobCard extends StatelessWidget {
  const JobCard({super.key, required this.job});

  final Job job;

  Future<void> _openOfficialSource(BuildContext context) async {
    final uri = Uri.tryParse(job.officialUrl);
    if (uri == null) return;
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) {
      AppSnackbar.error(
        context,
        AppLocalizations.of(context)?.jobsOpenSourceFailed ??
            'Could not open the official source',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final days = job.daysUntilDeadline;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            job.title,
            style: AppTextStyles.titleMedium,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            job.organization,
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.onSurfaceSecondaryOf(context),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (job.totalPosts != null)
                AppBadge(
                  label: l10n?.jobsPostsCount(job.totalPosts!) ??
                      '${job.totalPosts} posts',
                  tone: AppBadgeTone.neutral,
                ),
              if (days != null) _DeadlineBadge(days: days, l10n: l10n),
            ],
          ),
          if (job.qualification != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              job.qualification!,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.onSurfaceSecondaryOf(context),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: l10n?.jobsOpenOfficialSource ?? 'Official source',
            icon: AppIcons.openExternal,
            variant: AppButtonVariant.secondary,
            onPressed: () => _openOfficialSource(context),
          ),
        ],
      ),
    );
  }
}

class _DeadlineBadge extends StatelessWidget {
  const _DeadlineBadge({required this.days, required this.l10n});

  final int days;
  final AppLocalizations? l10n;

  @override
  Widget build(BuildContext context) {
    // Urgency coloring: <3 days red, <7 amber, otherwise neutral.
    final tone = days <= 2
        ? AppBadgeTone.error
        : days <= 6
            ? AppBadgeTone.accent
            : AppBadgeTone.success;
    final label = days <= 0
        ? (l10n?.jobsDeadlineToday ?? 'Closes today')
        : (l10n?.jobsDeadlineInDays(days) ?? 'Closes in $days days');
    return AppBadge(label: label, tone: tone, icon: AppIcons.time);
  }
}
