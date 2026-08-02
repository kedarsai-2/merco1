import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../storage/storage_providers.dart';
import '../features/auth/presentation/providers/auth_providers.dart';
import '../../features/splash/pages/splash_page.dart';
import '../../features/onboarding/pages/language_selection_page.dart';
import '../../features/onboarding/pages/district_selection_page.dart';
import '../../features/onboarding/pages/mandal_selection_page.dart';
import '../../features/onboarding/pages/locality_selection_page.dart';
import '../../features/onboarding/pages/interests_selection_page.dart';
import '../../features/onboarding/pages/notification_permissions_page.dart';
import '../../features/jobs/presentation/pages/jobs_page.dart';
import '../../features/horoscope/presentation/pages/horoscope_page.dart';
import '../../features/magazines/presentation/pages/magazine_shelf_page.dart';
import '../../features/magazines/presentation/pages/magazine_edition_page.dart';
import '../../features/buzz/presentation/pages/buzz_page.dart';
import '../../features/sports/presentation/pages/cricket_scores_page.dart';
import '../../features/auth/pages/login_page.dart';
import '../../features/auth/pages/otp_page.dart';
import '../../features/home/pages/home_page.dart';
import '../../features/home/pages/category_feed_page.dart';
import '../../features/internal/component_gallery_page.dart';
import '../../features/bookmarks/pages/bookmarks_page.dart';
import '../../features/search/pages/search_page.dart';
import '../../features/notifications/pages/notifications_page.dart';
import '../../features/article/pages/comments_page.dart';
import '../../features/article/pages/story_detail_page.dart';
import '../../features/polls/presentation/pages/poll_page.dart';
import '../../features/profile/pages/profile_page.dart';
import '../../features/profile/pages/reading_history_page.dart';
import '../../features/settings/pages/settings_page.dart';
import '../../features/settings/pages/truthful_settings_page.dart';
import '../../features/settings/pages/privacy_page.dart';
import '../../features/settings/pages/about_page.dart';
import '../../shared/widgets/navigation/app_shell.dart';

const _onboardingRoutes = {
  '/language',
  '/district',
  '/mandal',
  '/locality',
  '/interests',
  '/onboarding/notifications',
};

/// SharedPreferences key holding the location a guest intended to reach before
/// being sent to sign in. Consumed once, on the first authenticated redirect.
const _pendingRedirectKey = 'auth_redirect_after';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    refreshListenable: _RouterRefreshListenable(ref),
    redirect: (context, state) {
      final location = state.matchedLocation;
      final authState = ref.read(authStateProvider);
      final prefs = ref.read(preferencesStorageProvider);
      final onboardingComplete = prefs.onboardingComplete;

      // Preserve platform URLs/deep links while auth is bootstrapping.
      if (authState.status == AuthStatus.uninitialized) {
        return null;
      }

      // Redirect to onboarding if not completed
      if (!onboardingComplete) {
        return _onboardingRoutes.contains(location)
            ? null
            : prefs.onboardingResumePath;
      }

      final sharedPrefs = ref.read(sharedPreferencesProvider);

      // Auth-gated routes
      if (!authState.isAuthenticated) {
        if (location == '/login' || location == '/otp') {
          // Remember where to return after a successful sign-in, if the
          // caller passed one (e.g. profile/notifications "Sign in").
          final target = state.uri.queryParameters['redirectAfterAuth'];
          if (target != null && target.isNotEmpty) {
            sharedPrefs.setString(_pendingRedirectKey, target);
          }
          return null;
        }
        if (location == '/' || location == '/home') return '/home';
        return null;
      }

      // Logged-in users: redirect landing/auth pages to their intended target
      // (captured pre-login) or home.
      if (authState.isAuthenticated &&
          (location == '/' ||
              _onboardingRoutes.contains(location) ||
              location == '/login')) {
        final pending = sharedPrefs.getString(_pendingRedirectKey);
        if (pending != null && pending.isNotEmpty) {
          sharedPrefs.remove(_pendingRedirectKey);
          return pending;
        }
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
        path: '/mandal',
        builder: (context, state) => const MandalSelectionPage(),
      ),
      GoRoute(
        path: '/locality',
        builder: (context, state) => const LocalitySelectionPage(),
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
          final extra = state.extra;
          final prefs = ref.read(preferencesStorageProvider);
          final queryEmail = const bool.fromEnvironment('INTEGRATION_TEST_MODE')
              ? state.uri.queryParameters['email']
              : null;
          final email = extra is Map<String, dynamic>
              ? (extra['email'] as String? ??
                  prefs.pendingOtpEmail ??
                  queryEmail ??
                  '')
              : prefs.pendingOtpEmail ?? queryEmail ?? '';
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
        builder: (context, state, navigationShell) => AppShellScaffold(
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

      // ── Poll (non-shell route — full screen) ────────────────────────────
      GoRoute(
        path: '/poll/:id',
        builder: (context, state) => PollPage(
          pollId: state.pathParameters['id']!,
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

      // ── Content verticals ────────────────────────────────────────────────
      GoRoute(
        path: '/jobs',
        builder: (context, state) => const JobsPage(),
      ),
      GoRoute(
        path: '/horoscope',
        builder: (context, state) => const HoroscopePage(),
      ),
      GoRoute(
        path: '/magazines',
        builder: (context, state) => const MagazineShelfPage(),
      ),
      GoRoute(
        path: '/magazines/:slug/:editionId',
        builder: (context, state) => MagazineEditionPage(
          slug: state.pathParameters['slug']!,
          editionId: state.pathParameters['editionId']!,
        ),
      ),
      GoRoute(
        path: '/buzz',
        builder: (context, state) => const BuzzPage(),
      ),
      GoRoute(
        path: '/cricket',
        builder: (context, state) => const CricketScoresPage(),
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
        path: '/district-settings',
        builder: (context, state) => const DistrictSettingsPage(),
      ),
      GoRoute(
        path: '/interests-settings',
        builder: (context, state) => const InterestsSettingsPage(),
      ),
      GoRoute(
        path: '/privacy',
        builder: (context, state) => const PrivacyPage(),
      ),
      GoRoute(
        path: '/about',
        builder: (context, state) => const AboutPage(),
      ),
      GoRoute(
        path: '/internal/component-gallery',
        builder: (context, state) => ComponentGalleryPage(
          section: state.uri.queryParameters['section'],
        ),
      ),
    ],
  );
});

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
