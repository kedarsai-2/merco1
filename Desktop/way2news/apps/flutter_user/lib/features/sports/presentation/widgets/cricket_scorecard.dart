import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/widgets.dart';

class CricketScorecardPage extends ConsumerWidget {
  final String matchId;
  final String homeTeam;
  final String awayTeam;

  const CricketScorecardPage({
    super.key,
    required this.matchId,
    required this.homeTeam,
    required this.awayTeam,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final title = '$homeTeam vs $awayTeam';
    final bannerText = l10n?.cricketSampleDataBanner ??
        'Sample data — live scores require a licensed provider.';

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n?.cricketScorecardTitle ?? 'Scorecard'),
        centerTitle: true,
      ),
      body: ListView(
        padding: AppSpacing.pagePadding,
        children: [
          AppBanner(
            message: bannerText,
            semanticLabel: bannerText,
            tone: AppBannerTone.information,
          ),
          const SizedBox(height: AppSpacing.xl),
          AppEmptyState(
            title: title,
            message: l10n?.cricketScorecardUnavailable ??
                'A detailed scorecard for this match will be available once a '
                    'licensed cricket data provider is connected.',
            icon: AppIcons.sports,
            variant: AppFeedbackVariant.compact,
          ),
        ],
      ),
    );
  }
}
