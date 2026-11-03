import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:car_wash_technician/app/helpers/api_error_helper.dart';
import 'package:car_wash_technician/app/helpers/flutter_toast.dart';
import 'package:car_wash_technician/app/models/auth/forgot_password_model.dart';
import 'package:car_wash_technician/app/repositories/auth/forgot_password_repository.dart';
import 'package:car_wash_technician/app/routes/app_routes.dart';

/// Step 1 of the forgot-password flow: the technician enters the mobile number
/// registered with the employee account and receives an OTP by SMS.
class ForgotPasswordController extends GetxController {
  final ForgotPasswordRepository repository = ForgotPasswordRepository();

  final mobileCtrl = TextEditingController();

  final isLoading = false.obs;

  /// Server expects the local Saudi format `05XXXXXXXX` (it normalises
  /// `+966...` / `966...` on its own, but we send it already normalised).
  static String normalizeMobile(String input) {
    var mobile = input.replaceAll(RegExp(r'[^0-9+]'), '');
    if (mobile.startsWith('+966')) {
      mobile = '0${mobile.substring(4)}';
    } else if (mobile.startsWith('966')) {
      mobile = '0${mobile.substring(3)}';
    } else if (mobile.startsWith('5') && mobile.length == 9) {
      mobile = '0$mobile';
    }
    return mobile;
  }

  static bool isValidMobile(String mobile) =>
      RegExp(r'^05\d{8}$').hasMatch(mobile);

  Future<void> sendOtp() async {
    if (isLoading.value) return;

    final mobile = normalizeMobile(mobileCtrl.text);

    if (mobileCtrl.text.trim().isEmpty) {
      errorToast("mobile_number_is_required".tr);
      return;
    }

    if (!isValidMobile(mobile)) {
      errorToast("enter_valid_mobile_number".tr);
      return;
    }

    isLoading.value = true;

    try {
      final response = await repository.sendOtp(mobile: mobile);
      final result = SendOtpModel.fromJson(
        Map<String, dynamic>.from(response.data),
      );

      if (result.success) {
        successToast(result.message);

        Get.toNamed(
          Routes.forgotPasswordOtp,
          arguments: {
            'mobile': mobile,
            'masked_mobile': result.mobileMasked,
            'otp_length': result.otpLength,
            'expires_in_seconds': result.expiresInSeconds,
            'resend_after_seconds': result.resendAfterSeconds,
          },
        );
      } else {
        errorToast(
          result.message.isNotEmpty
              ? result.message
              : "something_went_wrong_please_try_again".tr,
        );
      }
    } on DioException catch (e) {
      errorToast(
        apiErrorMessage(e, "something_went_wrong_please_try_again".tr),
      );
    } catch (e) {
      errorToast("unexpected_error_occurred".tr);
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    mobileCtrl.dispose();
    super.onClose();
  }
}
