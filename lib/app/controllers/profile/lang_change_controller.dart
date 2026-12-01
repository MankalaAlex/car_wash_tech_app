import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../helpers/shared_preferences.dart';
import '../../services/notification_language.dart';

class LangChangeController extends GetxController {
  RxString selectedValue = "en".obs;

  @override
  void onInit() async {
    String? languageCode = await SharedPrefsHelper.getString(
      SharedPrefsHelper.languageCode,
    );

    if (languageCode.isNotEmpty) {
      selectedValue.value = languageCode;
    }

    super.onInit();
  }

  void applyLanguageChange() async {
    if (selectedValue.value.isEmpty) return;

    if (selectedValue.value == 'en') {
      await SharedPrefsHelper.setString(SharedPrefsHelper.languageCode, 'en');
      await SharedPrefsHelper.setString(SharedPrefsHelper.countryCode, 'US');
      Get.updateLocale(const Locale('en', 'US'));
    } else if (selectedValue.value == 'ar') {
      await SharedPrefsHelper.setString(SharedPrefsHelper.languageCode, 'ar');
      await SharedPrefsHelper.setString(SharedPrefsHelper.countryCode, 'SA');
      Get.updateLocale(const Locale('ar', 'SA'));
    }

    // Push notifications are drawn by the phone from what the BACKEND sent, so
    // the new language has to reach the server immediately — otherwise the next
    // notification would still arrive in the old language.
    // Never throws; the value is already saved on the device.
    await syncNotificationLanguage();

    Get.back();
  }
}
