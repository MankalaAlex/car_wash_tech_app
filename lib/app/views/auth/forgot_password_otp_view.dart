import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pinput/pinput.dart';

import 'package:car_wash_technician/app/controllers/auth/forgot_password_otp_controller.dart';
import 'package:car_wash_technician/app/theme/app_theme.dart';

/// Forgot password – step 2: verify the OTP sent by SMS.
class ForgotPasswordOtpView extends GetView<ForgotPasswordOtpController> {
  const ForgotPasswordOtpView({super.key});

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
          "account_verification".tr,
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
                              Icons.sms_rounded,
                              color: AppColors.secondaryLight,
                              size: 42,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 30),

                      Center(
                        child: Text(
                          "otp_sent_to".tr,
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 15,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Center(
                        child: Text(
                          controller.maskedMobile,
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                      ),

                      const SizedBox(height: 30),

                      // -----------------------------
                      // OTP pin input
                      // -----------------------------
                      Center(
                        child: Pinput(
                          controller: controller.otpCtrl,
                          length: controller.otpLength,
                          autofocus: true,
                          keyboardType: TextInputType.number,
                          onCompleted: (_) => controller.verifyOtp(),
                          defaultPinTheme: PinTheme(
                            width: 52,
                            height: 58,
                            textStyle: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w600,
                              color: Colors.black,
                            ),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.black26),
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          focusedPinTheme: PinTheme(
                            width: 52,
                            height: 58,
                            textStyle: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w600,
                              color: Colors.black,
                            ),
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: AppColors.secondaryLight,
                                width: 1.5,
                              ),
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          submittedPinTheme: PinTheme(
                            width: 52,
                            height: 58,
                            textStyle: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w600,
                              color: Colors.black,
                            ),
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: AppColors.secondaryLight,
                              ),
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // -----------------------------
                      // Expiry + resend
                      // -----------------------------
                      Obx(
                        () => Center(
                          child: Text(
                            controller.expirySeconds.value > 0
                                ? "${"otp_valid_for".tr} "
                                    "${controller.expiryCountdown}"
                                : "otp_expired_request_new".tr,
                            style: TextStyle(
                              color: controller.expirySeconds.value > 0
                                  ? Colors.grey[600]
                                  : Colors.red[700],
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 4),

                      Obx(
                        () => Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (controller.resendSeconds.value > 0)
                              Text(
                                "${"resend_in".tr} "
                                "${controller.resendCountdown}",
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            TextButton(
                              onPressed: controller.canResend
                                  ? controller.resendOtp
                                  : null,
                              child: controller.isResending.value
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Text(
                                      "resend_otp".tr,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: controller.canResend
                                            ? Colors.blue[700]
                                            : Colors.grey,
                                      ),
                                    ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // -----------------------------
                      // Verify button
                      // -----------------------------
                      Obx(
                        () => SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            onPressed: controller.isLoading.value
                                ? null
                                : controller.verifyOtp,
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
                                    "verify_otp".tr,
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
}
