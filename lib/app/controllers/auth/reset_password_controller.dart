import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:car_wash_technician/app/helpers/api_error_helper.dart';
import 'package:car_wash_technician/app/helpers/flutter_toast.dart';
import 'package:car_wash_technician/app/models/auth/forgot_password_model.dart';
import 'package:car_wash_technician/app/repositories/auth/forgot_password_repository.dart';
import 'package:car_wash_technician/app/routes/app_routes.dart';

/// Step 3 of the forgot-password flow: sets the new password with the
/// `reset_token` returned by verify-otp (valid for 15 minutes by default).
class ResetPasswordController extends GetxController {
  final ForgotPasswordRepository repository = ForgotPasswordRepository();

  final newPasswordCtrl = TextEditingController();
  final confirmPasswordCtrl = TextEditingController();

  late final String resetToken;
  late final String maskedMobile;

  final isLoading = false.obs;
  final showNew = false.obs;
  final showConfirm = false.obs;

  /// Password policy (fixed in the backend): 6 – 72 characters.
  static const int minPasswordLength = 6;
  static const int maxPasswordLength = 72;

  @override
  void onInit() {
    super.onInit();

    final args = Get.arguments is Map ? Get.arguments as Map : const {};
    resetToken = (args['reset_token'] ?? '').toString();
    maskedMobile = (args['masked_mobile'] ?? '').toString();
  }

  // ================= VALIDATION =================
  bool validate() {
    final newPassword = newPasswordCtrl.text.trim();
    final confirmPassword = confirmPasswordCtrl.text.trim();

    if (newPassword.isEmpty || confirmPassword.isEmpty) {
      errorToast("all_fields_are_required".tr);
      return false;
    }

    if (newPassword.length < minPasswordLength ||
        newPassword.length > maxPasswordLength) {
      errorToast("password_must_be_6_to_72_characters".tr);
      return false;
    }

    if (newPassword != confirmPassword) {
      errorToast("passwords_do_not_match".tr);
      return false;
    }

    return true;
  }

  // ================= RESET PASSWORD =================
  Future<void> resetPassword() async {
    if (isLoading.value || !validate()) return;

    if (resetToken.isEmpty) {
      errorToast("something_went_wrong_please_try_again".tr);
      return;
    }

    isLoading.value = true;

    try {
      final response = await repository.resetPassword(
        resetToken: resetToken,
        newPassword: newPasswordCtrl.text.trim(),
        confirmPassword: confirmPasswordCtrl.text.trim(),
      );

      final result = ResetPasswordModel.fromJson(
        Map<String, dynamic>.from(response.data),
      );

      if (result.success) {
        successToast(result.message);

        newPasswordCtrl.clear();
        confirmPasswordCtrl.clear();

        // New password is active – send the technician back to login.
        Get.offAllNamed(Routes.login);
      } else {
        errorToast(
          result.message.isNotEmpty
              ? result.message
              : "something_went_wrong_please_try_again".tr,
        );
      }
    } on DioException catch (e) {
      // 400 / 401 / 410 – expired or invalid reset token, weak password, ...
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
    newPasswordCtrl.dispose();
    confirmPasswordCtrl.dispose();
    super.onClose();
  }
}
