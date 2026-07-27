import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../../core/design_system/design_system.dart';

/// Vertical page-turn effect for full-screen story paging.
class PageTurnTransformer extends StatelessWidget {
  const PageTurnTransformer({
    super.key,
    required this.controller,
    required this.index,
    required this.child,
  });

  final PageController controller;
  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (AppMotion.reduceMotion(context)) return child;

    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        if (!controller.position.hasContentDimensions) {
          return child!;
        }

        final page = controller.page ?? controller.initialPage.toDouble();
        final delta = page - index;

        if (delta.abs() > 1.05) {
          return const SizedBox.shrink();
        }

        if (delta.abs() < 0.001) {
          return child!;
        }

        return _PageTurnFrame(delta: delta, child: child!);
      },
      child: child,
    );
  }
}

class _PageTurnFrame extends StatelessWidget {
  const _PageTurnFrame({required this.delta, required this.child});

  final double delta;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = delta.clamp(-1.0, 1.0);
    final opacity = (1.0 - t.abs() * 0.22).clamp(0.78, 1.0);
    final scale = (1.0 - t.abs() * 0.035).clamp(0.95, 1.0);
    // Gentler 3D on web so content stays visible; stronger slide + shadow.
    final rotation = t * (kIsWeb ? -0.1 : -0.16);
    final slideY = t * (kIsWeb ? 56.0 : 40.0);
    final shadowStrength = (t.abs() * 0.22).clamp(0.0, 0.22);
    final alignment = t > 0 ? Alignment.topCenter : Alignment.bottomCenter;

    return Stack(
      fit: StackFit.expand,
      children: [
        Transform.translate(
          offset: Offset(0, slideY),
          child: Transform(
            alignment: alignment,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.002)
              ..rotateX(rotation),
            child: Transform.scale(
              scale: scale,
              alignment: alignment,
              child: Opacity(opacity: opacity, child: child),
            ),
          ),
        ),
        if (shadowStrength > 0.02)
          IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: t > 0 ? Alignment.topCenter : Alignment.bottomCenter,
                  end: t > 0
                      ? const Alignment(0, 0.55)
                      : const Alignment(0, -0.55),
                  colors: [
                    Colors.black.withValues(alpha: shadowStrength),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Smooth vertical snap between full-screen story pages.
class StoryPageScrollPhysics extends ScrollPhysics {
  const StoryPageScrollPhysics({super.parent});

  @override
  StoryPageScrollPhysics applyTo(ScrollPhysics? ancestor) {
    return StoryPageScrollPhysics(parent: buildParent(ancestor));
  }

  @override
  SpringDescription get spring => const SpringDescription(
        mass: 0.42,
        stiffness: 360,
        damping: 31,
      );
}
