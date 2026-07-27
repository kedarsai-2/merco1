import 'package:flutter/material.dart';
import '../../../core/design_system/design_system.dart';
import '../../../l10n/app_localizations.dart';

class PrivacyPage extends StatelessWidget {
  const PrivacyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.privacyTitle)),
      body: ListView(
        padding: AppSpacing.pagePadding,
        children: [
          Text(
            'Your data, your control',
            style: AppTextStyles.sectionHeadline.copyWith(
              color: AppColors.onSurfaceOf(context),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'This summary describes the controls currently available in the app. '
            'For privacy requests or the current published policy, contact '
            'support@way2news.com.',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.onSurfaceSecondaryOf(context),
              height: 1.6,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          _PrivacySection(
            title: l10n.privacyDataWeCollect,
            items: const [
              'Email address for authentication',
              'Language, district, and topic choices stored on this device',
              'Saved stories and account reading history',
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          _PrivacySection(
            title: l10n.privacyYourControls,
            items: const [
              'Delete saved articles at any time',
              'Sign out to remove active access from this device',
              'Change language, district, topics, and appearance',
              'Contact support about access, export, correction, or deletion requests',
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          _PrivacySection(
            title: l10n.privacyServiceOperation,
            items: const [
              'The app connects to Way2News APIs to load news and account data',
              'System notification services are used only after permission is enabled',
              'Requests may be retained where required for security or legal obligations',
            ],
          ),
        ],
      ),
    );
  }
}

class _PrivacySection extends StatelessWidget {
  const _PrivacySection({required this.title, required this.items});

  final String title;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTextStyles.feedHeadline.copyWith(
            color: AppColors.onSurfaceOf(context),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        for (final item in items)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('•  ', style: AppTextStyles.bodyMedium),
                Expanded(
                  child: Text(
                    item,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.onSurfaceSecondaryOf(context),
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
