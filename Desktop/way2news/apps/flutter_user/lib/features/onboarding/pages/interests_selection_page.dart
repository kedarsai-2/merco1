import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design_system/design_system.dart';
import '../../../core/storage/storage_providers.dart';
import '../widgets/onboarding_step_scaffold.dart';

class InterestsSelectionPage extends ConsumerStatefulWidget {
  const InterestsSelectionPage({super.key});

  @override
  ConsumerState<InterestsSelectionPage> createState() =>
      _InterestsSelectionPageState();
}

class _InterestsSelectionPageState
    extends ConsumerState<InterestsSelectionPage> {
  static const int _minInterests = 3;
  static const int _maxInterests = 8;

  final Set<String> _selectedInterests = {};

  static const List<_InterestOption> _allInterests = [
    _InterestOption('Politics', 'రాజకీయాలు'),
    _InterestOption('Sports', 'క్రీడలు'),
    _InterestOption('Entertainment', 'వినోదం'),
    _InterestOption('Technology', 'టెక్నాలజీ వార్తలు'),
    _InterestOption('Business', 'వ్యాపారం మరియు మార్కెట్లు'),
    _InterestOption('Health', 'ఆరోగ్యం'),
    _InterestOption('Education', 'విద్య మరియు ఉద్యోగాలు'),
    _InterestOption('Science', 'సైన్స్ మరియు కొత్త ఆవిష్కరణలు'),
    _InterestOption('Environment', 'పర్యావరణం మరియు వాతావరణ మార్పులు'),
    _InterestOption('Lifestyle', 'జీవనశైలి'),
    _InterestOption('Crime', 'క్రైమ్ మరియు భద్రత'),
    _InterestOption('Weather', 'వాతావరణ సూచనలు'),
  ];

  @override
  void initState() {
    super.initState();
    _selectedInterests.addAll(
      ref.read(preferencesStorageProvider).interests,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref
            .read(preferencesStorageProvider)
            .setOnboardingResumePath('/interests');
      }
    });
  }

  Future<void> _toggleInterest(String interest) async {
    if (_selectedInterests.contains(interest)) {
      setState(() => _selectedInterests.remove(interest));
      await ref
          .read(preferencesStorageProvider)
          .setInterests(_selectedInterests);
      return;
    }

    if (_selectedInterests.length >= _maxInterests) {
      if (!mounted) return;
      AppSnackbar.show(
        context,
        message: OnboardingCopy.text(
          context,
          'You can select up to 8 interests',
          'మీరు గరిష్టంగా 8 ఆసక్తులను ఎంచుకోవచ్చు',
        ),
        type: AppSnackbarType.warning,
      );
      return;
    }

    setState(() => _selectedInterests.add(interest));
    await ref.read(preferencesStorageProvider).setInterests(_selectedInterests);
  }

  Future<void> _continue() async {
    if (_selectedInterests.length < _minInterests) {
      AppSnackbar.show(
        context,
        message: OnboardingCopy.text(
          context,
          'Please select at least 3 interests',
          'దయచేసి కనీసం 3 ఆసక్తులను ఎంచుకోండి',
        ),
        type: AppSnackbarType.warning,
      );
      return;
    }
    final prefs = ref.read(preferencesStorageProvider);
    await prefs.setInterests(_selectedInterests);
    await prefs.setOnboardingResumePath('/onboarding/notifications');
    if (mounted) context.go('/onboarding/notifications');
  }

  Future<void> _skip() async {
    final prefs = ref.read(preferencesStorageProvider);
    await prefs.setInterests({});
    await prefs.setOnboardingResumePath('/onboarding/notifications');
    if (mounted) context.go('/onboarding/notifications');
  }

  Future<void> _back() async {
    await ref
        .read(preferencesStorageProvider)
        .setOnboardingResumePath('/district');
    if (mounted) context.go('/district');
  }

  @override
  Widget build(BuildContext context) {
    final telugu = OnboardingCopy.isTelugu(context);
    final selectedCount = _selectedInterests.length;

    return OnboardingStepScaffold(
      currentStep: 3,
      totalSteps: 4,
      onBackPressed: _back,
      trailing: TextButton(
        onPressed: _skip,
        child: Text(OnboardingCopy.text(context, 'Skip', 'దాటవేయి')),
      ),
      title: OnboardingCopy.text(
        context,
        'Choose topics you want easy access to',
        'సులభంగా చూడాలనుకునే అంశాలను ఎంచుకోండి',
      ),
      subtitle: OnboardingCopy.text(
        context,
        'Select 3 to 8 topics, or Skip to continue without topic choices. These are saved locally until backend preference sync is available.',
        '3 నుంచి 8 అంశాలను ఎంచుకోండి, లేదా అంశాల ఎంపిక లేకుండా కొనసాగడానికి దాటవేయండి. బ్యాకెండ్ ప్రిఫరెన్స్ సింక్ అందుబాటులోకి వచ్చే వరకు ఇవి స్థానికంగా సేవ్ అవుతాయి.',
      ),
      primaryLabel: OnboardingCopy.text(context, 'Continue', 'కొనసాగించు'),
      onPrimaryPressed: _continue,
      secondaryLabel: OnboardingCopy.text(
        context,
        'Continue without topics',
        'అంశాలు లేకుండా కొనసాగండి',
      ),
      onSecondaryPressed: _skip,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            liveRegion: true,
            child: Text(
              OnboardingCopy.text(
                context,
                '$selectedCount selected. Minimum 3, maximum 8.',
                '$selectedCount ఎంచుకున్నారు. కనీసం 3, గరిష్టం 8.',
              ),
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.onSurfaceSecondaryOf(context),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          ..._allInterests.map((interest) {
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: OnboardingChoiceCard(
                label: telugu ? interest.teluguLabel : interest.value,
                selected: _selectedInterests.contains(interest.value),
                onTap: () => _toggleInterest(interest.value),
                description: telugu ? interest.value : interest.teluguLabel,
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _InterestOption {
  const _InterestOption(this.value, this.teluguLabel);

  final String value;
  final String teluguLabel;
}
