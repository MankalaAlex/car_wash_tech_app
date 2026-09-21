import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:car_wash_technician/app/helpers/flutter_toast.dart';
import 'package:car_wash_technician/app/helpers/secure_store.dart';
import 'package:car_wash_technician/app/helpers/shared_preferences.dart';
import 'package:car_wash_technician/app/repositories/auth/auth_repository.dart';
import '../../routes/app_routes.dart';

class LoginController extends GetxController {
  final AuthRepository _repo = AuthRepository();

  final employeeIdController = TextEditingController();
  final passwordController = TextEditingController();

  var showPassword = false.obs;
  var isLoading = false.obs;

  Future<void> login() async {
    final employeeId = employeeIdController.text.trim();
    final password = passwordController.text.trim();

    if (employeeId.isEmpty) {
      errorToast("employee_id_is_required".tr);
      return;
    }

    if (password.isEmpty) {
      errorToast("password_is_required".tr);
      return;
    }

    // Prevent multiple login requests
    if (isLoading.value) return;

    // Show loader immediately
    isLoading.value = true;

    try {
      final response = await _repo.postLogin({
        "user_id": employeeId,
        "password": password,
      });

      if (response.data["success"] == true) {
        final employee = response.data["employee"];
        final token = response.data["token"];

        await SharedPrefsHelper.clearAll();

        await SharedPrefsHelper.setString(
          "employeeId",
          employee["id"] ?? "",
        );

        await SharedPrefsHelper.setString(
          "employeeName",
          "${employee["first_name"] ?? ""} "
              "${employee["last_name"] ?? ""}",
        );

        await SharedPrefsHelper.setString(
          "employeeDesignation",
          employee["designation"] ?? "",
        );

        await FlutterSecureStore().storeSingleValue(
          SharedPrefsHelper.accessToken,
          token,
        );

        // Navigate to dashboard
        Get.offAllNamed(Routes.dashboard);
      }
    } on DioException catch (e) {
      final responseData = e.response?.data;

      if (responseData is Map<String, dynamic>) {
        final errorCode = responseData["code"];
        final errorMessage = responseData["error"] ?? responseData["message"];

        if (errorCode == "ACCOUNT_DEACTIVATED") {
          errorToast(
            errorMessage ??
                "Account has been deactivated. Please contact the administrator.",
          );
        } else {
          errorToast(errorMessage ?? "invalid_credentials".tr);
        }
      } else {
        errorToast("invalid_credentials".tr);
      }
    } catch (e) {
      debugPrint("LOGIN ERROR: $e");
      errorToast("Login failed. Please try again.");
    } finally {
      // Stop loader after request and handling finish
      isLoading.value = false;
    }
  }

  // Future<void> login() async {
  //   final employeeId = employeeIdController.text.trim();
  //   final password = passwordController.text.trim();

  //   if (employeeId.isEmpty) {
  //     errorToast("employee_id_is_required".tr);
  //     return;
  //   }

  //   if (password.isEmpty) {
  //     errorToast("password_is_required".tr);
  //     return;
  //   }
  //   if (isLoading.value) return;

  //   isLoading.value = true;

  //   try {
  //     // Keep your existing login request and success handling here.
  //   } catch (e) {
  //     debugPrint("LOGIN ERROR: $e");
  //     errorToast("Login failed. Please try again.");
  //   } finally {
  //     isLoading.value = false;
  //   }
  //   try {
  //     final response = await _repo.postLogin({
  //       "user_id": employeeId,
  //       "password": password,
  //     });

  //     if (response.data["success"] == true) {
  //       final employee = response.data["employee"];
  //       final token = response.data["token"];

  //       await SharedPrefsHelper.clearAll();

  //       await SharedPrefsHelper.setString("employeeId", employee["id"] ?? "");
  //       await SharedPrefsHelper.setString(
  //         "employeeName",
  //         "${employee["first_name"] ?? ""} ${employee["last_name"] ?? ""}",
  //       );
  //       await SharedPrefsHelper.setString(
  //         "employeeDesignation",
  //         employee["designation"] ?? "",
  //       );

  //       await FlutterSecureStore().storeSingleValue(
  //         SharedPrefsHelper.accessToken,
  //         token,
  //       );

  //       Get.offAllNamed(Routes.dashboard);
  //     }
  //   } on DioException catch (e) {
  //     final responseData = e.response?.data;

  //     if (responseData is Map<String, dynamic>) {
  //       final errorCode = responseData["code"];
  //       final errorMessage = responseData["error"] ?? responseData["message"];

  //       if (errorCode == "ACCOUNT_DEACTIVATED") {
  //         errorToast(
  //           errorMessage ??
  //               "Account has been deactivated. Please contact the administrator.",
  //         );
  //       } else {
  //         errorToast(
  //           errorMessage ?? "invalid_credentials".tr,
  //         );
  //       }
  //     } else {
  //       errorToast("invalid_credentials".tr);
  //     }
  //   }
  // }
}
