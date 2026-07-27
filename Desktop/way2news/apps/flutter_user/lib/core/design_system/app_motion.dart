import 'package:flutter/material.dart';
import 'design_tokens.dart';

/// Motion utilities respecting system reduce-motion accessibility setting.
abstract final class AppMotion {
  AppMotion._();

  static bool reduceMotion(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context);

  static Duration duration(BuildContext context, Duration normal) =>
      reduceMotion(context) ? AppDurations.instant : normal;

  static Curve curve(BuildContext context, Curve normal) =>
      reduceMotion(context) ? Curves.linear : normal;

  static Animation<double> tweenAnimation(
    BuildContext context,
    Animation<double> parent, {
    Curve curve = Curves.easeOut,
  }) {
    if (reduceMotion(context)) {
      return const AlwaysStoppedAnimation(1);
    }
    return CurvedAnimation(parent: parent, curve: curve);
  }

  static Widget fadeIn({
    required BuildContext context,
    required Widget child,
    Duration delay = Duration.zero,
  }) {
    if (reduceMotion(context)) return child;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: AppDurations.base + delay,
      curve: Curves.easeOut,
      builder: (context, value, child) => Opacity(opacity: value, child: child),
      child: child,
    );
  }

  static Widget scaleTap({
    required Widget child,
    required VoidCallback? onTap,
  }) {
    return _ScaleTap(child: child, onTap: onTap);
  }
}

class _ScaleTap extends StatefulWidget {
  const _ScaleTap({required this.child, required this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  State<_ScaleTap> createState() => _ScaleTapState();
}

class _ScaleTapState extends State<_ScaleTap> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final duration = AppMotion.duration(context, AppDurations.micro);

    return GestureDetector(
      onTapDown:
          widget.onTap == null ? null : (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? 0.95 : 1,
        duration: duration,
        curve: AppMotion.curve(context, Curves.easeOut),
        child: widget.child,
      ),
    );
  }
}
