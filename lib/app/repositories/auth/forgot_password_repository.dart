import 'package:dio/dio.dart';

import '../../config/environment.dart';
import '../../services/endpoints.dart';

/// Employee forgot-password APIs.
///
/// These endpoints are unauthenticated (`requiredAuthToken: false`) so they use
/// a dedicated Dio instance: [ApiService] swallows the error body on 4xx
/// responses, but the OTP flow needs the server messages
/// ("Invalid OTP", "OTP expired", resend cooldown, ...), which are read from
/// the thrown [DioException].
class ForgotPasswordRepository {
  ForgotPasswordRepository();

  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: Environment.baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      sendTimeout: const Duration(seconds: 15),
      headers: {'Content-Type': 'application/json'},
    ),
  );

  /// Step 1 – sends the 6 digit OTP to the registered mobile number.
  Future<Response> sendOtp({required String mobile}) async {
    return await _dio.post(
      EndPoints.apiPostForgotPasswordSendOtp,
      data: {'mobile': mobile},
    );
  }

  /// Resends a fresh OTP (only allowed after the server side cooldown).
  Future<Response> resendOtp({required String mobile}) async {
    return await _dio.post(
      EndPoints.apiPostForgotPasswordResendOtp,
      data: {'mobile': mobile},
    );
  }

  /// Step 2 – verifies the OTP and returns the short lived `reset_token`.
  Future<Response> verifyOtp({
    required String mobile,
    required String otp,
  }) async {
    return await _dio.post(
      EndPoints.apiPostForgotPasswordVerifyOtp,
      data: {'mobile': mobile, 'otp': otp},
    );
  }

  /// Step 3 – sets the new password using the `reset_token`.
  Future<Response> resetPassword({
    required String resetToken,
    required String newPassword,
    required String confirmPassword,
  }) async {
    return await _dio.post(
      EndPoints.apiPostForgotPasswordResetPassword,
      data: {
        'reset_token': resetToken,
        'new_password': newPassword,
        'confirm_password': confirmPassword,
      },
    );
  }
}
