import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../app_shadows.dart';
import '../design_tokens.dart';

enum AppCardVariant { elevated, outlined, filled, flat }

/// Reusable surface container for article cards, settings tiles, etc.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.variant = AppCardVariant.elevated,
    this.onTap,
    this.onLongPress,
    this.padding,
    this.margin,
    this.borderRadius,
    this.semanticLabel,
  });

  final Widget child;
  final AppCardVariant variant;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final BorderRadius? borderRadius;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.semanticOf(context);
    final radius = borderRadius ?? AppRadius.card;

    final decoration = switch (variant) {
      AppCardVariant.elevated => BoxDecoration(
          color: colors.surface,
          borderRadius: radius,
          boxShadow: AppShadows.card(Theme.of(context).brightness),
        ),
      AppCardVariant.outlined => BoxDecoration(
          color: colors.surface,
          borderRadius: radius,
          border: Border.all(
            color: colors.divider,
          ),
        ),
      AppCardVariant.filled => BoxDecoration(
          color: colors.surfaceSubtle,
          borderRadius: radius,
        ),
      AppCardVariant.flat => BoxDecoration(
          color: Colors.transparent,
          borderRadius: radius,
        ),
    };

    final content = Padding(
      padding: padding ?? AppSpacing.cardPadding,
      child: child,
    );

    final card = AnimatedContainer(
      duration: AppDurations.micro,
      margin: margin ?? const EdgeInsets.only(bottom: AppSpacing.cardGap),
      decoration: decoration,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          borderRadius: radius,
          splashColor: colors.primary.withValues(alpha: 0.08),
          highlightColor: colors.primary.withValues(alpha: 0.04),
          child: content,
        ),
      ),
    );

    if (semanticLabel != null) {
      return Semantics(
        button: onTap != null,
        label: semanticLabel,
        child: card,
      );
    }
    return card;
  }
}
