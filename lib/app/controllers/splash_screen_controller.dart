import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../routes/app_routes.dart';
import '../helpers/secure_store.dart';
import '../helpers/shared_preferences.dart';

class SplashScreenController extends GetxController {
  bool _startupChecked = false;

  @override
  void onInit() {
    super.onInit();
    debugPrint("[SPLASH] ✓ onInit called");
  }

  @override
  void onReady() {
    super.onReady();
    debugPrint('[SPLASH] onReady - checking token and navigating');
    checkTokenAndNavigate();
  }

  /// Simple startup check: only verify local token existence.
  /// NO API calls. Account deactivation detection happens in Dashboard
  /// when normal authenticated API calls are made.
  Future<void> checkTokenAndNavigate() async {
    if (_startupChecked) {
      debugPrint('[SPLASH] checkTokenAndNavigate already executed - skipping');
      return;
    }
    _startupChecked = true;

    debugPrint("[SPLASH] Checking for existing token...");

    try {
      final token = await FlutterSecureStore()
          .getSingleValue(SharedPrefsHelper.accessToken);

      if (token != null && token.isNotEmpty) {
        debugPrint(
            "[SPLASH] ✓ Token exists - navigating immediately to Dashboard");
        // Token exists → Go to Dashboard immediately.
        // Dashboard's onInit will call APIs that may trigger account-deactivation detection.
        Get.offAllNamed(Routes.dashboard);
      } else {
        debugPrint(
            "[SPLASH] ✗ No token - navigating to Language Selection/Login");
        Get.offAllNamed(Routes.langeSelection);
      }
    } catch (e) {
      debugPrint(
          "[SPLASH] ✗ Error checking token: $e - going to Language Selection");
      Get.offAllNamed(Routes.langeSelection);
    }
  }
}
