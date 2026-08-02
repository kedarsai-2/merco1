import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/widgets.dart';
import '../providers/buzz_providers.dart';
import '../widgets/buzz_card.dart';

class BuzzPage extends ConsumerWidget {
  const BuzzPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final buzzAsync = ref.watch(buzzFeedProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n?.buzzTitle ?? 'Buzz')),
      body: buzzAsync.when(
        loading: () => const AppLoadingView(),
        error: (_, __) => AppErrorView(
          message: l10n?.buzzLoadError ?? 'Could not load Buzz. Try again.',
          onRetry: () => ref.invalidate(buzzFeedProvider),
        ),
        data: (articles) {
          if (articles.isEmpty) {
            return AppEmptyState(
              title: l10n?.buzzEmptyTitle ?? 'No buzz right now',
              message: l10n?.buzzEmptyMessage ??
                  'Fresh entertainment and viral stories will show up here.',
              icon: AppIcons.buzz,
            );
          }
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(buzzFeedProvider),
            child: ListView.separated(
              padding: AppSpacing.pagePadding,
              itemCount: articles.length,
              separatorBuilder: (_, __) =>
                  const SizedBox(height: AppSpacing.lg),
              itemBuilder: (context, index) =>
                  BuzzCard(article: articles[index]),
            ),
          );
        },
      ),
    );
  }
}
