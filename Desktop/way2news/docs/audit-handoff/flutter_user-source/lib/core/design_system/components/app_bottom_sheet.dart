import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../design_tokens.dart';

/// Bottom sheet with drag handle, safe-area padding, and slide-up animation.
abstract final class AppBottomSheet {
  AppBottomSheet._();

  static Future<T?> show<T>({
    required BuildContext context,
    required Widget child,
    String? title,
    bool showDragHandle = true,
    bool isDismissible = true,
    bool enableDrag = true,
    double? maxHeightFraction,
    double? maxHeight,
    bool useSafeArea = true,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      isDismissible: isDismissible,
      enableDrag: enableDrag,
      useSafeArea: useSafeArea,
      backgroundColor: Colors.transparent,
      builder: (context) => _AppBottomSheetContent(
        title: title,
        showDragHandle: showDragHandle,
        maxHeightFraction: maxHeightFraction ?? 0.9,
        maxHeight: maxHeight,
        child: child,
      ),
    );
  }

  static Future<T?> showList<T>({
    required BuildContext context,
    required String title,
    required List<AppBottomSheetAction> actions,
  }) {
    return show<T>(
      context: context,
      title: title,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final action in actions)
            ListTile(
              leading: action.icon != null ? Icon(action.icon) : null,
              title: Text(
                action.label,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: action.destructive
                      ? AppColors.error
                      : AppColors.onSurfaceOf(context),
                ),
              ),
              onTap: () => Navigator.of(context).pop(action.value),
            ),
        ],
      ),
    );
  }
}

class AppBottomSheetAction<T> {
  const AppBottomSheetAction({
    required this.label,
    this.icon,
    this.value,
    this.destructive = false,
  });

  final String label;
  final IconData? icon;
  final T? value;
  final bool destructive;
}

class _AppBottomSheetContent extends StatelessWidget {
  const _AppBottomSheetContent({
    required this.child,
    this.title,
    required this.showDragHandle,
    required this.maxHeightFraction,
    this.maxHeight,
  });

  final Widget child;
  final String? title;
  final bool showDragHandle;
  final double maxHeightFraction;
  final double? maxHeight;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // M3: explicit `maxHeight` (when supplied) wins over the fraction.
    // Default 0.9 of screen keeps tall pickers usable on small phones.
    final effectiveMaxHeight = maxHeight ??
        MediaQuery.sizeOf(context).height * maxHeightFraction;

    return Padding(
      // M3: keyboard avoidance — push the sheet up by the keyboard's
      // viewInsets so the focused field is not occluded. The bottom
      // inset is also accounted for via `useSafeArea` in `show()`.
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: effectiveMaxHeight),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.surfaceDarkRaised
                : AppColors.surfaceRaised,
            borderRadius: AppRadius.bottomSheet,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (showDragHandle) ...[
                const SizedBox(height: AppSpacing.sm),
                Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.dividerDark
                        : AppColors.dividerStrong,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ],
              if (title != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.xl,
                    AppSpacing.base,
                    AppSpacing.xl,
                    AppSpacing.sm,
                  ),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      title!,
                      style: AppTextStyles.sectionHeadline.copyWith(
                        color: AppColors.onSurfaceOf(context),
                      ),
                    ),
                  ),
                ),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.base,
                    AppSpacing.sm,
                    AppSpacing.base,
                    AppSpacing.xl,
                  ),
                  child: child,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
