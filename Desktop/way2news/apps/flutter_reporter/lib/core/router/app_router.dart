import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../features/auth/auth_providers.dart';
import '../features/reporter/domain/models.dart';
import '../../features/reporter/presentation/screens.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final auth = ref.watch(authStateProvider);
  final loggedIn = auth.isAuthenticated;

  return GoRouter(
    initialLocation: loggedIn ? '/dashboard' : '/login',
    redirect: (context, state) {
      if (auth.status == AuthStatus.uninitialized ||
          auth.status == AuthStatus.authenticating) {
        return null;
      }
      if (!loggedIn && state.matchedLocation != '/login') return '/login';
      if (loggedIn && state.matchedLocation == '/login') return '/dashboard';
      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (_, __) => const ReporterLoginScreen()),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => ReporterShell(shell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(
                path: '/dashboard',
                builder: (_, __) => const DashboardScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
                path: '/assignments',
                builder: (_, __) => const AssignmentsScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/drafts', builder: (_, __) => const DraftsScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
                path: '/analytics',
                builder: (_, __) => const AnalyticsScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
                path: '/profile', builder: (_, __) => const ProfileScreen()),
          ]),
        ],
      ),
      GoRoute(
          path: '/create',
          builder: (_, state) {
            final story = state.extra is ReporterStory
                ? state.extra! as ReporterStory
                : null;
            return StoryEditorScreen(existing: story);
          }),
      GoRoute(path: '/media', builder: (_, __) => const MediaUploadScreen()),
      GoRoute(
          path: '/notifications',
          builder: (_, __) => const NotificationsScreen()),
      GoRoute(path: '/settings', builder: (_, __) => const SettingsScreen()),
    ],
  );
});
