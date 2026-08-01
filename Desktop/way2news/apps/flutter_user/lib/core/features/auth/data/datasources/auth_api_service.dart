import 'package:dio/dio.dart';
import '../../../../constants/api_constants.dart';
import '../models/auth_tokens.dart';

/// Typed HTTP client for authentication endpoints (user-service).
class AuthApiService {
  AuthApiService(this._dio);

  final Dio _dio;

  Future<OtpSendResponse> sendOtp(Map<String, dynamic> body) async {
    final response = await _dio.post<Map<String, dynamic>>(
      ApiConstants.otpSend,
      data: body,
    );
    return OtpSendResponse.fromJson(response.data!);
  }

  Future<AuthTokens> verifyOtp(Map<String, dynamic> body) async {
    final response = await _dio.post<Map<String, dynamic>>(
      ApiConstants.otpVerify,
      data: body,
    );
    return AuthTokens.fromJson(response.data!);
  }

  Future<AuthTokens> refreshToken(Map<String, dynamic> body) async {
    final response = await _dio.post<Map<String, dynamic>>(
      ApiConstants.refresh,
      data: body,
    );
    return AuthTokens.fromJson(response.data!);
  }

  Future<void> logout(Map<String, dynamic> body) async {
    await _dio.post<void>(ApiConstants.logout, data: body);
  }

  Future<UserDto> getCurrentUser() async {
    final response = await _dio.get<Map<String, dynamic>>(ApiConstants.me);
    return UserDto.fromJson(response.data!);
  }

  Future<UserDto> updateProfile(Map<String, dynamic> body) async {
    final response = await _dio.patch<Map<String, dynamic>>(
      ApiConstants.me,
      data: body,
    );
    return UserDto.fromJson(response.data!);
  }
}
