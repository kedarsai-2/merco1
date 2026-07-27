import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design_system/design_system.dart';
import '../../../core/features/content/presentation/providers/content_providers.dart';
import '../../../core/network/network_info.dart';
import 'app_bottom_nav.dart';

class AppSystemBars extends StatelessWidget {
  const AppSystemBars({super.key, required this.child});

  final Widget child;

  static SystemUiOverlayStyle styleFor(BuildContext context) {
    final colors = AppColors.semanticOf(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SystemUiOverlayStyle(
      statusBarColor: colors.background,
      systemNavigationBarColor: colors.surface,
      systemNavigationBarDividerColor: colors.divider,
      statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
      systemNavigationBarIconBrightness:
          isDark ? Brightness.light : Brightness.dark,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: styleFor(context),
      child: child,
    );
  }
}

class AppShellScaffold extends ConsumerWidget {
  const AppShellScaffold({
    super.key,
    required this.navigationShell,
  });

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = AppColors.semanticOf(context);
    final unreadCount = ref.watch(unreadNotificationsCountProvider);
    final online = ref.watch(isOnlineProvider).valueOrNull ?? true;

    return AppSystemBars(
      child: PopScope(
        canPop: navigationShell.currentIndex == 0,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop && navigationShell.currentIndex != 0) {
            navigationShell.goBranch(0);
          }
        },
        child: Scaffold(
          backgroundColor: colors.background,
          resizeToAvoidBottomInset: true,
          body: Column(
            children: [
              if (!online) const _GlobalOfflineBanner(),
              Expanded(child: navigationShell),
            ],
          ),
          bottomNavigationBar: AppBottomNav(
            selectedIndex: navigationShell.currentIndex,
            onDestinationSelected: (index) {
              navigationShell.goBranch(
                index,
                initialLocation: index == navigationShell.currentIndex,
              );
            },
            unreadNotificationCount: unreadCount,
          ),
        ),
      ),
    );
  }
}

class AppShellAppBar extends StatelessWidget implements PreferredSizeWidget {
  const AppShellAppBar({
    super.key,
    required this.title,
    this.actions,
  });

  final String title;
  final List<Widget>? actions;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(title),
      actions: actions,
    );
  }
}

class _GlobalOfflineBanner extends StatelessWidget {
  const _GlobalOfflineBanner();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      left: false,
      right: false,
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.base,
          AppSpacing.sm,
          AppSpacing.base,
          AppSpacing.xs,
        ),
        child: OfflineBanner(
          message: 'Offline - showing available stories',
          semanticLabel: 'Offline. Showing available stories.',
        ),
      ),
    );
  }
}
