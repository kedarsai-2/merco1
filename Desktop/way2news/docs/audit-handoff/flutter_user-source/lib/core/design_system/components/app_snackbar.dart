import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../app_icons.dart';
import '../design_tokens.dart';

enum AppSnackbarType { info, success, warning, error }

/// Floating snackbar with semantic colours and optional action.
abstract final class AppSnackbar {
  AppSnackbar._();

  static void show(
    BuildContext context, {
    required String message,
    AppSnackbarType type = AppSnackbarType.info,
    String? actionLabel,
    VoidCallback? onAction,
    Duration duration = const Duration(seconds: 3),
    bool showClose = false,
  }) {
    final messenger = ScaffoldMessenger.of(context);
    // MEDIUM FIX: hideCurrentSnackBar() was called before every show, which
    // immediately dismissed the currently visible snackbar regardless of how
    // long it had left to display.  Flutter's SnackBar API already queues
    // sequential snackbars when ScaffoldMessengerBehavior is not set, so
    // removing the call lets messages finish their full display duration.

    final colors = _colorsFor(type);
    final icon = _iconFor(type);

    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        duration: duration,
        backgroundColor: colors.background,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.snackbar),
        margin: const EdgeInsets.symmetric(
          horizontal: AppSpacing.base,
          vertical: AppSpacing.sm,
        ),
        content: Semantics(
          liveRegion: true,
          label: message,
          child: ExcludeSemantics(
            child: Row(
              children: [
                Icon(icon, color: colors.foreground, size: 20),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    message,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: colors.foreground,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        action: actionLabel != null
            ? SnackBarAction(
                label: actionLabel,
                textColor: colors.foreground,
                onPressed: onAction ?? () {},
              )
            : showClose
                ? SnackBarAction(
                    label: 'Dismiss',
                    onPressed: messenger.hideCurrentSnackBar,
                  )
                : null,
      ),
    );
  }

  static void success(BuildContext context, String message) =>
      show(context, message: message, type: AppSnackbarType.success);

  static void error(BuildContext context, String message) =>
      show(context, message: message, type: AppSnackbarType.error);

  static _SnackbarColors _colorsFor(AppSnackbarType type) => switch (type) {
        AppSnackbarType.info => const _SnackbarColors(
            background: AppColors.onSurface,
            foreground: Colors.white,
          ),
        AppSnackbarType.success => const _SnackbarColors(
            background: AppColors.success,
            foreground: Colors.white,
          ),
        AppSnackbarType.warning => const _SnackbarColors(
            background: AppColors.warning,
            foreground: Colors.white,
          ),
        AppSnackbarType.error => const _SnackbarColors(
            background: AppColors.error,
            foreground: Colors.white,
          ),
      };

  static IconData _iconFor(AppSnackbarType type) => switch (type) {
        AppSnackbarType.info => AppIcons.info,
        AppSnackbarType.success => AppIcons.approve,
        AppSnackbarType.warning => Icons.warning_amber_rounded,
        AppSnackbarType.error => AppIcons.reject,
      };
}

class _SnackbarColors {
  const _SnackbarColors({
    required this.background,
    required this.foreground,
  });

  final Color background;
  final Color foreground;
}
