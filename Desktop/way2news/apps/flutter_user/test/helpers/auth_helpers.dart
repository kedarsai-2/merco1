import 'package:flutter_user/core/features/auth/domain/entities/user.dart';
import 'package:flutter_user/core/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter_user/core/features/auth/data/models/auth_tokens.dart';
import 'package:flutter_user/core/error/typedefs.dart';

/// Fake auth repository that records call arguments for assertion.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({
    this.sendOtpResult =
        const Right(OtpSendResponse(maskedEmail: 't***t@domain.com')),
    this.verifyOtpResult = const Right(AuthTokens(
      accessToken: 'fake-access-token',
      refreshToken: 'fake-refresh-token',
      expiresIn: 900,
    )),
    this.refreshResult = const Right(AuthTokens(
      accessToken: 'fresh-access-token',
      refreshToken: 'fresh-refresh-token',
      expiresIn: 900,
    )),
    this.logoutResult = const Right(null),
    this.getCurrentUserResult = const Right(User(
      id: 'user-001',
      email: 'test@domain.com',
      name: 'Test User',
    )),
    Result<User>? updateProfileResult,
  }) : updateProfileResult = updateProfileResult ?? getCurrentUserResult;

  final Result<OtpSendResponse> sendOtpResult;
  final Result<AuthTokens> verifyOtpResult;
  final Result<AuthTokens> refreshResult;
  final Result<void> logoutResult;
  final Result<User> getCurrentUserResult;
  final Result<User> updateProfileResult;

  final List<Map<String, dynamic>> _updateProfileCalls = [];
  List<Map<String, dynamic>> get updateProfileCalls =>
      List.unmodifiable(_updateProfileCalls);

  final List<String> _sentOtps = [];
  List<String> get sentOtps => List.unmodifiable(_sentOtps);

  final List<_VerifyAttempt> _verifyAttempts = [];
  List<_VerifyAttempt> get verifyAttempts => List.unmodifiable(_verifyAttempts);

  bool logoutCalled = false;

  @override
  Future<Result<OtpSendResponse>> sendOtp(String email) async {
    _sentOtps.add(email);
    return sendOtpResult;
  }

  @override
  Future<Result<AuthTokens>> verifyOtp(
    String email,
    String otp, {
    String? deviceName,
  }) async {
    _verifyAttempts
        .add(_VerifyAttempt(email: email, otp: otp, deviceName: deviceName));
    return verifyOtpResult;
  }

  @override
  Future<Result<AuthTokens>> refreshToken(String refreshToken) async {
    return refreshResult;
  }

  @override
  Future<Result<void>> logout() async {
    logoutCalled = true;
    return logoutResult;
  }

  @override
  Future<Result<User>> getCurrentUser() async {
    return getCurrentUserResult;
  }

  @override
  Future<Result<User>> updateProfile({
    List<String>? interests,
    List<String>? preferredLanguages,
    String? district,
    String? state,
    String? mandalId,
    String? localityId,
    List<String>? suppressedCategorySlugs,
  }) async {
    _updateProfileCalls.add({
      if (interests != null) 'interests': interests,
      if (preferredLanguages != null) 'preferredLanguages': preferredLanguages,
      if (district != null) 'district': district,
      if (state != null) 'state': state,
      if (mandalId != null) 'mandalId': mandalId,
      if (localityId != null) 'localityId': localityId,
      if (suppressedCategorySlugs != null)
        'suppressedCategorySlugs': suppressedCategorySlugs,
    });
    return updateProfileResult;
  }
}

class _VerifyAttempt {
  const _VerifyAttempt(
      {required this.email, required this.otp, this.deviceName});
  final String email;
  final String otp;
  final String? deviceName;
}

/// A fake [TokenStorage] that captures calls.
class FakeTokenStorage {
  String? _accessToken;
  String? _refreshToken;
  String? _userId;
  bool cleared = false;

  Future<String?> getAccessToken() async => _accessToken;
  Future<String?> getRefreshToken() async => _refreshToken;
  Future<String?> getUserId() async => _userId;
  Future<void> saveTokens(
      {required String accessToken,
      required String refreshToken,
      String? userId}) async {
    _accessToken = accessToken;
    _refreshToken = refreshToken;
    _userId = userId;
  }

  Future<void> clearTokens() async {
    _accessToken = null;
    _refreshToken = null;
    _userId = null;
    cleared = true;
  }
}

/// A fake [PreferencesStorage] for testing.
class FakePreferencesStorage {
  bool _onboardingComplete = false;
  List<String> _selectedInterests = [];

  bool get onboardingComplete => _onboardingComplete;
  List<String> get selectedInterests => _selectedInterests;

  Future<void> setOnboardingComplete(bool value) async {
    _onboardingComplete = value;
  }

  Future<void> setSelectedInterests(List<String> interests) async {
    _selectedInterests = interests;
  }
}

/// Default test email used across widget tests.
const kTestEmail = 'testuser@integration.nexvaani.test';

/// OTP that the fake repository returns success for.
const kValidOtp = '123456';

/// Wrong OTP — causes auth failure in fake.
const kWrongOtp = '999999';
