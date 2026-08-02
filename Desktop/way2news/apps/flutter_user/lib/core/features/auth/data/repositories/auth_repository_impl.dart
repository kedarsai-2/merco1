import 'package:dio/dio.dart';
import '../../../../error/failures.dart';
import '../../../../error/typedefs.dart';
import '../../../../network/api_exception_mapper.dart';
import '../../../../storage/storage_providers.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_api_service.dart';
import '../models/auth_tokens.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required AuthApiService apiService,
    required TokenStorage tokenStorage,
  })  : _api = apiService,
        _tokenStorage = tokenStorage;

  final AuthApiService _api;
  final TokenStorage _tokenStorage;

  @override
  ResultFuture<OtpSendResponse> sendOtp(String email) async {
    return _guard(() => _api.sendOtp({'email': email}));
  }

  @override
  ResultFuture<AuthTokens> verifyOtp(
    String email,
    String otp, {
    String? deviceName,
  }) async {
    return _guard(() async {
      final tokens = await _api.verifyOtp({
        'email': email,
        'otp': otp,
        if (deviceName != null) 'deviceName': deviceName,
      });
      await _tokenStorage.saveTokens(
        accessToken: tokens.accessToken,
        refreshToken: tokens.refreshToken,
      );
      return tokens;
    });
  }

  @override
  ResultFuture<AuthTokens> refreshToken(String refreshToken) async {
    return _guard(() async {
      final tokens = await _api.refreshToken({'refreshToken': refreshToken});
      await _tokenStorage.saveTokens(
        accessToken: tokens.accessToken,
        refreshToken: tokens.refreshToken,
      );
      return tokens;
    });
  }

  @override
  ResultFuture<void> logout() async {
    // Best-effort server call — local token clearing is the caller's responsibility.
    try {
      await _api.logout({});
    } catch (_) {
      // Network errors here must not prevent local token clearing.
    }
    return const Right(null);
  }

  @override
  ResultFuture<User> getCurrentUser() async {
    return _guard(() async {
      final dto = await _api.getCurrentUser();
      return dto.toEntity();
    });
  }

  @override
  ResultFuture<User> updateProfile({
    List<String>? interests,
    List<String>? preferredLanguages,
    String? district,
    String? state,
    String? mandalId,
    String? localityId,
    List<String>? suppressedCategorySlugs,
  }) async {
    return _guard(() async {
      final dto = await _api.updateProfile({
        if (interests != null) 'interests': interests,
        if (preferredLanguages != null)
          'preferredLanguages': preferredLanguages,
        if (district != null) 'district': district,
        if (state != null) 'state': state,
        if (mandalId != null) 'mandalId': mandalId,
        if (localityId != null) 'localityId': localityId,
        if (suppressedCategorySlugs != null)
          'suppressedCategorySlugs': suppressedCategorySlugs,
      });
      return dto.toEntity();
    });
  }

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() action) async {
    try {
      final result = await action();
      return Right(result);
    } on DioException catch (e) {
      return Left(mapDioExceptionToFailure(e));
    } catch (e) {
      return Left(Failure.unknown(message: e.toString()));
    }
  }
}
