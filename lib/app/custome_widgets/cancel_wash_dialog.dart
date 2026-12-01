import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:car_wash_technician/app/controllers/dashboard/dashboard_controller.dart';
import 'package:car_wash_technician/app/custome_widgets/dialog_action_buttons.dart';
import 'package:car_wash_technician/app/theme/app_theme.dart';

/// "Cancel this wash?" dialog — used from the home card AND from the location /
/// working screens.
///
/// This is a REQUEST, not a release: the booking goes to the office
/// ("Cancellation Requests" in the admin portal), disappears from the
/// technician's lists so he can take other jobs, and only the office decides
/// whether the customer is refunded. If they reject it the booking comes back
/// to him with "please continue the wash".
///
/// [onSubmit] performs the actual API call with the selected reason code.
Future<bool> showCancelWashRequestDialog({
  required Future<void> Function(String reasonCode, String notes) onSubmit,
}) async {
  const reasons = DashboardController.cancelWashReasons;
  String selectedCode = reasons.first['code']!;
  final noteController = TextEditingController();

  final confirmed = await Get.dialog<bool>(
    StatefulBuilder(
      builder: (context, setDialogState) {
        final needsNote = selectedCode == 'OTHER';
        final noteMissing = needsNote && noteController.text.trim().isEmpty;

        return AlertDialog(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          // Same gap on the left and on the right for title, content and
          // buttons (the default actions row was flush with the edges).
          titlePadding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
          contentPadding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
          actionsPadding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          title: Text(
            "cancel_wash_title".tr,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "cancel_wash_message".tr,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textLightGrayLight,
                  ),
                ),
                const SizedBox(height: 8),
                ...reasons.map((reason) {
                  final code = reason['code']!;
                  final selected = selectedCode == code;

                  return InkWell(
                    onTap: () => setDialogState(() => selectedCode = code),
                    borderRadius: BorderRadius.circular(10),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 8,
                        horizontal: 4,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            selected
                                ? Icons.radio_button_checked
                                : Icons.radio_button_off,
                            size: 20,
                            color: selected
                                ? AppColors.secondaryLight
                                : Colors.black38,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              reason['key']!.tr,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: selected
                                    ? FontWeight.w600
                                    : FontWeight.normal,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 8),
                TextField(
                  controller: noteController,
                  maxLines: 2,
                  onChanged: (_) => setDialogState(() {}),
                  decoration: InputDecoration(
                    hintText: "cancel_wash_note_hint".tr,
                    errorText: needsNote && noteController.text.isEmpty
                        ? "cancel_wash_note_required".tr
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            DialogActionButtons(
              cancelText: "cancel".tr,
              confirmText: "cancel_wash_confirm".tr,
              onCancel: () => Get.back(result: false),
              onConfirm: noteMissing ? null : () => Get.back(result: true),
            ),
          ],
        );
      },
    ),
    barrierDismissible: false,
  );

  if (confirmed != true) {
    noteController.dispose();
    return false;
  }

  await onSubmit(selectedCode, noteController.text.trim());
  noteController.dispose();
  return true;
}
