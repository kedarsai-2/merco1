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
}
