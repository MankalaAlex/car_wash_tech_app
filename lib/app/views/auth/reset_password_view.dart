import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:car_wash_technician/app/controllers/auth/reset_password_controller.dart';
import 'package:car_wash_technician/app/theme/app_theme.dart';

/// Forgot password – step 3: set the new password using the reset token.
class ResetPasswordView extends GetView<ResetPasswordController> {
  const ResetPasswordView({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.black),
        title: Text(
          "reset_password".tr,
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => FocusScope.of(context).unfocus(),
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 25,
                  vertical: 20,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: (constraints.maxHeight - 40)
                        .clamp(0.0, double.infinity),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 20),

                      Center(
                        child: Container(
                          width: 85,
                          height: 85,
                          decoration: BoxDecoration(
                            color: AppColors.primaryLight,
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: const Center(
                            child: Icon(
                              Icons.password_rounded,
                              color: AppColors.secondaryLight,
                              size: 42,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 30),

                      Center(
                        child: Text(
                          "reset_password_subtitle".tr,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 15,
                            height: 1.3,
                          ),
                        ),
                      ),

                      const SizedBox(height: 35),

                      // -----------------------------
                      // New password
                      // -----------------------------
                      Text(
                        "new_password".tr,
                        style: textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 10),
                      _passwordField(
                        controller: controller.newPasswordCtrl,
                        isVisible: controller.showNew,
                        hint: "enter_your_password".tr,
                        onSubmitted: null,
                      ),

                      const SizedBox(height: 20),

                      // -----------------------------
                      // Confirm password
                      // -----------------------------
                      Text(
                        "confirm_password".tr,
                        style: textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 10),
                      _passwordField(
                        controller: controller.confirmPasswordCtrl,
                        isVisible: controller.showConfirm,
                        hint: "enter_your_password".tr,
                        onSubmitted: (_) => controller.resetPassword(),
                      ),

                      const SizedBox(height: 12),

                      Text(
                        "password_must_be_6_to_72_characters".tr,
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 12,
                        ),
                      ),

                      const SizedBox(height: 30),

                      // -----------------------------
                      // Reset button
                      // -----------------------------
                      Obx(
                        () => SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            onPressed: controller.isLoading.value
                                ? null
                                : controller.resetPassword,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.secondaryLight,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: controller.isLoading.value
                                ? const SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : Text(
                                    "reset_password".tr,
                                    style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // ================= PASSWORD FIELD =================
  Widget _passwordField({
    required TextEditingController controller,
    required RxBool isVisible,
    required String hint,
    ValueChanged<String>? onSubmitted,
  }) {
    return Obx(
      () => TextField(
        controller: controller,
        obscureText: !isVisible.value,
        textInputAction:
            onSubmitted == null ? TextInputAction.next : TextInputAction.done,
        onSubmitted: onSubmitted,
        scrollPadding: const EdgeInsets.only(bottom: 120),
        decoration: InputDecoration(
          prefixIcon: const Icon(Icons.lock_rounded),
          suffixIcon: IconButton(
            icon: Icon(
              isVisible.value
                  ? Icons.visibility_rounded
                  : Icons.visibility_off_rounded,
            ),
            onPressed: () => isVisible.value = !isVisible.value,
          ),
          hintText: hint,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }
}
