import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design_system/design_system.dart';
import '../../../core/storage/storage_providers.dart';
import '../../../l10n/l10n.dart';
import '../widgets/onboarding_step_scaffold.dart';

class LanguageSelectionPage extends ConsumerStatefulWidget {
  const LanguageSelectionPage({super.key});

  @override
  ConsumerState<LanguageSelectionPage> createState() =>
      _LanguageSelectionPageState();
}

class _LanguageSelectionPageState extends ConsumerState<LanguageSelectionPage> {
  late String _selectedCode;

  @override
  void initState() {
    super.initState();
    final prefs = ref.read(preferencesStorageProvider);
    _selectedCode = prefs.languageCode;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref
            .read(preferencesStorageProvider)
            .setOnboardingResumePath('/language');
      }
    });
  }

  Future<void> _selectLanguage(String code) async {
    setState(() => _selectedCode = code);
    await ref.read(preferencesStorageProvider).setLanguageCode(code);
  }

  Future<void> _continue() async {
    final prefs = ref.read(preferencesStorageProvider);
    await prefs.setLanguageCode(_selectedCode);
    await prefs.setOnboardingResumePath('/district');
    if (mounted) context.go('/district');
  }

  @override
  Widget build(BuildContext context) {
    final telugu = OnboardingCopy.isTelugu(context);
    return OnboardingStepScaffold(
      currentStep: 1,
      totalSteps: 4,
      title: OnboardingCopy.text(
        context,
        'Know what is happening near you, fast',
        'మీ దగ్గర ఏమి జరుగుతుందో త్వరగా తెలుసుకోండి',
      ),
      subtitle: OnboardingCopy.text(
        context,
        'Way2News opens to short, readable local stories in your language. Your choices stay on this phone unless a backend sync contract is added.',
        'వే2న్యూస్ మీ భాషలో చిన్న, చదవడానికి సులభమైన స్థానిక వార్తలను చూపిస్తుంది. బ్యాకెండ్ సింక్ ఒప్పందం వచ్చే వరకు మీ ఎంపికలు ఈ ఫోన్‌లోనే ఉంటాయి.',
      ),
      primaryLabel: OnboardingCopy.text(context, 'Continue', 'కొనసాగించు'),
      onPrimaryPressed: _continue,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _BenefitRow(
            icon: Icons.place_outlined,
            label: OnboardingCopy.text(
              context,
              'Local stories are easy to find by district.',
              'జిల్లా ఆధారంగా స్థానిక వార్తలు సులభంగా దొరుకుతాయి.',
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          _BenefitRow(
            icon: Icons.translate_rounded,
            label: OnboardingCopy.text(
              context,
              'Language changes the app text immediately.',
              'భాషను మార్చగానే యాప్ టెక్స్ట్ మారుతుంది.',
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          Text(
            OnboardingCopy.text(
              context,
              'Choose one language',
              'ఒక భాషను ఎంచుకోండి',
            ),
            style: AppTextStyles.titleMedium.copyWith(
              color: AppColors.onSurfaceOf(context),
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          ...AppL10n.supportedLocales.map((locale) {
            final code = locale.languageCode;
            final selected = _selectedCode == code;
            final name =
                telugu && code == 'te' ? 'తెలుగు' : _nativeLanguageName(code);
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: OnboardingChoiceCard(
                label: name,
                selected: selected,
                onTap: () => _selectLanguage(code),
              ),
            );
          }),
        ],
      ),
    );
  }
}

String _nativeLanguageName(String code) {
  return switch (code) {
    'en' => 'English',
    'te' => 'తెలుగు (Telugu)',
    _ => AppL10n.getLanguageName(code),
  };
}

class _BenefitRow extends StatelessWidget {
  const _BenefitRow({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.brand, size: 24),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Text(
            label,
            style: AppTextStyles.bodyMedium.copyWith(height: 1.35),
          ),
        ),
      ],
    );
  }
}
