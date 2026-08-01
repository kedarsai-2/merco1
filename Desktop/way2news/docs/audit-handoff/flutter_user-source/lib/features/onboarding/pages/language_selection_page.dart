import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/storage/storage_providers.dart';
import '../../../shared/widgets/widgets.dart';

class LanguageSelectionPage extends ConsumerWidget {
  const LanguageSelectionPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedCode = ref.watch(preferencesStorageProvider).languageCode;

    return Scaffold(
      appBar: AppBar(title: const Text('Choose your language')),
      body: Padding(
        padding: AppSpacing.pagePadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Read news in your preferred language.',
              style: AppTextStyles.bodyLarge.copyWith(
                color: AppColors.onSurfaceSecondaryOf(context),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Expanded(
              child: LanguageSelector(
                selectedCode: selectedCode,
                onSelected: (code) async {
                  await ref
                      .read(preferencesStorageProvider)
                      .setLanguageCode(code);
                  if (context.mounted) context.go('/district');
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
