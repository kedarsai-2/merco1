import 'dart:async';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'core/caching/hive_init.dart';
import 'core/storage/storage_providers.dart';
import 'core/theme/theme_provider.dart';
import 'core/theme/app_theme.dart';
import 'core/router/app_router.dart';
import 'core/notification/mobile_services.dart';
import 'l10n/app_localizations.dart';
import 'l10n/l10n.dart';
import 'shared/widgets/navigation/app_shell.dart';

Future<void> main() => bootstrapApp();

/// Starts the app. Used by integration tests with optional prefilled prefs.
Future<void> bootstrapApp({SharedPreferences? prefs}) async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!kIsWeb && !Platform.isIOS && !Platform.isAndroid) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
  if (kIsWeb) {
    usePathUrlStrategy();
    SemanticsBinding.instance.ensureSemantics();
  }
  // Startup must reach `runApp` even when an optional subsystem fails. Hive
  // backs `lib/core/offline` only, which nothing currently reads, so a
  // corrupt or unopenable box must not be the difference between a working
  // app and a permanent blank screen the user cannot clear without
  // reinstalling. (`MobileServices.initialize` guards itself the same way.)
  try {
    await initHive();
  } catch (error) {
    debugPrint('Hive initialization failed, continuing without it: $error');
  }
  final resolvedPrefs = prefs ?? await SharedPreferences.getInstance();
  await MobileServices.initialize(resolvedPrefs);

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(resolvedPrefs),
      ],
      child: const NexVaaniApp(),
    ),
  );
}

class NexVaaniApp extends ConsumerStatefulWidget {
  const NexVaaniApp({super.key});

  @override
  ConsumerState<NexVaaniApp> createState() => _NexVaaniAppState();
}

class _NexVaaniAppState extends ConsumerState<NexVaaniApp> {
  StreamSubscription<String>? _notificationOpenSubscription;

  @override
  void initState() {
    super.initState();
    _notificationOpenSubscription =
        MobileServices.openedArticleIds.listen(_openArticle);
    final initialArticleId = MobileServices.takeInitialArticleId();
    if (initialArticleId != null) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _openArticle(initialArticleId),
      );
    }
  }

  void _openArticle(String articleId) {
    if (!mounted) return;
    ref.read(appRouterProvider).push('/article/$articleId');
  }

  @override
  void dispose() {
    _notificationOpenSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);
    final router = ref.watch(appRouterProvider);
    final sharedPreferences = ref.watch(sharedPreferencesProvider);
    final localeCode = ref.watch(preferencesStorageProvider).languageCode;

    return MaterialApp.router(
      title: 'NexVaani',
      debugShowCheckedModeBanner: false,
      theme: buildLightTheme(),
      darkTheme: buildDarkTheme(),
      themeMode: themeMode,
      routerConfig: router,
      locale: Locale(localeCode),
      builder: (context, child) => _appBuilder(
        context,
        child,
        sharedPreferences,
      ),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppL10n.supportedLocales,
    );
  }

  Widget _appBuilder(
    BuildContext context,
    Widget? child,
    SharedPreferences sharedPreferences,
  ) {
    return AppSystemBars(
      child: _integrationTextScaleBuilder(context, child, sharedPreferences),
    );
  }

  Widget _integrationTextScaleBuilder(
    BuildContext context,
    Widget? child,
    SharedPreferences sharedPreferences,
  ) {
    final resolvedChild = child ?? const SizedBox.shrink();
    if (!const bool.fromEnvironment('INTEGRATION_TEST_MODE')) {
      return resolvedChild;
    }
    final raw = Uri.base.queryParameters['textScale'];
    final scale = double.tryParse(raw ?? '') ??
        sharedPreferences.getDouble('integration_text_scale');
    if (scale == null) return resolvedChild;
    final clamped = scale.clamp(0.8, 2.5).toDouble();
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: TextScaler.linear(clamped),
      ),
      child: resolvedChild,
    );
  }
}
