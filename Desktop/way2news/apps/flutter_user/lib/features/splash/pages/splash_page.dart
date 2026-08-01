import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/features/auth/presentation/providers/auth_providers.dart';
import '../../../core/storage/storage_providers.dart';

class SplashPage extends ConsumerStatefulWidget {
  const SplashPage({super.key});

  @override
  ConsumerState<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends ConsumerState<SplashPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _scale = Tween<double>(begin: 0.85, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );
    _controller.forward();
    // B3: route navigation through a `_handleDelayedNavigation` helper that
    // both checks `mounted` and dedupes if the auth listener already
    // navigated us.
    Future<void>.delayed(
      const Duration(milliseconds: 1200),
      _handleDelayedNavigation,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool _navigated = false;

  /// Single funnel for navigation off this page — used by both the
  /// post-delay timer and the auth-state listener. Guards against
  /// double-navigation and against the widget being disposed mid-flight.
  void _handleDelayedNavigation() {
    if (_navigated || !mounted) return;
    _navigateNext();
  }

  void _navigateNext() {
    if (_navigated || !mounted) return;
    final auth = ref.read(authStateProvider);
    if (auth.status == AuthStatus.uninitialized) return;

    _navigated = true;
    final onboardingComplete =
        ref.read(preferencesStorageProvider).onboardingComplete;
    if (!onboardingComplete) {
      context.go(ref.read(preferencesStorageProvider).onboardingResumePath);
      return;
    }
    context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(authStateProvider, (_, __) => _handleDelayedNavigation());

    return Scaffold(
      backgroundColor: AppColors.surfaceOf(context),
      body: Center(
        child: FadeTransition(
          opacity: _fade,
          child: ScaleTransition(
            scale: _scale,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  decoration: BoxDecoration(
                    color: AppColors.brand.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.newspaper_rounded,
                    size: 64,
                    color: AppColors.brand,
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                Text(
                  'NexVaani',
                  style: AppTextStyles.heroHeadline.copyWith(
                    color: AppColors.onSurfaceOf(context),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Regional news, your language',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.onSurfaceSecondaryOf(context),
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),
                const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.brand,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
