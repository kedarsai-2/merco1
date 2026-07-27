import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../app_motion.dart';
import '../control_state.dart';
import '../design_tokens.dart';

enum AppIconButtonTone { primary, secondary, destructive }

class AppIconButton extends StatefulWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.tone = AppIconButtonTone.secondary,
    this.selected = false,
    this.visualState = AppControlState.normal,
  });

  final IconData icon;
  final String semanticLabel;
  final VoidCallback? onPressed;
  final AppIconButtonTone tone;
  final bool selected;
  final AppControlState visualState;

  @override
  State<AppIconButton> createState() => _AppIconButtonState();
}

class _AppIconButtonState extends State<AppIconButton> {
  bool _pressed = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.semanticOf(context);
    final enabled = widget.onPressed != null;
    final pressed = widget.visualState == AppControlState.pressed || _pressed;
    final focused = widget.visualState == AppControlState.focused || _focused;
    final foreground = _foreground(colors, enabled);
    final background = _background(colors, enabled, pressed);
    final duration = AppMotion.duration(context, AppDurations.micro);

    return Semantics(
      button: true,
      label: widget.semanticLabel,
      selected: widget.selected,
      enabled: enabled,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: enabled ? widget.onPressed : null,
          onHighlightChanged: (highlighted) =>
              setState(() => _pressed = highlighted),
          onFocusChange: (value) => setState(() => _focused = value),
          borderRadius: AppRadius.button,
          child: ExcludeSemantics(
            child: AnimatedContainer(
              duration: duration,
              width: AppTouchTarget.iconButton,
              height: AppTouchTarget.iconButton,
              decoration: BoxDecoration(
                color: background,
                borderRadius: AppRadius.button,
                border: Border.all(
                  color: focused ? colors.primary : colors.divider,
                  width: focused ? 2 : 1,
                ),
              ),
              child: Icon(widget.icon, color: foreground, size: 22),
            ),
          ),
        ),
      ),
    );
  }

  Color _foreground(AppThemeColors colors, bool enabled) {
    if (!enabled) return colors.textMuted;
    return switch (widget.tone) {
      AppIconButtonTone.primary =>
        widget.selected ? colors.onPrimary : colors.primary,
      AppIconButtonTone.secondary => colors.textPrimary,
      AppIconButtonTone.destructive => colors.error,
    };
  }

  Color _background(AppThemeColors colors, bool enabled, bool pressed) {
    if (!enabled) return colors.surfaceSubtle;
    if (widget.selected && widget.tone == AppIconButtonTone.primary) {
      return pressed ? colors.primaryPressed : colors.primary;
    }
    if (pressed) return colors.surfaceSubtle;
    return widget.tone == AppIconButtonTone.destructive
        ? colors.error.withValues(alpha: 0.12)
        : colors.surface;
  }
}
