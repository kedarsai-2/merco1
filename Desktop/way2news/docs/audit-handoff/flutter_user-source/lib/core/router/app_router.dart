import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../storage/storage_providers.dart';
import '../features/auth/presentation/providers/auth_providers.dart';
import '../features/content/presentation/providers/content_providers.dart';
import '../../features/splash/pages/splash_page.dart';
import '../../features/onboarding/pages/language_selection_page.dart';
import '../../features/onboarding/pages/district_selection_page.dart';
import '../../features/onboarding/pages/interests_selection_page.dart';
import '../../features/onboarding/pages/notification_permissions_page.dart';
import '../../features/auth/pages/login_page.dart';
import '../../features/auth/pages/otp_page.dart';
import '../../features/home/pages/home_page.dart';
import '../../features/home/pages/category_feed_page.dart';
import '../../features/bookmarks/pages/bookmarks_page.dart';
import '../../features/search/pages/search_page.dart';
import '../../features/notifications/pages/notifications_page.dart';
import '../../features/article/pages/comments_page.dart';
import '../../features/article/pages/story_detail_page.dart';
import '../../features/profile/pages/profile_page.dart';
import '../../features/profile/pages/reading_history_page.dart';
import '../../features/settings/pages/settings_page.dart';
import '../../features/settings/pages/truthful_settings_page.dart';
import '../../features/settings/pages/privacy_page.dart';
import '../../features/settings/pages/about_page.dart';
import '../../shared/widgets/navigation/app_bottom_nav.dart';

const _onboardingRoutes = {
  '/language',
  '/district',
  '/interests',
  '/onboarding/notifications',
};

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    refreshListenable: _RouterRefreshListenable(ref),
    redirect: (context, state) {
      final location = state.matchedLocation;
      final authState = ref.read(authStateProvider);
      final prefs = ref.read(preferencesStorageProvider);
      final onboardingComplete = prefs.onboardingComplete;

      // Wait for auth to initialize before redirecting
      if (authState.status == AuthStatus.uninitialized) {
        return location == '/' ? null : '/';
      }

      // Redirect to onboarding if not completed
      if (!onboardingComplete) {
        return _onboardingRoutes.contains(location) ? null : '/language';
      }

      // Auth-gated routes
      if (!authState.isAuthenticated) {
        if (location == '/login' || location == '/otp') return null;
        if (location == '/' || location == '/home') return '/home';
        return null;
      }

      // Logged-in users: redirect landing/auth pages to home
      if (authState.isAuthenticated &&
          (location == '/' ||
              _onboardingRoutes.contains(location) ||
              location == '/login')) {
        return '/home';
      }

      return null;
    },
    routes: [
      // ── Splash ────────────────────────────────────────────────────────────
      GoRoute(
        path: '/',
        builder: (context, state) => const SplashPage(),
      ),

      // ── Onboarding ────────────────────────────────────────────────────────
      GoRoute(
        path: '/language',
        builder: (context, state) => const LanguageSelectionPage(),
      ),
      GoRoute(
        path: '/district',
        builder: (context, state) => const DistrictSelectionPage(),
      ),
      GoRoute(
        path: '/interests',
        builder: (context, state) => const InterestsSelectionPage(),
      ),
      GoRoute(
        path: '/onboarding/notifications',
        builder: (context, state) => const NotificationPermissionsPage(),
      ),

      // ── Auth ──────────────────────────────────────────────────────────────
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/otp',
        builder: (context, state) {
          // CRITICAL FIX: read email from state.extra (login_page passes it there),
          // not from queryParameters — GoRouter does not auto-forward extras to
          // the matched route builder unless we read them explicitly.
          final extra = state.extra;
          final email = extra is Map<String, dynamic>
              ? (extra['email'] as String? ?? '')
              : '';
          if (email.isEmpty) {
            // Guard: never render an OTP screen with no email — the verify call
            // would fail silently. Send the user back to login.
            return const _OtpEmailMissingRedirect();
          }
          return OtpPage(email: email);
        },
      ),

      // ── Main tab shell ───────────────────────────────────────────────────
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => ScaffoldWithNav(
          navigationShell: navigationShell,
        ),
        branches: [
          // Home
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => HomePage(
                  initialArticleId: state.uri.queryParameters['articleId'],
                ),
              ),
            ],
          ),
          // Search
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/search',
                builder: (context, state) => const SearchPage(),
              ),
            ],
          ),
          // Notifications
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/notifications',
                builder: (context, state) => const NotificationsPage(),
              ),
            ],
          ),
          // Bookmarks
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/bookmarks',
                builder: (context, state) => const BookmarksPage(),
              ),
            ],
          ),
          // Profile
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfilePage(),
              ),
            ],
          ),
        ],
      ),

      // ── Article detail (non-shell route — full screen) ──────────────────
      GoRoute(
        path: '/article/:id',
        builder: (context, state) => StoryDetailPage(
          articleId: state.pathParameters['id']!,
        ),
      ),

      // ── Category feed ────────────────────────────────────────────────────
      GoRoute(
        path: '/category/:id',
        builder: (context, state) => CategoryFeedPage(
          categoryId: state.pathParameters['id']!,
          categoryName: state.uri.queryParameters['name'] ?? '',
        ),
      ),

      // ── Comments ─────────────────────────────────────────────────────────
      GoRoute(
        path: '/comments/:articleId',
        builder: (context, state) => CommentsPage(
          articleId: state.pathParameters['articleId']!,
        ),
      ),

      // ── History ──────────────────────────────────────────────────────────
      GoRoute(
        path: '/history',
        builder: (context, state) => const ReadingHistoryPage(),
      ),

      // ── Settings ─────────────────────────────────────────────────────────
      GoRoute(
        path: '/settings',
        builder: (context, state) => const ProductionSettingsPage(),
      ),
      GoRoute(
        path: '/appearance',
        builder: (context, state) => const AppearancePage(),
      ),
      GoRoute(
        path: '/language-settings',
        builder: (context, state) => const LanguageSettingsPage(),
      ),
      GoRoute(
        path: '/privacy',
        builder: (context, state) => const PrivacyPage(),
      ),
      GoRoute(
        path: '/about',
        builder: (context, state) => const AboutPage(),
      ),
    ],
  );
});

// ── Nav scaffold ───────────────────────────────────────────────────────────

class ScaffoldWithNav extends ConsumerWidget {
  const ScaffoldWithNav({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: AppBottomNav(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: navigationShell.goBranch,
        unreadNotificationCount: ref.watch(unreadNotificationsCountProvider),
      ),
    );
  }
}

/// Shown when /otp is reached without an email in state.extra.
/// Auto-redirects to /login with a snackbar explaining why.
class _OtpEmailMissingRedirect extends StatefulWidget {
  const _OtpEmailMissingRedirect();

  @override
  State<_OtpEmailMissingRedirect> createState() =>
      _OtpEmailMissingRedirectState();
}

class _OtpEmailMissingRedirectState extends State<_OtpEmailMissingRedirect> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please sign in again to receive a new code.'),
          duration: Duration(seconds: 3),
        ),
      );
      context.go('/login');
    });
  }

  @override
  Widget build(BuildContext context) => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
}

// ── Router refresh notifier ─────────────────────────────────────────────────

/// Triggers GoRouter redirect re-evaluation when auth or prefs change.
class _RouterRefreshListenable extends ChangeNotifier {
  _RouterRefreshListenable(this._ref) {
    _authListener = _ref.listen<AuthState>(authStateProvider, (_, __) {
      _onChanged();
    });
    _prefs = _ref.read(preferencesStorageProvider);
    _prefs.addListener(_onChanged);
  }

  final Ref _ref;
  ProviderSubscription<AuthState>? _authListener;
  late final PreferencesStorage _prefs;

  void _onChanged() => notifyListeners();

  @override
  void dispose() {
    _authListener?.close();
    _prefs.removeListener(_onChanged);
    super.dispose();
  }
}
