import 'package:car_wash_technician/app/helpers/shared_preferences.dart';
import 'package:get/get.dart';

import '../helpers/secure_store.dart';
import '../routes/app_routes.dart';
import '../services/account_deactivation_service.dart';
import '../services/notification_service.dart';

bool _logoutInProgress = false;

Future<void> logout({bool forceLogout = true}) async {
  // You can add confirmation dialog here if needed
  // if (SharedPrefsHelper.readBoolean("checkIn") && !forceLogout) {
  //   Get.dialog(
  //     CustomConfirmationDialog(
  //       header: "cons_confirmation".tr,
  //       body: 'cons_aut_clcok_out'.tr,
  //       onYes: () async {
  //         deleteDataAndRedirectLoginPage();
  //       },
  //       noText: 'cons_cancel'.tr,
  //       yesText: "cons_continue".tr,
  //     ),
  //     barrierColor: Constants.bgBackDropColor,
  //     barrierDismissible:
  //         false, // Prevents closing the dialog by tapping outside
  //   );
  // }

  await deleteDataAndRedirectLoginPage();
}

Future<void> deleteDataAndRedirectLoginPage() async {
  // Guard against re-entrant calls.
  //
  // logout() is triggered by the Dio 401 handler. The unregister call below
  // (DELETE /employee/fcm-token) can itself return 401 — e.g. once the token
  // has been cleared during logout, or when the account was deactivated — which
  // re-triggers logout() again. Without this guard that becomes an infinite
  // loop that floods the API and wipes any session the user tries to create.
  if (_logoutInProgress) return;
  _logoutInProgress = true;

  try {
    final accessToken = await FlutterSecureStore().getSingleValue(
      SharedPrefsHelper.accessToken,
    );

    // Only unregister the device token while a session token still exists;
    // otherwise the request goes out as "Bearer null" and returns 401.
    if (accessToken != null && accessToken.isNotEmpty) {
      try {
        if (Get.isRegistered<NotificationService>()) {
          await NotificationService.to.unregisterToken();
        }
      } catch (e) {
        // Logout must never be blocked by a failing notification call.
      }
    }

    await FlutterSecureStore().deleteAllData();

    await SharedPrefsHelper.clearAll();

    // Reset deactivation service state so it can show dialog again on next startup if needed
    AccountDeactivationService.resetDeactivationState();

    if (Get.currentRoute != Routes.login) {
      Get.offAllNamed(Routes.login);
    }
  } finally {
    _logoutInProgress = false;
  }
}
// Future<void> deleteDataAndRedirectLoginPage() async {
//   await FlutterSecureStore().deleteAllData();

//   // Remove other stored data if required:
//   // Storage.remove(Storage.loginResponse);
//   // Storage.remove(Storage.username);
//   // Storage.remove(Storage.emailId);
//   // Storage.remove(Storage.mobileNo);
//   // Storage.remove(Storage.accountID);

//   // Prevent redundant navigation during repeated logout calls
//   if (Get.currentRoute != Routes.login) {
//     Get.offAllNamed(Routes.login);
//   }
// }
