import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/storage/storage_providers.dart';

class InterestsSelectionPage extends ConsumerStatefulWidget {
  const InterestsSelectionPage({super.key});

  @override
  ConsumerState<InterestsSelectionPage> createState() =>
      _InterestsSelectionPageState();
}

class _InterestsSelectionPageState
    extends ConsumerState<InterestsSelectionPage> {
  final Set<String> _selectedInterests = {};
  final List<String> _allInterests = [
    'Politics',
    'Sports',
    'Entertainment',
    'Technology',
    'Business',
    'Health',
    'Education',
    'Science',
    'Environment',
    'Lifestyle',
    'Crime',
    'Weather'
  ];

  @override
  void initState() {
    super.initState();
    _selectedInterests.addAll(
      ref.read(preferencesStorageProvider).interests,
    );
  }

  void _toggleInterest(String interest) {
    setState(() {
      if (_selectedInterests.contains(interest)) {
        _selectedInterests.remove(interest);
      } else {
        if (_selectedInterests.length < 8) {
          _selectedInterests.add(interest);
        } else {
          AppSnackbar.show(
            context,
            message: 'You can select up to 8 interests',
            type: AppSnackbarType.warning,
          );
        }
      }
    });
  }

  Future<void> _continue() async {
    final prefs = ref.read(preferencesStorageProvider);
    if (_selectedInterests.length >= 3) {
      await prefs.setInterests(_selectedInterests);
      if (mounted) context.go('/onboarding/notifications');
    } else {
      AppSnackbar.show(
        context,
        message: 'Please select at least 3 interests',
        type: AppSnackbarType.warning,
      );
    }
  }

  Future<void> _skip() async {
    await ref.read(preferencesStorageProvider).setInterests({});
    if (mounted) context.go('/onboarding/notifications');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Choose your interests'),
        actions: [
          TextButton(
            onPressed: _skip,
            child: const Text('Skip'),
          ),
        ],
      ),
      body: Padding(
        padding: AppSpacing.pagePadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Select topics you\'re interested in (3-8)',
              style: AppTextStyles.bodyLarge.copyWith(
                color: AppColors.onSurfaceSecondaryOf(context),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: _allInterests.map((interest) {
                final isSelected = _selectedInterests.contains(interest);

                return FilterChip(
                  label: Text(interest),
                  selected: isSelected,
                  onSelected: (_) => _toggleInterest(interest),
                  selectedColor: AppColors.brand.withValues(alpha: 0.1),
                  labelStyle: TextStyle(
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected ? AppColors.brand : null,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.xl),
            LinearProgressIndicator(
              value: _selectedInterests.length / 8,
              backgroundColor: AppColors.outlineOf(context),
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.brand),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              '${_selectedInterests.length} of 8 selected',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySmall,
            ),
            const SizedBox(height: AppSpacing.xl),
            FilledButton(
              onPressed: _selectedInterests.length >= 3 ? _continue : null,
              child: const Text('Continue'),
            ),
          ],
        ),
      ),
    );
  }
}
