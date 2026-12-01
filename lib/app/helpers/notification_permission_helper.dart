import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../services/notification_service.dart';
import '../theme/app_theme.dart';

/// Guards against two prompts stacking up (home screen start + app resume).
bool _isPrompting = false;

/// Makes sure the technician sees (and can act on) the notification permission.
///
/// The permission is asked here - on the home screen, after login - and **not**
/// on the language selection / login screens where it used to appear.
///
/// It is asked again on every app start until it is granted:
///  * `canAsk`   -> the OS prompt is shown, again and again while it is denied,
///  * `blocked`  -> the OS refuses to prompt any more, so an in-app dialog
///                  explains it and offers to open the system settings.
///
/// [showSettingsDialog] = false is used on app *resume*: the OS prompt is still
/// requested when possible, but the technician is not nagged with a dialog every
/// time he switches back to the app.
Future<void> ensureNotificationPermission({
  bool showSettingsDialog = true,
}) async {
  if (_isPrompting) return;
  _isPrompting = true;

  try {
    final service = Get.isRegistered<NotificationService>()
        ? NotificationService.to
        : await NotificationService.ensureStarted();

    var status = await service.permissionStatus();

    // Already allowed: just make sure the backend knows this device.
    if (status == NotificationPermissionStatus.granted) {
      await service.registerTokenForCurrentEmployee(force: false);
      return;
    }

    if (status == NotificationPermissionStatus.canAsk) {
      status = await service.requestPermission();

      if (status == NotificationPermissionStatus.granted) {
        // The token may have been obtained before the permission existed,
        // so push it again now that notifications actually reach the device.
        await service.registerTokenForCurrentEmployee(force: true);
        return;
      }
    }

    if (!showSettingsDialog) return;

    // Denied and the OS will not show its prompt again: send him to settings.
    final openSettings = await _showBlockedDialog();

    if (openSettings == true) {
      await service.openSystemSettings();
    }
  } catch (e) {
    debugPrint('[FCM] permission prompt failed: $e');
  } finally {
    _isPrompting = false;
  }
}

/// Explains that notifications are off and offers to open the app settings.
/// Returns true when the technician chose "Open settings".
Future<bool?> _showBlockedDialog() {
  if (Get.isDialogOpen == true) return Future.value(null);

  return Get.dialog<bool>(
    AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.0)),
      backgroundColor: AppColors.bgLight,
      icon: const Icon(
        Icons.notifications_off_rounded,
        size: 40,
        color: AppColors.blue,
      ),
      title: Text(
        'notification_permission_blocked_title'.tr,
        textAlign: TextAlign.center,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
      ),
      content: Text(
        'notification_permission_blocked_body'.tr,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 16),
      ),
      actions: <Widget>[
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.borderLightGrayLight),
            borderRadius: BorderRadius.circular(15),
          ),
          child: TextButton(
            onPressed: () => Get.back(result: false),
            child: Text(
              'not_now'.tr,
              style: const TextStyle(
                color: AppColors.textLightGrayLight,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: AppColors.blue,
            borderRadius: BorderRadius.circular(8),
          ),
          child: TextButton(
            onPressed: () => Get.back(result: true),
            child: Text(
              'open_settings'.tr,
              style: const TextStyle(
                color: AppColors.textWhiteLight,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    ),
    barrierDismissible: true,
  );
}
