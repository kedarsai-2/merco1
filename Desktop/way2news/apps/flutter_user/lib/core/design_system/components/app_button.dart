import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../app_motion.dart';
import '../control_state.dart';
import '../design_tokens.dart';
import '../../../l10n/app_localizations.dart';

enum AppButtonVariant { primary, secondary, text, destructive }

enum AppButtonSize { medium, small }

/// Production button with 48dp touch target, haptic feedback, and variants.
class AppButton extends StatefulWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.medium,
    this.icon,
    this.isLoading = false,
    this.expand = true,
    this.semanticLabel,
    this.visualState = AppControlState.normal,
  });

  const AppButton.primary({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.expand = true,
    this.semanticLabel,
    this.visualState = AppControlState.normal,
  })  : variant = AppButtonVariant.primary,
        size = AppButtonSize.medium;

  const AppButton.secondary({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.expand = true,
    this.semanticLabel,
    this.visualState = AppControlState.normal,
  })  : variant = AppButtonVariant.secondary,
        size = AppButtonSize.medium;

  const AppButton.text({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.expand = false,
    this.semanticLabel,
    this.visualState = AppControlState.normal,
  })  : variant = AppButtonVariant.text,
        size = AppButtonSize.medium;

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final IconData? icon;
  final bool isLoading;
  final bool expand;
  final String? semanticLabel;
  final AppControlState visualState;

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  bool _pressed = false;
  bool _focused = false;

  void _handleTap() {
    if (widget.onPressed == null || widget.isLoading) return;
    HapticFeedback.lightImpact();
    widget.onPressed!();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final height = widget.size == AppButtonSize.medium
        ? AppTouchTarget.buttonHeight
        : AppTouchTarget.min;
    final enabled = widget.onPressed != null && !widget.isLoading;
    final child = _buildChild(context, isDark, enabled);
    final duration = AppMotion.duration(context, AppDurations.micro);
    final pressed = widget.visualState == AppControlState.pressed || _pressed;
    final focused = widget.visualState == AppControlState.focused || _focused;

    return Semantics(
      liveRegion: widget.isLoading,
      button: true,
      label: widget.semanticLabel ?? widget.label,
      value: widget.isLoading
          ? (AppLocalizations.of(context)?.a11yButtonLoading ?? 'Loading')
          : null,
      enabled: enabled,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: enabled ? _handleTap : null,
          onHighlightChanged: (highlighted) =>
              setState(() => _pressed = highlighted),
          onFocusChange: (focused) => setState(() => _focused = focused),
          borderRadius: AppRadius.button,
          child: ExcludeSemantics(
            child: AnimatedScale(
              scale: pressed ? 0.97 : 1,
              duration: duration,
              curve: AppMotion.curve(context, Curves.easeOut),
              child: AnimatedContainer(
                duration: duration,
                height: height,
                width: widget.expand ? double.infinity : null,
                padding: EdgeInsets.symmetric(
                  horizontal: widget.expand ? AppSpacing.base : AppSpacing.lg,
                ),
                decoration: _decoration(context, isDark, pressed, focused),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }

  BoxDecoration _decoration(
    BuildContext context,
    bool isDark,
    bool pressed,
    bool focused,
  ) {
    final colors = AppColors.semanticOf(context);
    final decoration = switch (widget.variant) {
      AppButtonVariant.primary => BoxDecoration(
          color: widget.onPressed == null
              ? colors.textMuted.withValues(alpha: 0.28)
              : pressed
                  ? colors.primaryPressed
                  : colors.primary,
          borderRadius: AppRadius.button,
        ),
      AppButtonVariant.secondary => BoxDecoration(
          color: pressed ? colors.surfaceSubtle : Colors.transparent,
          borderRadius: AppRadius.button,
          border: Border.all(
            color: colors.divider,
          ),
        ),
      AppButtonVariant.text => const BoxDecoration(),
      AppButtonVariant.destructive => BoxDecoration(
          color: widget.onPressed == null
              ? colors.error.withValues(alpha: 0.35)
              : pressed
                  ? Color.alphaBlend(
                      Colors.black.withValues(alpha: 0.2),
                      colors.error,
                    )
                  : colors.error,
          borderRadius: AppRadius.button,
        ),
    };
    return decoration.copyWith(
      boxShadow: focused
          ? [
              BoxShadow(
                color: Theme.of(context).colorScheme.primary,
                spreadRadius: 2,
                blurRadius: 0,
              ),
            ]
          : null,
    );
  }

  Widget _buildChild(BuildContext context, bool isDark, bool enabled) {
    final colors = AppColors.semanticOf(context);
    if (!enabled && !widget.isLoading) {
      final disabledColor = colors.textMuted;
      return _buttonContent(disabledColor);
    }

    final textColor = switch (widget.variant) {
      AppButtonVariant.primary => Theme.of(context).colorScheme.onPrimary,
      AppButtonVariant.destructive =>
        Theme.of(context).brightness == Brightness.dark
            ? AppColors.onPrimaryDark
            : AppColors.onPrimary,
      AppButtonVariant.secondary => colors.primary,
      AppButtonVariant.text => colors.primary,
    };

    if (widget.isLoading) {
      return Center(
        child: SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: textColor,
          ),
        ),
      );
    }

    return _buttonContent(textColor);
  }

  Widget _buttonContent(Color textColor) {
    final text = Text(
      widget.label,
      style: AppTextStyles.labelLarge.copyWith(color: textColor),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );

    if (widget.icon == null) {
      return Center(child: text);
    }

    return Center(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(widget.icon, size: 20, color: textColor),
          const SizedBox(width: AppSpacing.sm),
          Flexible(child: text),
        ],
      ),
    );
  }
}
