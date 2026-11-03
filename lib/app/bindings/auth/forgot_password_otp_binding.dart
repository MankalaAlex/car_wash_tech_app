import 'package:get/get.dart';

import '../../controllers/auth/forgot_password_otp_controller.dart';

class ForgotPasswordOtpBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => ForgotPasswordOtpController());
  }
}
