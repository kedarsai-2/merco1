import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design_system/design_system.dart';
import '../../../core/storage/storage_providers.dart';
import '../../../l10n/app_localizations.dart';
import '../../location/domain/models/hyperlocal_models.dart';
import '../../location/presentation/providers/hyperlocal_providers.dart';
import '../widgets/onboarding_step_scaffold.dart';

class MandalSelectionPage extends ConsumerStatefulWidget {
  const MandalSelectionPage({super.key});

  @override
  ConsumerState<MandalSelectionPage> createState() =>
      _MandalSelectionPageState();
}

class _MandalSelectionPageState extends ConsumerState<MandalSelectionPage> {
  String? _selectedMandalId;

  @override
  void initState() {
    super.initState();
    _selectedMandalId = ref.read(preferencesStorageProvider).mandalId;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(preferencesStorageProvider).setOnboardingResumePath('/mandal');
      }
    });
  }

  Future<void> _select(Mandal mandal) async {
    setState(() => _selectedMandalId = mandal.id);
    await ref
        .read(preferencesStorageProvider)
        .setMandal(id: mandal.id, name: mandal.name);
  }

  Future<void> _continue() async {
    final prefs = ref.read(preferencesStorageProvider);
    if (_selectedMandalId != null) {
      await prefs.setOnboardingResumePath('/locality');
      if (mounted) context.go('/locality');
    } else {
      await prefs.setOnboardingResumePath('/interests');
      if (mounted) context.go('/interests');
    }
  }

  Future<void> _skip() async {
    final prefs = ref.read(preferencesStorageProvider);
    await prefs.setMandal(id: null);
    await prefs.setOnboardingResumePath('/interests');
    if (mounted) context.go('/interests');
  }

  Future<void> _back() async {
    await ref
        .read(preferencesStorageProvider)
        .setOnboardingResumePath('/district');
    if (mounted) context.go('/district');
  }

  @override
  Widget build(BuildContext context) {
    final district = ref.watch(preferencesStorageProvider).district;
    final districtIdAsync = district == null
        ? const AsyncValue<String?>.data(null)
        : ref.watch(districtIdForNameProvider(district));

    return OnboardingStepScaffold(
      currentStep: 3,
      totalSteps: 6,
      onBackPressed: _back,
      title: OnboardingCopy.text(
          context, 'Pick your mandal', 'మీ మండలాన్ని ఎంచుకోండి'),
      subtitle: OnboardingCopy.text(
        context,
        'Narrow news to your sub-district. Optional — you can skip this.',
        'వార్తలను మీ మండలానికి కుదించండి. ఐచ్ఛికం — మీరు దీన్ని దాటవేయవచ్చు.',
      ),
      primaryLabel: OnboardingCopy.text(context, 'Continue', 'కొనసాగించు'),
      primaryEnabled: true,
      onPrimaryPressed: _continue,
      secondaryLabel: OnboardingCopy.text(context, 'Skip', 'దాటవేయి'),
      onSecondaryPressed: _skip,
      child: districtIdAsync.when(
        loading: () => const _MandalListSkeleton(),
        error: (_, __) => _MandalUnavailable(onSkip: _skip),
        data: (districtId) {
          if (districtId == null) return _MandalUnavailable(onSkip: _skip);
          return _MandalList(
            districtId: districtId,
            selectedMandalId: _selectedMandalId,
            onSelect: _select,
            onSkip: _skip,
          );
        },
      ),
    );
  }
}

class _MandalList extends ConsumerWidget {
  const _MandalList({
    required this.districtId,
    required this.selectedMandalId,
    required this.onSelect,
    required this.onSkip,
  });

  final String districtId;
  final String? selectedMandalId;
  final ValueChanged<Mandal> onSelect;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mandalsAsync = ref.watch(mandalsProvider(districtId));
    final telugu = OnboardingCopy.isTelugu(context);

    return mandalsAsync.when(
      loading: () => const _MandalListSkeleton(),
      error: (_, __) => _MandalUnavailable(onSkip: onSkip),
      data: (mandals) {
        if (mandals.isEmpty) return _MandalUnavailable(onSkip: onSkip);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: mandals.map((mandal) {
            final label = telugu && (mandal.nameTe?.isNotEmpty ?? false)
                ? mandal.nameTe!
                : mandal.name;
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: OnboardingChoiceCard(
                label: label,
                selected: selectedMandalId == mandal.id,
                onTap: () => onSelect(mandal),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

class _MandalListSkeleton extends StatelessWidget {
  const _MandalListSkeleton();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: List.generate(
        6,
        (_) => const Padding(
          padding: EdgeInsets.only(bottom: AppSpacing.sm),
          child: AppSkeleton(width: double.infinity, height: 56),
        ),
      ),
    );
  }
}

class _MandalUnavailable extends StatelessWidget {
  const _MandalUnavailable({required this.onSkip});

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
              'No mandals available for your district yet.',
              'మీ జిల్లాకు ఇంకా మండలాలు అందుబాటులో లేవు.',
            ),
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.onSurfaceSecondaryOf(context),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            label: AppLocalizations.of(context)?.skip ??
                OnboardingCopy.text(context, 'Continue', 'కొనసాగించు'),
            onPressed: onSkip,
            variant: AppButtonVariant.secondary,
          ),
        ],
      ),
    );
  }
}
