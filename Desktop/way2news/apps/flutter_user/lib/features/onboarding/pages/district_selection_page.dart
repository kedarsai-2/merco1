import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design_system/design_system.dart';
import '../../../core/storage/storage_providers.dart';
import '../widgets/onboarding_step_scaffold.dart';

class DistrictSelectionPage extends ConsumerStatefulWidget {
  const DistrictSelectionPage({super.key});

  @override
  ConsumerState<DistrictSelectionPage> createState() =>
      _DistrictSelectionPageState();
}

class _DistrictSelectionPageState extends ConsumerState<DistrictSelectionPage> {
  String? _selectedDistrict;

  static const List<_DistrictOption> _districts = [
    _DistrictOption('Guntur', 'గుంటూరు'),
    _DistrictOption('Vijayawada', 'విజయవాడ'),
    _DistrictOption('Visakhapatnam', 'విశాఖపట్నం'),
    _DistrictOption('Vizianagaram', 'విజయనగరం'),
    _DistrictOption('Srikakulam', 'శ్రీకాకుళం'),
    _DistrictOption('East Godavari', 'తూర్పు గోదావరి'),
    _DistrictOption('West Godavari', 'పశ్చిమ గోదావరి'),
    _DistrictOption('Dr. B. R. Ambedkar Konaseema',
        'డాక్టర్ బి. ఆర్. అంబేడ్కర్ కోనసీమ జిల్లా'),
    _DistrictOption('Alluri Sitharama Raju', 'అల్లూరి సీతారామరాజు జిల్లా'),
    _DistrictOption('Sri Potti Sriramulu Nellore',
        'శ్రీ పొట్టి శ్రీరాములు నెల్లూరు జిల్లా'),
    _DistrictOption('Krishna', 'కృష్ణా'),
    _DistrictOption('Prakasam', 'ప్రకాశం'),
    _DistrictOption('Chittoor', 'చిత్తూరు'),
    _DistrictOption('Anantapur', 'అనంతపురం'),
    _DistrictOption('Kurnool', 'కర్నూలు'),
    _DistrictOption('Kadapa', 'కడప'),
  ];

  @override
  void initState() {
    super.initState();
    final prefs = ref.read(preferencesStorageProvider);
    _selectedDistrict = prefs.district;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref
            .read(preferencesStorageProvider)
            .setOnboardingResumePath('/district');
      }
    });
  }

  Future<void> _selectDistrict(String district) async {
    setState(() => _selectedDistrict = district);
    await ref.read(preferencesStorageProvider).setDistrict(district);
  }

  Future<void> _continue() async {
    final district = _selectedDistrict;
    if (district == null) return;
    final prefs = ref.read(preferencesStorageProvider);
    await prefs.setDistrict(district);
    // Changing district invalidates any previously chosen mandal/locality.
    await prefs.setMandal(id: null);
    await prefs.setOnboardingResumePath('/mandal');
    if (mounted) context.go('/mandal');
  }

  Future<void> _back() async {
    await ref
        .read(preferencesStorageProvider)
        .setOnboardingResumePath('/language');
    if (mounted) context.go('/language');
  }

  @override
  Widget build(BuildContext context) {
    final telugu = OnboardingCopy.isTelugu(context);
    final selected = _selectedDistrict;

    return OnboardingStepScaffold(
      currentStep: 2,
      totalSteps: 6,
      onBackPressed: _back,
      title: OnboardingCopy.text(
        context,
        'Pick one district',
        'ఒక జిల్లాను ఎంచుకోండి',
      ),
      subtitle: OnboardingCopy.text(
        context,
        'Your district scopes local news. Next you can go deeper to your mandal and locality.',
        'మీ జిల్లా స్థానిక వార్తలను నిర్ణయిస్తుంది. తర్వాత మీ మండలం, ప్రాంతం వరకు వెళ్లవచ్చు.',
      ),
      primaryLabel: OnboardingCopy.text(context, 'Continue', 'కొనసాగించు'),
      primaryEnabled: selected != null,
      onPrimaryPressed: _continue,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            OnboardingCopy.text(
              context,
              'Required: choose exactly 1 district',
              'అవసరం: ఖచ్చితంగా 1 జిల్లాను ఎంచుకోండి',
            ),
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.onSurfaceSecondaryOf(context),
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          ..._districts.map((district) {
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: OnboardingChoiceCard(
                label: telugu ? district.teluguLabel : district.value,
                selected: selected == district.value,
                onTap: () => _selectDistrict(district.value),
                description: telugu ? district.value : district.teluguLabel,
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _DistrictOption {
  const _DistrictOption(this.value, this.teluguLabel);

  final String value;
  final String teluguLabel;
}
