import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/widgets.dart';
import '../providers/jobs_providers.dart';
import '../widgets/job_card.dart';

class JobsPage extends ConsumerWidget {
  const JobsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final jobsAsync = ref.watch(jobsProvider);
    final filter = ref.watch(jobsFilterProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n?.jobsTitle ?? 'Jobs & Exams')),
      body: Column(
        children: [
          _CategoryFilterBar(selected: filter.category),
          Expanded(
            child: jobsAsync.when(
              loading: () => const AppLoadingView(),
              error: (_, __) => AppErrorView(
                message:
                    l10n?.jobsLoadError ?? 'Could not load jobs. Try again.',
                onRetry: () => ref.invalidate(jobsProvider),
              ),
              data: (jobs) {
                if (jobs.isEmpty) {
                  return AppEmptyState(
                    title: l10n?.jobsEmptyTitle ?? 'No jobs right now',
                    message: l10n?.jobsEmptyMessage ??
                        'Check back soon for new government jobs and exam alerts.',
                    icon: AppIcons.jobs,
                  );
                }
                return RefreshIndicator(
                  onRefresh: () async => ref.invalidate(jobsProvider),
                  child: ListView.separated(
                    padding: AppSpacing.pagePadding,
                    itemCount: jobs.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: AppSpacing.md),
                    itemBuilder: (context, index) => JobCard(job: jobs[index]),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryFilterBar extends ConsumerWidget {
  const _CategoryFilterBar({required this.selected});

  final String? selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return SizedBox(
      height: 56,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.base),
        children: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.sm),
            child: AppChip(
              label: l10n?.jobsFilterAll ?? 'All',
              selected: selected == null,
              onSelected: (_) => ref.read(jobsFilterProvider.notifier).state =
                  JobsFilter(stateId: ref.read(jobsFilterProvider).stateId),
            ),
          ),
          for (final (slug, label) in jobCategories)
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.sm),
              child: AppChip(
                label: label,
                selected: selected == slug,
                onSelected: (_) =>
                    ref.read(jobsFilterProvider.notifier).state = JobsFilter(
                  category: slug,
                  stateId: ref.read(jobsFilterProvider).stateId,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
