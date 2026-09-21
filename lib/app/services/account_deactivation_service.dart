import 'package:car_wash_technician/app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:car_wash_technician/app/services/socket_service.dart';
import 'package:car_wash_technician/app/custome_widgets/logout.dart';

class AccountDeactivationService {
  static bool _shown = false;

  static bool _isLoggingOut = false;

  /// Whether the deactivation dialog was already shown.
  static bool get wasShown => _shown;

  /// Reset the deactivation state (called on logout completion to allow re-showing on next startup)
  static void resetDeactivationState() {
    debugPrint('[DEACT] Resetting deactivation state (_shown = false)');
    _shown = false;
    _isLoggingOut = false;
  }

  /// Show the account deactivation dialog once. When user taps OK,
  /// clear session and navigate to login (reuses existing logout flow).
  static Future<void> showDeactivatedDialog({String? message}) async {
    if (_shown) return;
    _shown = true;

    final displayMessage =
        message ?? "Your account has been deactivated by the admin.";

    debugPrint(
        '[DEACT] showDeactivatedDialog called; message: $displayMessage');

    // Ensure dialog is shown on next frame to avoid navigator issues during startup
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Get.dialog(
        WillPopScope(
          onWillPop: () async => false,
          child: AlertDialog(
            title: const Text('Account Deactivated'),
            content: Text(displayMessage),
            actions: [
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () async {
                    if (_isLoggingOut) return;

                    _isLoggingOut = true;

                    try {
                      // Close the dialog first
                      if (Get.isDialogOpen == true) {
                        Get.back();
                      }

                      // Disconnect socket
                      if (Get.isRegistered<SocketService>()) {
                        Get.find<SocketService>().disconnect();
                      }

                      // Clear session and navigate to login
                      await logout();
                    } catch (e) {
                      debugPrint('[DEACT] Logout failed: $e');
                      _isLoggingOut = false;
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.secondaryLight,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'OK',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
            // actions: [
            //   TextButton(
            //     onPressed: () async {
            //       if (_isLoggingOut) return;

            //       _isLoggingOut = true;

            //       debugPrint('[DEACT] OK pressed - starting logout');

            //       try {
            //         // Close the deactivation dialog first
            //         if (Get.isDialogOpen == true) {
            //           Get.back();
            //         }

            //         // Disconnect socket
            //         if (Get.isRegistered<SocketService>()) {
            //           Get.find<SocketService>().disconnect();
            //         }

            //         // Clear storage and navigate to login
            //         await logout();

            //         debugPrint('[DEACT] logout() completed');
            //       } catch (e) {
            //         debugPrint('[DEACT] Logout failed: $e');
            //         _isLoggingOut = false;
            //       }
            //     },
            //     // onPressed: () async {
            //     //   if (_isLoggingOut) return;
            //     //   _isLoggingOut = true;

            //     //   debugPrint(
            //     //       '[DEACT] OK pressed on deactivation dialog - starting logout');
            //     //   try {
            //     //     if (Get.isRegistered<SocketService>()) {
            //     //       debugPrint(
            //     //           '[DEACT] Disconnecting SocketService before logout');
            //     //       Get.find<SocketService>().disconnect();
            //     //     }

            //     //     await logout();
            //     //     debugPrint('[DEACT] logout() completed');
            //     //   } catch (e) {
            //     //     debugPrint('Deactivation logout failed: $e');
            //     //     _isLoggingOut = false;
            //     //   }
            //     // },
            //     child: const Text('OK'),
            //   )
            // ],
          ),
        ),
        barrierDismissible: false,
      );
    });
  }
}
