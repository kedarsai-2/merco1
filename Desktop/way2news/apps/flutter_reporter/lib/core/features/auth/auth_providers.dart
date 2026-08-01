import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../constants/api_constants.dart';
import '../../network/dio_client.dart';
import '../../network/network_info.dart';
import '../../storage/storage_providers.dart';

enum AuthStatus {
  uninitialized,
  authenticating,
  authenticated,
  unauthenticated
}

final class AuthState {
  const AuthState({
    required this.status,
    this.userId,
    this.email,
    this.name,
    this.error,
    this.maskedEmail,
  });

  const AuthState.initial()
      : status = AuthStatus.uninitialized,
        userId = null,
        email = null,
        name = null,
        error = null,
        maskedEmail = null;

  const AuthState.authenticating({this.maskedEmail})
      : status = AuthStatus.authenticating,
        userId = null,
        email = null,
        name = null,
        error = null;

  const AuthState.authenticated({
    required this.userId,
    required this.email,
    required this.name,
  })  : status = AuthStatus.authenticated,
        error = null,
        maskedEmail = null;

  const AuthState.unauthenticated({this.error})
      : status = AuthStatus.unauthenticated,
        userId = null,
        email = null,
        name = null,
        maskedEmail = null;

  final AuthStatus status;
  final String? userId;
  final String? email;
  final String? name;
  final String? error;
  final String? maskedEmail;

  bool get isAuthenticated => status == AuthStatus.authenticated;
  bool get isLoading => status == AuthStatus.authenticating;
}

final authStateProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(
    dio: ref.watch(dioProvider),
    tokenStorage: ref.watch(tokenStorageProvider),
    networkInfo: ref.watch(networkInfoProvider),
  );
});

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier({
    required Dio dio,
    required TokenStorage tokenStorage,
    required NetworkInfo networkInfo,
  })  : _dio = dio,
        _tokenStorage = tokenStorage,
        _networkInfo = networkInfo,
        super(const AuthState.initial()) {
    _bootstrap();
  }

  final Dio _dio;
  final TokenStorage _tokenStorage;
  final NetworkInfo _networkInfo;

  Future<void> _bootstrap() async {
    final token = await _tokenStorage.getAccessToken();
    if (token == null || token.isEmpty) {
      state = const AuthState.unauthenticated();
      return;
    }

    state = const AuthState.authenticating();
    if (!await _networkInfo.isConnected) {
      state = AuthState.authenticated(
        userId: await _tokenStorage.getUserId() ?? 'offline',
        email: '',
        name: 'Reporter',
      );
      return;
    }

    try {
      final response = await _dio.get<Map<String, dynamic>>(ApiConstants.me);
      final data = response.data ?? {};
      state = AuthState.authenticated(
        userId: data['id']?.toString() ?? await _tokenStorage.getUserId() ?? '',
        email: data['email']?.toString() ?? '',
        name: data['name']?.toString() ?? 'Reporter',
      );
    } catch (_) {
      await _tokenStorage.clearTokens();
      state = const AuthState.unauthenticated();
    }
  }

  Future<bool> sendOtp(String email) async {
    state = AuthState.authenticating(maskedEmail: email);
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        ApiConstants.otpSend,
        data: {'email': email},
      );
      final masked = response.data?['maskedEmail']?.toString() ?? email;
      state = AuthState.authenticating(maskedEmail: masked);
      return true;
    } on DioException catch (e) {
      state = AuthState.unauthenticated(error: _authErrorMessage(e));
      return false;
    } catch (_) {
      state = AuthState.unauthenticated(
        error: 'Something went wrong. Please try again.',
      );
      return false;
    }
  }

  Future<bool> verifyOtp(String email, String otp) async {
    state = AuthState.authenticating(maskedEmail: email);
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        ApiConstants.otpVerify,
        data: {
          'email': email,
          'otp': otp,
          'deviceName': 'Way2News Reporter',
        },
      );
      final data = response.data ?? {};
      await _tokenStorage.saveTokens(
        accessToken: data['accessToken'] as String,
        refreshToken: data['refreshToken'] as String,
        userId: data['userId']?.toString(),
      );
      await _bootstrap();
      return state.isAuthenticated;
    } on DioException catch (e) {
      state = AuthState.unauthenticated(error: _authErrorMessage(e));
      return false;
    } catch (_) {
      state = AuthState.unauthenticated(
        error: 'Something went wrong. Please try again.',
      );
      return false;
    }
  }

  Future<void> logout() async {
    try {
      await _dio.post(ApiConstants.logout);
    } catch (_) {}
    await _tokenStorage.clearTokens();
    state = const AuthState.unauthenticated();
  }
}

String _authErrorMessage(DioException e) {
  final data = e.response?.data;
  if (data is Map && data['message'] != null) {
    return data['message'].toString();
  }
  if (e.type == DioExceptionType.connectionError ||
      e.type == DioExceptionType.connectionTimeout) {
    return 'No internet connection. Check your network and try again.';
  }
  if (e.response?.statusCode == 429) {
    return 'Too many attempts. Please wait a moment and try again.';
  }
  return 'Could not complete sign-in. Check your details and try again.';
}
