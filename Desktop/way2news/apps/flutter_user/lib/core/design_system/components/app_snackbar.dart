import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../app_icons.dart';
import '../design_tokens.dart';
import '../../../l10n/app_localizations.dart';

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

    final colors = _colorsFor(context, type);
    final icon = _iconFor(type);

    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        duration: duration,
        backgroundColor: colors.background,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.snackbar),
        margin: EdgeInsets.fromLTRB(
          AppSpacing.base,
          AppSpacing.sm,
          AppSpacing.base,
          MediaQuery.paddingOf(context).bottom +
              AppTouchTarget.bottomNavItem +
              AppSpacing.base,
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
                    label:
                        AppLocalizations.of(context)?.a11yDismiss ?? 'Dismiss',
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

  static _SnackbarColors _colorsFor(
    BuildContext context,
    AppSnackbarType type,
  ) {
    final semantic = AppColors.semanticOf(context);
    final onStatus = Theme.of(context).brightness == Brightness.dark
        ? AppColors.onPrimaryDark
        : AppColors.onPrimary;
    return switch (type) {
      AppSnackbarType.info => _SnackbarColors(
          background: semantic.information,
          foreground: onStatus,
        ),
      AppSnackbarType.success => _SnackbarColors(
          background: semantic.success,
          foreground: onStatus,
        ),
      AppSnackbarType.warning => _SnackbarColors(
          background: semantic.accent,
          foreground: AppColors.textPrimary,
        ),
      AppSnackbarType.error => _SnackbarColors(
          background: semantic.error,
          foreground: onStatus,
        ),
    };
  }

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
