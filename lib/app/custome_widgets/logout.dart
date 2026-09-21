import 'package:car_wash_technician/app/helpers/shared_preferences.dart';
import 'package:get/get.dart';

import '../helpers/secure_store.dart';
import '../routes/app_routes.dart';
import '../services/account_deactivation_service.dart';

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
  await FlutterSecureStore().deleteAllData();

  await SharedPrefsHelper.clearAll();

  // Reset deactivation service state so it can show dialog again on next startup if needed
  AccountDeactivationService.resetDeactivationState();

  if (Get.currentRoute != Routes.login) {
    Get.offAllNamed(Routes.login);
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
