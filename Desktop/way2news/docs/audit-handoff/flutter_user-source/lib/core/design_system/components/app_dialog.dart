import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../design_tokens.dart';
import 'app_button.dart';

/// Accessible dialog with consistent styling and reduce-motion support.
abstract final class AppDialog {
  AppDialog._();

  static Future<T?> show<T>({
    required BuildContext context,
    required String title,
    String? message,
    Widget? content,
    String confirmLabel = 'OK',
    String? cancelLabel,
    VoidCallback? onConfirm,
    VoidCallback? onCancel,
    T? confirmValue,
    T? cancelValue,
    bool destructive = false,
    bool barrierDismissible = true,
  }) {
    return showDialog<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (context) => _AppDialogWidget<T>(
        title: title,
        message: message,
        content: content,
        confirmLabel: confirmLabel,
        cancelLabel: cancelLabel,
        onConfirm: onConfirm,
        onCancel: onCancel,
        confirmValue: confirmValue,
        cancelValue: cancelValue,
        destructive: destructive,
      ),
    );
  }

  static Future<bool?> confirm({
    required BuildContext context,
    required String title,
    String? message,
    String confirmLabel = 'Confirm',
    String cancelLabel = 'Cancel',
    bool destructive = false,
  }) {
    return show<bool>(
      context: context,
      title: title,
      message: message,
      confirmLabel: confirmLabel,
      cancelLabel: cancelLabel,
      destructive: destructive,
      confirmValue: true,
      cancelValue: false,
    );
  }
}

class _AppDialogWidget<T> extends StatelessWidget {
  const _AppDialogWidget({
    required this.title,
    this.message,
    this.content,
    required this.confirmLabel,
    this.cancelLabel,
    this.onConfirm,
    this.onCancel,
    this.confirmValue,
    this.cancelValue,
    this.destructive = false,
  });

  final String title;
  final String? message;
  final Widget? content;
  final String confirmLabel;
  final String? cancelLabel;
  final VoidCallback? onConfirm;
  final VoidCallback? onCancel;
  final T? confirmValue;
  final T? cancelValue;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Dialog(
      backgroundColor:
          isDark ? AppColors.surfaceDarkRaised : AppColors.surfaceRaised,
      shape: RoundedRectangleBorder(borderRadius: AppRadius.dialog),
      insetPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: AppTextStyles.sectionHeadline.copyWith(
                color: AppColors.onSurfaceOf(context),
              ),
            ),
            if (message != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                message!,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.onSurfaceSecondaryOf(context),
                ),
              ),
            ],
            if (content != null) ...[
              const SizedBox(height: AppSpacing.base),
              content!,
            ],
            const SizedBox(height: AppSpacing.xl),
            Row(
              children: [
                if (cancelLabel != null) ...[
                  Expanded(
                    child: AppButton.secondary(
                      label: cancelLabel!,
                      onPressed: () {
                        onCancel?.call();
                        Navigator.of(context).pop(cancelValue);
                      },
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                ],
                Expanded(
                  child: AppButton(
                    label: confirmLabel,
                    variant: destructive
                        ? AppButtonVariant.destructive
                        : AppButtonVariant.primary,
                    onPressed: () {
                      onConfirm?.call();
                      Navigator.of(context).pop(confirmValue);
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
