import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/widgets.dart';
import '../providers/magazines_providers.dart';
import '../widgets/magazine_cover_card.dart';

class MagazineShelfPage extends ConsumerWidget {
  const MagazineShelfPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final shelfAsync = ref.watch(magazineShelfProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n?.magazinesTitle ?? 'Magazines')),
      body: shelfAsync.when(
        loading: () => const AppLoadingView(),
        error: (_, __) => AppErrorView(
          message: l10n?.magazinesLoadError ??
              'Could not load magazines. Try again.',
          onRetry: () => ref.invalidate(magazineShelfProvider),
        ),
        data: (editions) {
          if (editions.isEmpty) {
            return AppEmptyState(
              title: l10n?.magazinesEmptyTitle ?? 'No magazines yet',
              message: l10n?.magazinesEmptyMessage ??
                  'New digital editions will appear here.',
              icon: AppIcons.magazine,
            );
          }
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(magazineShelfProvider),
            child: GridView.builder(
              padding: AppSpacing.pagePadding,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: AppSpacing.lg,
                crossAxisSpacing: AppSpacing.lg,
                childAspectRatio: 0.62,
              ),
              itemCount: editions.length,
              itemBuilder: (context, index) {
                final edition = editions[index];
                return MagazineCoverCard(
                  edition: edition,
                  onTap: () => context.push(
                    '/magazines/${edition.magazineSlug}/${edition.id}',
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
