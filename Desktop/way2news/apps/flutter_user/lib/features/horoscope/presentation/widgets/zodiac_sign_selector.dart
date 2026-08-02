import 'package:flutter/material.dart';

import '../../../../core/design_system/design_system.dart';
import '../providers/horoscope_providers.dart';

class ZodiacSignSelector extends StatelessWidget {
  const ZodiacSignSelector({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final String? selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: AppSpacing.sm,
      crossAxisSpacing: AppSpacing.sm,
      childAspectRatio: 1.1,
      children: zodiacSigns.map((sign) {
        final isSelected = selected == sign.$1;
        return _ZodiacTile(
          label: sign.$2,
          selected: isSelected,
          onTap: () => onSelected(sign.$1),
        );
      }).toList(),
    );
  }
}

class _ZodiacTile extends StatelessWidget {
  const _ZodiacTile({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.semanticOf(context);
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.card,
        child: Container(
          decoration: BoxDecoration(
            color: selected
                ? AppColors.brandLightOf(context)
                : AppColors.surfaceRaisedOf(context),
            borderRadius: AppRadius.card,
            border: Border.all(
              color: selected ? colors.primary : AppColors.dividerOf(context),
              width: selected ? 2 : 1,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                AppIcons.horoscope,
                color: selected
                    ? colors.primary
                    : AppColors.onSurfaceSecondaryOf(context),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                label,
                style: AppTextStyles.labelSmall.copyWith(
                  color: selected
                      ? colors.primary
                      : AppColors.onSurfaceSecondaryOf(context),
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
