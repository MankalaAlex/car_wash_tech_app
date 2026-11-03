import 'package:flutter/material.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:get/get_utils/get_utils.dart';

import '../theme/app_theme.dart';

class CustomConfirmationDialog extends StatelessWidget {
  final String? header;
  final String body;
  final String? yesText;
  final String? noText;
  final bool? isCancel;

  final VoidCallback onYes;
  final VoidCallback? onNo;

  const CustomConfirmationDialog({
    super.key,
    this.header,
    required this.body,
    required this.onYes,
    this.onNo,
    this.noText,
    this.yesText,
    this.isCancel = true,
  });

  @override
  Widget build(BuildContext context) {
    final String dialogTitle = header ?? "confirmation".tr;
    final String negativeText = noText ?? "cancel".tr;
    final String positiveText = yesText ?? "continue".tr;

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.0)),
      backgroundColor: AppColors.bgLight,
      title: Text(
        dialogTitle,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
      ),
      content: Text(body, style: const TextStyle(fontSize: 16)),
      actions: <Widget>[
        Visibility(
          visible: isCancel ?? true,
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.errorLight),
              borderRadius: BorderRadius.circular(15),
            ),
            child: TextButton(
              onPressed: onNo ?? Get.back,
              child: Text(
                negativeText,
                style: const TextStyle(
                  color: AppColors.errorLight,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: AppColors.errorLight,
            borderRadius: BorderRadius.circular(8),
          ),
          child: TextButton(
            onPressed: onYes,
            child: Text(
              positiveText,
              style: const TextStyle(
                color: AppColors.textWhiteLight,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
