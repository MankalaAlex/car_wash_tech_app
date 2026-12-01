import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:car_wash_technician/app/helpers/flutter_toast.dart';
import 'package:car_wash_technician/app/helpers/secure_store.dart';
import 'package:car_wash_technician/app/helpers/shared_preferences.dart';
import 'package:car_wash_technician/app/repositories/auth/auth_repository.dart';
import 'package:car_wash_technician/app/services/notification_service.dart';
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

        final serviceAreas = (employee["service_areas"] as List? ?? [])
            .map((area) => area["area_name"] ?? area["name"] ?? "")
            .where((value) => value.toString().trim().isNotEmpty)
            .toList();

        final serviceZones = (employee["service_zones"] as List? ?? [])
            .map((zone) => zone["name"] ?? "")
            .where((value) => value.toString().trim().isNotEmpty)
            .toList();

        await SharedPrefsHelper.clearAll();

        await SharedPrefsHelper.setString("employeeId", employee["id"] ?? "");

        await SharedPrefsHelper.setString(
          "employeeName",
          "${employee["first_name"] ?? ""} "
              "${employee["last_name"] ?? ""}",
        );

        await SharedPrefsHelper.setString(
          "employeeDesignation",
          employee["designation"] ?? "",
        );

        await SharedPrefsHelper.setString(
          "employeeServiceAreas",
          jsonEncode(serviceAreas),
        );

        await SharedPrefsHelper.setString(
          "employeeServiceZones",
          jsonEncode(serviceZones),
        );

        await FlutterSecureStore().storeSingleValue(
          SharedPrefsHelper.accessToken,
          token,
        );

        // Register this device for push notifications. Failures are caught
        // inside the service so login can never fail because of FCM.
        // `ensureStarted` also recreates the service when GetX dropped it on
        // the previous logout, which otherwise left the account with no device
        // token and therefore no notifications at all.
        final notifications = await NotificationService.ensureStarted();
        await notifications.registerTokenForCurrentEmployee();

        // Navigate to dashboard
        Get.offAllNamed(Routes.dashboard);
      }
    } on DioException catch (e) {
      final responseData = e.response?.data;

      if (responseData is Map<String, dynamic>) {
        final errorCode = responseData["code"];
        final errorMessage = responseData["error"] ?? responseData["message"];

        if (errorCode == "ACCOUNT_DEACTIVATED") {
          errorToast(errorMessage ?? "account_deactivated_contact_admin".tr);
        } else if (errorCode == "APPROVAL_PENDING") {
          // Technician added by a partner: the admin has not approved him yet.
          errorToast(errorMessage ?? "approval_pending_contact_partner".tr);
        } else if (errorCode == "APPROVAL_REJECTED") {
          errorToast(errorMessage ?? "approval_rejected_contact_partner".tr);
        } else {
          errorToast(errorMessage ?? "invalid_credentials".tr);
        }
      } else {
        errorToast("invalid_credentials".tr);
      }
    } catch (e) {
      debugPrint("LOGIN ERROR: $e");
      errorToast("login_failed_try_again".tr);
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
