import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../app_motion.dart';
import '../design_tokens.dart';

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
  });

  const AppButton.primary({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.expand = true,
    this.semanticLabel,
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
    final child = _buildChild(context, isDark);
    final enabled = widget.onPressed != null && !widget.isLoading;
    final duration = AppMotion.duration(context, AppDurations.micro);

    return Semantics(
      liveRegion: widget.isLoading,
      button: true,
      label: widget.semanticLabel ?? widget.label,
      value: widget.isLoading ? 'Loading' : null,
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
              scale: _pressed ? 0.97 : 1,
              duration: duration,
              curve: AppMotion.curve(context, Curves.easeOut),
              child: AnimatedContainer(
                duration: duration,
                height: height,
                width: widget.expand ? double.infinity : null,
                padding: EdgeInsets.symmetric(
                  horizontal: widget.expand ? AppSpacing.base : AppSpacing.lg,
                ),
                decoration: _decoration(context, isDark),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }

  BoxDecoration _decoration(BuildContext context, bool isDark) {
    final decoration = switch (widget.variant) {
      AppButtonVariant.primary => BoxDecoration(
          color: widget.onPressed == null
              ? AppColors.onSurfaceMuted.withValues(alpha: 0.4)
              : _pressed
                  ? AppColors.brandHover
                  : AppColors.brand,
          borderRadius: AppRadius.button,
        ),
      AppButtonVariant.secondary => BoxDecoration(
          color: _pressed
              ? (isDark
                  ? AppColors.surfaceDarkPressed
                  : AppColors.surfacePressed)
              : Colors.transparent,
          borderRadius: AppRadius.button,
          border: Border.all(
            color: isDark ? AppColors.dividerDark : AppColors.dividerStrong,
          ),
        ),
      AppButtonVariant.text => const BoxDecoration(),
      AppButtonVariant.destructive => BoxDecoration(
          // LOW FIX: pressed-state for destructive buttons was using the
          // brand-red hover color, not the destructive-red hover color.
          // Result: a destructive button looked correct at rest, then
          // briefly became the brand color when tapped — confusing users.
          color: widget.onPressed == null
              ? AppColors.error.withValues(alpha: 0.4)
              : _pressed
                  ? Color.alphaBlend(
                      Colors.black.withValues(alpha: 0.2),
                      AppColors.error,
                    )
                  : AppColors.error,
          borderRadius: AppRadius.button,
        ),
    };
    return decoration.copyWith(
      boxShadow: _focused
          ? const [
              BoxShadow(
                color: AppColors.outlineFocus,
                spreadRadius: 2,
                blurRadius: 0,
              ),
            ]
          : null,
    );
  }

  Widget _buildChild(BuildContext context, bool isDark) {
    final textColor = switch (widget.variant) {
      AppButtonVariant.primary || AppButtonVariant.destructive => Colors.white,
      AppButtonVariant.secondary => AppColors.onSurfaceOf(context),
      AppButtonVariant.text => AppColors.brand,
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
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(widget.icon, size: 20, color: textColor),
          const SizedBox(width: AppSpacing.sm),
          text,
        ],
      ),
    );
  }
}
