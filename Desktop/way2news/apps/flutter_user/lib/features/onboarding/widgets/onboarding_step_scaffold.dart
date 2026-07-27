import 'package:flutter/material.dart';

import '../../../core/design_system/design_system.dart';
import '../../../l10n/app_localizations.dart';

class OnboardingStepScaffold extends StatelessWidget {
  const OnboardingStepScaffold({
    super.key,
    required this.currentStep,
    required this.totalSteps,
    required this.title,
    required this.subtitle,
    required this.child,
    required this.primaryLabel,
    required this.onPrimaryPressed,
    this.primaryEnabled = true,
    this.secondaryLabel,
    this.onSecondaryPressed,
    this.onBackPressed,
    this.trailing,
    this.isPrimaryLoading = false,
  });

  final int currentStep;
  final int totalSteps;
  final String title;
  final String subtitle;
  final Widget child;
  final String primaryLabel;
  final VoidCallback? onPrimaryPressed;
  final bool primaryEnabled;
  final String? secondaryLabel;
  final VoidCallback? onSecondaryPressed;
  final VoidCallback? onBackPressed;
  final Widget? trailing;
  final bool isPrimaryLoading;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.semanticOf(context);
    final l10n = AppLocalizations.of(context);
    final progress = currentStep / totalSteps;

    return Scaffold(
      appBar: AppBar(
        leading: onBackPressed == null
            ? null
            : IconButton(
                icon: const Icon(AppIcons.back),
                tooltip: l10n?.cancel ?? 'Back',
                onPressed: onBackPressed,
              ),
        title: Text(
          l10n?.pageOfPages(currentStep, totalSteps) ??
              'Step $currentStep of $totalSteps',
          style: AppTextStyles.labelLarge,
        ),
        actions: trailing == null ? null : [trailing!],
      ),
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: AppSpacing.pagePadding.copyWith(
                bottom: AppSpacing.xxl + 128,
              ),
              sliver: SliverList.list(
                children: [
                  Semantics(
                    label: OnboardingCopy.text(
                      context,
                      'Onboarding progress: step $currentStep of $totalSteps',
                      'ఆన్‌బోర్డింగ్ పురోగతి: $totalSteps లో $currentStep దశ',
                    ),
                    value: '${(progress * 100).round()} percent',
                    child: ClipRRect(
                      borderRadius: AppRadius.button,
                      child: LinearProgressIndicator(
                        minHeight: 8,
                        value: progress,
                        backgroundColor: colors.divider,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  Text(
                    title,
                    style: AppTextStyles.headlineMedium.copyWith(
                      color: AppColors.onSurfaceOf(context),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    subtitle,
                    style: AppTextStyles.bodyLarge.copyWith(
                      color: AppColors.onSurfaceSecondaryOf(context),
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  child,
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.base,
            AppSpacing.sm,
            AppSpacing.base,
            AppSpacing.base,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FilledButton(
                onPressed: primaryEnabled && !isPrimaryLoading
                    ? onPrimaryPressed
                    : null,
                style: FilledButton.styleFrom(
                  minimumSize:
                      const Size.fromHeight(AppTouchTarget.buttonHeight),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.base,
                    vertical: AppSpacing.md,
                  ),
                ),
                child: isPrimaryLoading
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(
                        primaryLabel,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                      ),
              ),
              if (secondaryLabel != null && onSecondaryPressed != null) ...[
                const SizedBox(height: AppSpacing.sm),
                TextButton(
                  onPressed: isPrimaryLoading ? null : onSecondaryPressed,
                  child: Text(
                    secondaryLabel!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class OnboardingChoiceCard extends StatelessWidget {
  const OnboardingChoiceCard({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.description,
  });

  final String label;
  final String? description;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.semanticOf(context);
    final borderColor = selected ? colors.primary : colors.divider;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      value: selected ? 'Selected' : 'Not selected',
      child: Material(
        color:
            selected ? colors.primary.withValues(alpha: 0.08) : colors.surface,
        borderRadius: AppRadius.card,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.card,
          child: Container(
            width: double.infinity,
            padding: AppSpacing.cardPadding,
            decoration: BoxDecoration(
              borderRadius: AppRadius.card,
              border: Border.all(color: borderColor, width: selected ? 2 : 1),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  selected
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: selected ? colors.primary : colors.textMuted,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: AppTextStyles.titleMedium.copyWith(
                          color: AppColors.onSurfaceOf(context),
                          fontWeight:
                              selected ? FontWeight.w800 : FontWeight.w600,
                          height: 1.25,
                        ),
                      ),
                      if (description != null) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          description!,
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.onSurfaceSecondaryOf(context),
                            height: 1.35,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class OnboardingCopy {
  const OnboardingCopy._();

  static bool isTelugu(BuildContext context) =>
      Localizations.localeOf(context).languageCode == 'te';

  static String text(BuildContext context, String en, String te) =>
      isTelugu(context) ? te : en;
}
