import '../../../../error/typedefs.dart';
import '../entities/user.dart';
import '../../data/models/auth_tokens.dart';

abstract interface class AuthRepository {
  ResultFuture<OtpSendResponse> sendOtp(String email);

  ResultFuture<AuthTokens> verifyOtp(
    String email,
    String otp, {
    String? deviceName,
  });

  ResultFuture<AuthTokens> refreshToken(String refreshToken);

  ResultFuture<void> logout();

  ResultFuture<User> getCurrentUser();

  /// Persists onboarding personalization (language, interests, district,
  /// state) to the authenticated user's backend profile. Only non-null
  /// fields are sent — omitted fields are left unchanged server-side.
  ResultFuture<User> updateProfile({
    List<String>? interests,
    List<String>? preferredLanguages,
    String? district,
    String? state,
    String? mandalId,
    String? localityId,
    List<String>? suppressedCategorySlugs,
  });
}
