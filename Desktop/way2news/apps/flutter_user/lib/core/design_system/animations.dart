import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'app_motion.dart';
import 'design_tokens.dart';

/// Reusable page transition animations with reduce-motion support.
abstract final class AppPageTransitions {
  AppPageTransitions._();

  static CustomTransitionPage<T> slideUp<T>({
    required BuildContext context,
    required Widget child,
    required LocalKey key,
  }) {
    final duration = AppMotion.duration(context, AppDurations.page);

    return CustomTransitionPage<T>(
      key: key,
      child: child,
      transitionDuration: duration,
      reverseTransitionDuration: duration,
      transitionsBuilder: (ctx, animation, secondaryAnimation, child) {
        if (AppMotion.reduceMotion(ctx)) return child;

        final t = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.08),
            end: Offset.zero,
          ).animate(t),
          child: FadeTransition(opacity: t, child: child),
        );
      },
    );
  }

  static CustomTransitionPage<T> fade<T>({
    required BuildContext context,
    required Widget child,
    required LocalKey key,
  }) {
    final duration = AppMotion.duration(context, AppDurations.base);

    return CustomTransitionPage<T>(
      key: key,
      child: child,
      transitionDuration: duration,
      transitionsBuilder: (ctx, animation, secondaryAnimation, child) {
        if (AppMotion.reduceMotion(ctx)) return child;
        return FadeTransition(opacity: animation, child: child);
      },
    );
  }
}

/// Hero tag factory for consistent article card hero animations.
String articleHeroTag(String articleId) => 'article_image_$articleId';
String avatarHeroTag(String userId) => 'avatar_$userId';
