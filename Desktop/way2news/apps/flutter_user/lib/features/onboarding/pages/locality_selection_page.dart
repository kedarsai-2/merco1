import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design_system/design_system.dart';
import '../../../core/storage/storage_providers.dart';
import '../../location/domain/models/hyperlocal_models.dart';
import '../../location/presentation/providers/hyperlocal_providers.dart';
import '../widgets/onboarding_step_scaffold.dart';

class LocalitySelectionPage extends ConsumerStatefulWidget {
  const LocalitySelectionPage({super.key});

  @override
  ConsumerState<LocalitySelectionPage> createState() =>
      _LocalitySelectionPageState();
}

class _LocalitySelectionPageState extends ConsumerState<LocalitySelectionPage> {
  String? _selectedLocalityId;

  @override
  void initState() {
    super.initState();
    _selectedLocalityId = ref.read(preferencesStorageProvider).localityId;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref
            .read(preferencesStorageProvider)
            .setOnboardingResumePath('/locality');
      }
    });
  }

  Future<void> _select(Locality locality) async {
    setState(() => _selectedLocalityId = locality.id);
    await ref
        .read(preferencesStorageProvider)
        .setLocality(id: locality.id, name: locality.name);
  }

  Future<void> _continue() async {
    await ref
        .read(preferencesStorageProvider)
        .setOnboardingResumePath('/interests');
    if (mounted) context.go('/interests');
  }

  Future<void> _skip() async {
    final prefs = ref.read(preferencesStorageProvider);
    await prefs.setLocality(id: null);
    await prefs.setOnboardingResumePath('/interests');
    if (mounted) context.go('/interests');
  }

  Future<void> _back() async {
    await ref
        .read(preferencesStorageProvider)
        .setOnboardingResumePath('/mandal');
    if (mounted) context.go('/mandal');
  }

  @override
  Widget build(BuildContext context) {
    final mandalId = ref.watch(preferencesStorageProvider).mandalId;
    final telugu = OnboardingCopy.isTelugu(context);

    return OnboardingStepScaffold(
      currentStep: 4,
      totalSteps: 6,
      onBackPressed: _back,
      title: OnboardingCopy.text(
        context,
        'Pick your locality',
        'మీ ప్రాంతాన్ని ఎంచుకోండి',
      ),
      subtitle: OnboardingCopy.text(
        context,
        'Get street-level news for your village or neighbourhood. Optional.',
        'మీ గ్రామం లేదా ప్రాంతానికి వార్తలు పొందండి. ఐచ్ఛికం.',
      ),
      primaryLabel: OnboardingCopy.text(context, 'Continue', 'కొనసాగించు'),
      onPrimaryPressed: _continue,
      secondaryLabel: OnboardingCopy.text(context, 'Skip', 'దాటవేయి'),
      onSecondaryPressed: _skip,
      child: mandalId == null
          ? _LocalityUnavailable(onSkip: _skip)
          : _LocalityList(
              mandalId: mandalId,
              telugu: telugu,
              selectedLocalityId: _selectedLocalityId,
              onSelect: _select,
              onSkip: _skip,
            ),
    );
  }
}

class _LocalityList extends ConsumerWidget {
  const _LocalityList({
    required this.mandalId,
    required this.telugu,
    required this.selectedLocalityId,
    required this.onSelect,
    required this.onSkip,
  });

  final String mandalId;
  final bool telugu;
  final String? selectedLocalityId;
  final ValueChanged<Locality> onSelect;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localitiesAsync = ref.watch(localitiesProvider(mandalId));

    return localitiesAsync.when(
      loading: () => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: List.generate(
          6,
          (_) => const Padding(
            padding: EdgeInsets.only(bottom: AppSpacing.sm),
            child: AppSkeleton(width: double.infinity, height: 56),
          ),
        ),
      ),
      error: (_, __) => _LocalityUnavailable(onSkip: onSkip),
      data: (localities) {
        if (localities.isEmpty) return _LocalityUnavailable(onSkip: onSkip);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: localities.map((locality) {
            final label = telugu && (locality.nameTe?.isNotEmpty ?? false)
                ? locality.nameTe!
                : locality.name;
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: OnboardingChoiceCard(
                label: label,
                selected: selectedLocalityId == locality.id,
                onTap: () => onSelect(locality),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

class _LocalityUnavailable extends StatelessWidget {
  const _LocalityUnavailable({required this.onSkip});

  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
      child: Column(
        children: [
          Icon(
            AppIcons.location,
            size: 40,
            color: AppColors.onSurfaceSecondaryOf(context),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            OnboardingCopy.text(
              context,
              'No localities available for your mandal yet.',
              'మీ మండలానికి ఇంకా ప్రాంతాలు అందుబాటులో లేవు.',
            ),
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.onSurfaceSecondaryOf(context),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            label: OnboardingCopy.text(context, 'Continue', 'కొనసాగించు'),
            onPressed: onSkip,
            variant: AppButtonVariant.secondary,
          ),
        ],
      ),
    );
  }
}
