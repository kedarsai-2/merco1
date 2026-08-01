import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../network/dio_client.dart';
import '../../../../network/network_info.dart';
import '../../../../notification/device_token_registrar.dart';
import '../../../../storage/storage_providers.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../../../error/failure_user_message.dart';
import '../../../../error/failures.dart';
import '../../../../error/typedefs.dart';
import 'personalization_sync_service.dart';
import 'repository_providers.dart';

enum AuthStatus {
  uninitialized,
  authenticating,
  authenticated,
  unauthenticated
}

final class AuthState {
  const AuthState({
    required this.status,
    this.user,
    this.error,
    this.maskedEmail,
  });

  const AuthState.initial()
      : status = AuthStatus.uninitialized,
        user = null,
        error = null,
        maskedEmail = null;

  const AuthState.authenticating({this.maskedEmail})
      : status = AuthStatus.authenticating,
        user = null,
        error = null;

  const AuthState.authenticated(this.user)
      : status = AuthStatus.authenticated,
        error = null,
        maskedEmail = null;

  const AuthState.unauthenticated({this.error})
      : status = AuthStatus.unauthenticated,
        user = null,
        maskedEmail = null;

  final AuthStatus status;
  final User? user;
  final String? error;
  final String? maskedEmail;

  bool get isAuthenticated => status == AuthStatus.authenticated;
  bool get isLoading => status == AuthStatus.authenticating;
}

final authStateProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(
    authRepository: ref.watch(authRepositoryProvider),
    tokenStorage: ref.watch(tokenStorageProvider),
    preferencesStorage: ref.read(preferencesStorageProvider),
    networkInfo: ref.watch(networkInfoProvider),
    dio: ref.read(dioProvider),
  );
});

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier({
    required AuthRepository authRepository,
    required TokenStorage tokenStorage,
    required PreferencesStorage preferencesStorage,
    required NetworkInfo networkInfo,
    required Dio dio,
  })  : _authRepository = authRepository,
        _tokenStorage = tokenStorage,
        _preferencesStorage = preferencesStorage,
        _networkInfo = networkInfo,
        _dio = dio,
        _syncService = PersonalizationSyncService(
          authRepository: authRepository,
          preferencesStorage: preferencesStorage,
          networkInfo: networkInfo,
        ),
        super(const AuthState.initial()) {
    _bootstrap();
  }

  final AuthRepository _authRepository;
  final TokenStorage _tokenStorage;
  final PreferencesStorage _preferencesStorage;
  final NetworkInfo _networkInfo;
  final Dio _dio;
  final PersonalizationSyncService _syncService;
  bool _isBusy = false;

  Future<void> _bootstrap() async {
    if (const bool.fromEnvironment('INTEGRATION_TEST_MODE')) {
      final params = Uri.base.queryParameters;
      final access = params['access_token'];
      final refresh = params['refresh_token'];
      if (access != null &&
          access.isNotEmpty &&
          refresh != null &&
          refresh.isNotEmpty) {
        await _tokenStorage.saveTokens(
          accessToken: access,
          refreshToken: refresh,
          userId: params['user_id'],
        );
        state = AuthState.authenticated(
          User(
            id: params['user_id'] ?? 'integration-test',
            email: params['email'] ??
                await _tokenStorage.getUserEmail() ??
                'test@integration.local',
            name: 'Test User',
          ),
        );
        return;
      }
    }

    final token = await _tokenStorage.getAccessToken();
    if (token == null || token.isEmpty) {
      state = const AuthState.unauthenticated();
      return;
    }

    state = const AuthState.authenticating();
    final online = await _networkInfo.isConnected;
    if (!online) {
      // Don't create a ghost authenticated user — keep unauthenticated so UI
      // shows appropriate offline state instead of personalized content for nobody.
      state = const AuthState.unauthenticated(error: 'You are offline');
      return;
    }

    final result = await _authRepository.getCurrentUser();
    result.fold(
      // Preserve the failure message so the user knows why auth failed.
      (failure) =>
          state = AuthState.unauthenticated(error: failure.userMessage),
      (user) => state = AuthState.authenticated(user),
    );
    if (result is Right<Failure, User>) {
      // Reopening the app with a valid session restores server-backed
      // personalization (or pushes any not-yet-synced local selections).
      await _syncService.syncOnAuthenticated(result.value);
    }
  }

  Future<bool> sendOtp(String email) async {
    if (_isBusy) return false;
    _isBusy = true;
    try {
      state = AuthState.authenticating(maskedEmail: email);
      final result = await _authRepository.sendOtp(email);
      if (result.isLeft) {
        final message =
            result.fold((failure) => failure.userMessage, (_) => null);
        state = AuthState.unauthenticated(error: message);
        return false;
      }
      final response = result.fold(
        (_) => throw StateError('unreachable'),
        (value) => value,
      );
      await _preferencesStorage.setPendingOtpEmail(email);
      state = AuthState.authenticating(maskedEmail: response.maskedEmail);
      return true;
    } finally {
      _isBusy = false;
    }
  }

  Future<bool> verifyOtp(String email, String otp) async {
    if (_isBusy) return false;
    _isBusy = true;
    try {
      state = AuthState.authenticating(maskedEmail: email);
      final result = await _authRepository.verifyOtp(email, otp);

      if (result.isLeft) {
        final msg = result.fold((f) => f.userMessage, (_) => null);
        state = AuthState.unauthenticated(error: msg);
        return false;
      }

      final userResult = await _authRepository.getCurrentUser();
      if (userResult.isLeft) {
        final msg = userResult.fold((f) => f.userMessage, (_) => null);
        state = AuthState.unauthenticated(error: msg);
        return false;
      }

      final user =
          userResult.fold((_) => throw StateError('unreachable'), (u) => u);
      await _preferencesStorage.clearPendingOtpEmail();
      state = AuthState.authenticated(user);
      // The user just authenticated for the first time this session — this is
      // where any onboarding selections made while a guest (language,
      // district, interests) get pushed to the newly-linked backend profile,
      // or a returning user's saved profile gets restored locally.
      await _syncService.syncOnAuthenticated(user);
      await DeviceTokenRegistrar.registerIfConfigured(_dio);
      return true;
    } finally {
      _isBusy = false;
    }
  }

  Future<void> logout() async {
    if (_isBusy) return;
    _isBusy = true;
    try {
      // Always clear tokens locally — even if the server call fails.
      await _authRepository.logout();
      await _tokenStorage.clearTokens();
      await _preferencesStorage.clearPendingOtpEmail();
      state = const AuthState.unauthenticated();
    } finally {
      _isBusy = false;
    }
  }

  /// Alias for [logout] used by UI screens that prefer the term "sign out".
  Future<void> signOut() => logout();

  Future<void> completeOnboarding({
    required String languageCode,
    String? regionId,
    String? district,
    Set<String>? interests,
    bool enableNotifications = false,
  }) async {
    await _preferencesStorage.setLanguageCode(languageCode);
    if (regionId != null) {
      await _preferencesStorage.setRegionId(regionId);
    }
    if (district != null) {
      await _preferencesStorage.setDistrict(district);
    }
    if (interests != null) {
      await _preferencesStorage.setInterests(interests);
    }
    await _preferencesStorage.setOnboardingComplete(true);
  }
}
