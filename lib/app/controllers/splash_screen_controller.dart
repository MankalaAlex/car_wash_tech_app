import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../routes/app_routes.dart';
import '../helpers/secure_store.dart';
import '../helpers/shared_preferences.dart';

class SplashScreenController extends GetxController {
  /// Safety net only: the splash must never hang forever if the animation
  /// cannot be loaded/played on this platform.
  static const Duration _animationTimeout = Duration(seconds: 15);

  bool _startupChecked = false;
  bool _animationFinished = false;
  bool _navigated = false;
  String? _targetRoute;
  Timer? _timeoutTimer;

  @override
  void onInit() {
    super.onInit();
    debugPrint("[SPLASH] ✓ onInit called");
  }

  @override
  void onReady() {
    super.onReady();
    debugPrint('[SPLASH] onReady - resolving next route (navigation waits for '
        'the animation to complete)');

    _timeoutTimer = Timer(_animationTimeout, () {
      debugPrint('[SPLASH] ⏱ animation timeout - navigating anyway');
      onAnimationFinished();
    });

    _resolveNextRoute();
  }

  /// Called by the splash view once the Lottie animation reached its last
  /// frame. Navigation happens here — never on a fixed duration.
  void onAnimationFinished() {
    if (_animationFinished) return;
    _animationFinished = true;
    _timeoutTimer?.cancel();
    _navigateIfReady();
  }

  /// Simple startup check: only verify local token existence.
  /// NO API calls. Account deactivation detection happens in Dashboard
  /// when normal authenticated API calls are made.
  Future<void> _resolveNextRoute() async {
    if (_startupChecked) {
      debugPrint('[SPLASH] next route already resolved - skipping');
      return;
    }
    _startupChecked = true;

    debugPrint("[SPLASH] Checking for existing token...");
    String route;

    try {
      final token = await FlutterSecureStore()
          .getSingleValue(SharedPrefsHelper.accessToken);

      if (token != null && token.isNotEmpty) {
        debugPrint(
            "[SPLASH] ✓ Token exists - will navigate to Dashboard once the "
            "animation completes");
        // Token exists → Go to Dashboard.
        // Dashboard's onInit will call APIs that may trigger account-deactivation detection.
        route = Routes.dashboard;
      } else {
        debugPrint(
            "[SPLASH] ✗ No token - will navigate to Language Selection once the "
            "animation completes");
        route = Routes.langeSelection;
      }
    } catch (e) {
      debugPrint(
          "[SPLASH] ✗ Error checking token: $e - going to Language Selection");
      route = Routes.langeSelection;
    }

    _targetRoute = route;
    _navigateIfReady();
  }

  void _navigateIfReady() {
    if (_navigated) return;
    if (!_animationFinished) {
      debugPrint('[SPLASH] route known but animation still playing - waiting');
      return;
    }
    final route = _targetRoute;
    if (route == null) {
      debugPrint(
          '[SPLASH] animation done but route not resolved yet - waiting');
      return;
    }
    _navigated = true;
    debugPrint('[SPLASH] → navigating to $route');
    Get.offAllNamed(route);
  }

  @override
  void onClose() {
    _timeoutTimer?.cancel();
    super.onClose();
  }
}
