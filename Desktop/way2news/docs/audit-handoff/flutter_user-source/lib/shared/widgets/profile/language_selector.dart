import 'package:flutter/material.dart';
import '../../../core/design_system/design_system.dart';
import '../../../l10n/l10n.dart';

/// Language picker grid used in onboarding and settings.
class LanguageSelector extends StatelessWidget {
  const LanguageSelector({
    super.key,
    required this.selectedCode,
    required this.onSelected,
    this.showNativeNames = true,
  });

  final String selectedCode;
  final ValueChanged<String> onSelected;
  final bool showNativeNames;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: AppSpacing.md,
        crossAxisSpacing: AppSpacing.md,
        childAspectRatio: 2.4,
      ),
      itemCount: AppL10n.supportedLocales.length,
      itemBuilder: (context, index) {
        final locale = AppL10n.supportedLocales[index];
        final code = locale.languageCode;
        final selected = code == selectedCode;
        final name = AppL10n.getLanguageName(code);

        return Semantics(
          button: true,
          selected: selected,
          label: name,
          child: Material(
            color: selected
                ? AppColors.accentMuted
                : (Theme.of(context).brightness == Brightness.dark
                    ? AppColors.surfaceDarkPressed
                    : AppColors.surfacePressed),
            borderRadius: AppRadius.card,
            child: InkWell(
              onTap: () => onSelected(code),
              borderRadius: AppRadius.card,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: AppRadius.card,
                  border: selected
                      ? Border.all(color: AppColors.brand, width: 2)
                      : Border.all(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? AppColors.dividerDark
                              : AppColors.divider,
                        ),
                ),
                child: Center(
                  child: Text(
                    name,
                    style: AppTextStyles.titleMedium.copyWith(
                      color: selected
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
  }
}
