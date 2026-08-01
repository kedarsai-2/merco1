import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/storage/storage_providers.dart';

class DistrictSelectionPage extends ConsumerStatefulWidget {
  const DistrictSelectionPage({super.key});

  @override
  ConsumerState<DistrictSelectionPage> createState() =>
      _DistrictSelectionPageState();
}

class _DistrictSelectionPageState extends ConsumerState<DistrictSelectionPage> {
  String? _selectedDistrict;

  final List<String> _districts = [
    'Guntur',
    'Vijayawada',
    'Visakhapatnam',
    'Vizianagaram',
    'Srikakulam',
    'East Godavari',
    'West Godavari',
    'Krishna',
    'Prakasam',
    'Nellore',
    'Chittoor',
    'Anantapur',
    'Kurnool',
    'Kadapa',
  ];

  @override
  void initState() {
    super.initState();
    _selectedDistrict = ref.read(preferencesStorageProvider).district;
  }

  Future<void> _continue() async {
    final prefs = ref.read(preferencesStorageProvider);
    if (_selectedDistrict != null) {
      await prefs.setDistrict(_selectedDistrict);
      if (mounted) context.go('/interests');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Select your district')),
      body: Padding(
        padding: AppSpacing.pagePadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Get news specific to your location',
              style: AppTextStyles.bodyLarge.copyWith(
                color: AppColors.onSurfaceSecondaryOf(context),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth >= 720
                      ? 4
                      : constraints.maxWidth >= 480
                          ? 3
                          : 2;
                  return GridView.builder(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      childAspectRatio: 1.6,
                      crossAxisSpacing: AppSpacing.md,
                      mainAxisSpacing: AppSpacing.sm,
                    ),
                    itemCount: _districts.length,
                    itemBuilder: (context, index) {
                      final district = _districts[index];
                      final isSelected = _selectedDistrict == district;

                      return Semantics(
                        button: true,
                        selected: isSelected,
                        label: district,
                        child: InkWell(
                          onTap: () =>
                              setState(() => _selectedDistrict = district),
                          borderRadius: AppRadius.card,
                          child: Container(
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.brand
                                    : AppColors.outlineOf(context),
                                width: isSelected ? 2 : 1,
                              ),
                              borderRadius: AppRadius.card,
                              color: isSelected
                                  ? AppColors.brand.withValues(alpha: 0.1)
                                  : null,
                            ),
                            child: Center(
                              child: Padding(
                                padding: const EdgeInsets.all(AppSpacing.sm),
                                child: Text(
                                  district,
                                  style: TextStyle(
                                    fontWeight: isSelected
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: isSelected
                                        ? AppColors.brand
                                        : AppColors.onSurfaceOf(context),
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            FilledButton(
              onPressed: _selectedDistrict != null ? _continue : null,
              child: const Text('Continue'),
            ),
          ],
        ),
      ),
    );
  }
}
