import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/storage/storage_providers.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/widgets.dart';
import '../providers/horoscope_providers.dart';
import '../widgets/horoscope_card.dart';
import '../widgets/zodiac_sign_selector.dart';

class HoroscopePage extends ConsumerWidget {
  const HoroscopePage({super.key});

  String _labelFor(String slug) => zodiacSigns
      .firstWhere((s) => s.$1 == slug, orElse: () => (slug, slug))
      .$2;

  Future<void> _selectSign(WidgetRef ref, String slug) async {
    ref.read(selectedZodiacProvider.notifier).state = slug;
    await ref.read(preferencesStorageProvider).setZodiacSign(slug);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final selected = ref.watch(selectedZodiacProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n?.horoscopeTitle ?? 'Daily Horoscope')),
      body: ListView(
        padding: AppSpacing.pagePadding,
        children: [
          Text(
            l10n?.horoscopeChooseSign ?? 'Choose your sign',
            style: AppTextStyles.titleSmall,
          ),
          const SizedBox(height: AppSpacing.md),
          ZodiacSignSelector(
            selected: selected,
            onSelected: (slug) => _selectSign(ref, slug),
          ),
          const SizedBox(height: AppSpacing.lg),
          if (selected == null)
            AppEmptyState(
              title: l10n?.horoscopePickPrompt ?? 'Pick a sign to begin',
              message: l10n?.horoscopePickPromptMessage ??
                  'Select your zodiac sign above to see today\'s reading.',
              icon: AppIcons.horoscope,
              variant: AppFeedbackVariant.compact,
            )
          else
            _Reading(sign: selected, label: _labelFor(selected)),
        ],
      ),
    );
  }
}

class _Reading extends ConsumerWidget {
  const _Reading({required this.sign, required this.label});

  final String sign;
  final String label;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final readingAsync = ref.watch(horoscopeReadingProvider(sign));

    return readingAsync.when(
      loading: () => const AppSkeleton(width: double.infinity, height: 180),
      error: (_, __) => AppErrorView(
        message: l10n?.horoscopeLoadError ??
            'Could not load today\'s horoscope. Try again.',
        onRetry: () => ref.invalidate(horoscopeReadingProvider(sign)),
        variant: AppFeedbackVariant.compact,
      ),
      data: (reading) {
        if (reading == null) {
          return AppEmptyState(
            title: l10n?.horoscopeUnavailableTitle ?? 'Not available yet',
            message: l10n?.horoscopeUnavailableMessage ??
                'Today\'s reading for $label isn\'t published yet. Check back soon.',
            icon: AppIcons.time,
            variant: AppFeedbackVariant.compact,
          );
        }
        return HoroscopeCard(signLabel: label, reading: reading);
      },
    );
  }
}
