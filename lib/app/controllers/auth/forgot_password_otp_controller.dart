import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:car_wash_technician/app/helpers/api_error_helper.dart';
import 'package:car_wash_technician/app/helpers/flutter_toast.dart';
import 'package:car_wash_technician/app/models/auth/forgot_password_model.dart';
import 'package:car_wash_technician/app/repositories/auth/forgot_password_repository.dart';
import 'package:car_wash_technician/app/routes/app_routes.dart';

/// Step 2 of the forgot-password flow: verifies the 6 digit OTP and forwards
/// the short lived `reset_token` to the reset-password screen.
///
/// Timers come from the server response:
///  * `expires_in_seconds`  – OTP validity (default 300 s)
///  * `resend_after_seconds` – resend cooldown (default 60 s)
class ForgotPasswordOtpController extends GetxController {
  final ForgotPasswordRepository repository = ForgotPasswordRepository();

  final otpCtrl = TextEditingController();

  late final String mobile;
  late final String maskedMobile;
  late final int otpLength;

  final isLoading = false.obs;
  final isResending = false.obs;

  /// Remaining seconds before "Resend OTP" becomes available again.
  final resendSeconds = 0.obs;

  /// Remaining seconds of OTP validity.
  final expirySeconds = 0.obs;

  Timer? _resendTimer;
  Timer? _expiryTimer;

  bool get canResend => resendSeconds.value == 0 && !isResending.value;

  String get resendCountdown => _format(resendSeconds.value);
  String get expiryCountdown => _format(expirySeconds.value);

  @override
  void onInit() {
    super.onInit();

    final args = Get.arguments is Map ? Get.arguments as Map : const {};
    mobile = (args['mobile'] ?? '').toString();
    maskedMobile = (args['masked_mobile'] ?? mobile).toString();
    otpLength = int.tryParse('${args['otp_length'] ?? 6}') ?? 6;

    _startTimers(
      resendAfter: int.tryParse('${args['resend_after_seconds'] ?? 60}') ?? 60,
      expiresIn: int.tryParse('${args['expires_in_seconds'] ?? 300}') ?? 300,
    );
  }

  // ================= TIMERS =================

  void _startTimers({required int resendAfter, required int expiresIn}) {
    _resendTimer?.cancel();
    _expiryTimer?.cancel();

    resendSeconds.value = resendAfter;
    expirySeconds.value = expiresIn;

    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (resendSeconds.value <= 1) {
        resendSeconds.value = 0;
        timer.cancel();
      } else {
        resendSeconds.value--;
      }
    });

    _expiryTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (expirySeconds.value <= 1) {
        expirySeconds.value = 0;
        timer.cancel();
      } else {
        expirySeconds.value--;
      }
    });
  }

  String _format(int totalSeconds) {
    final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  // ================= VERIFY OTP =================

  Future<void> verifyOtp() async {
    if (isLoading.value) return;

    final otp = otpCtrl.text.trim();

    if (otp.length != otpLength) {
      errorToast("otp_is_required".tr);
      return;
    }

    isLoading.value = true;

    try {
      final response = await repository.verifyOtp(mobile: mobile, otp: otp);
      final result = VerifyOtpModel.fromJson(
        Map<String, dynamic>.from(response.data),
      );

      if (result.success && result.verified && result.resetToken.isNotEmpty) {
        successToast(result.message);

        _resendTimer?.cancel();
        _expiryTimer?.cancel();

        Get.toNamed(
          Routes.resetPassword,
          arguments: {
            'reset_token': result.resetToken,
            'masked_mobile': result.mobileMasked.isNotEmpty
                ? result.mobileMasked
                : maskedMobile,
            'token_expires_in_seconds': result.tokenExpiresInSeconds,
          },
        );
      } else {
        errorToast(
          result.message.isNotEmpty ? result.message : "invalid_otp".tr,
        );
      }
    } on DioException catch (e) {
      errorToast(apiErrorMessage(e, "invalid_otp".tr));
    } catch (e) {
      errorToast("unexpected_error_occurred".tr);
    } finally {
      isLoading.value = false;
    }
  }

  // ================= RESEND OTP =================

  Future<void> resendOtp() async {
    if (!canResend) return;

    isResending.value = true;

    try {
      // Dedicated endpoint: employee/forgot-password/resend-otp
      final response = await repository.resendOtp(mobile: mobile);
      final result = SendOtpModel.fromJson(
        Map<String, dynamic>.from(response.data),
      );

      if (result.success) {
        successToast(result.message);
        otpCtrl.clear();

        _startTimers(
          resendAfter: result.resendAfterSeconds,
          expiresIn: result.expiresInSeconds,
        );
      } else {
        errorToast(
          result.message.isNotEmpty
              ? result.message
              : "something_went_wrong_please_try_again".tr,
        );
      }
    } on DioException catch (e) {
      // Respect the server cooldown when it answers 429.
      final retryAfter = apiRetryAfterSeconds(e);
      if (retryAfter != null && retryAfter > 0) {
        resendSeconds.value = retryAfter;
      }
      errorToast(
        apiErrorMessage(e, "something_went_wrong_please_try_again".tr),
      );
    } catch (e) {
      errorToast("unexpected_error_occurred".tr);
    } finally {
      isResending.value = false;
    }
  }

  @override
  void onClose() {
    _resendTimer?.cancel();
    _expiryTimer?.cancel();
    otpCtrl.dispose();
    super.onClose();
  }
}
