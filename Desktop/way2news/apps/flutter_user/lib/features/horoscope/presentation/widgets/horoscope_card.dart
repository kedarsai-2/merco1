import 'package:flutter/material.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../l10n/app_localizations.dart';
import '../providers/horoscope_providers.dart';

class HoroscopeCard extends StatelessWidget {
  const HoroscopeCard({
    super.key,
    required this.signLabel,
    required this.reading,
  });

  final String signLabel;
  final HoroscopeReading reading;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(AppIcons.horoscope,
                  color: AppColors.semanticOf(context).primary),
              const SizedBox(width: AppSpacing.sm),
              Text(signLabel, style: AppTextStyles.titleMedium),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (reading.title.isNotEmpty) ...[
            Text(reading.title, style: AppTextStyles.titleSmall),
            const SizedBox(height: AppSpacing.xs),
          ],
          Text(reading.body, style: AppTextStyles.bodyMedium),
          const SizedBox(height: AppSpacing.md),
          Text(
            l10n?.horoscopeDisclaimer ?? 'For entertainment purposes only.',
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.onSurfaceMutedOf(context),
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
}
