import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Full-width, stacked action buttons for the reason dialogs
/// ("Cancel this wash?" / "Can't do this booking?" / "Continue without
/// photos?").
///
/// `AlertDialog.actions` lays its children out in an `OverflowBar` that puts
/// them side by side and flush with the dialog edges, so a long label such as
/// "Send cancellation request" ended up stuck against the left/right border.
/// Stacking them full width keeps the same gap on both sides and matches the
/// bottom action bars used by the rest of the app.
class DialogActionButtons extends StatelessWidget {
  /// Label of the secondary (cancel) button.
  final String cancelText;

  /// Label of the primary button.
  final String confirmText;

  /// Called when the secondary button is tapped.
  final VoidCallback onCancel;

  /// Called when the primary button is tapped. `null` disables it.
  final VoidCallback? onConfirm;

  const DialogActionButtons({
    super.key,
    required this.cancelText,
    required this.confirmText,
    required this.onCancel,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 48,
            child: OutlinedButton(
              onPressed: onCancel,
              style: OutlinedButton.styleFrom(
                backgroundColor: Colors.white,
                side: const BorderSide(color: AppColors.borderLightGrayLight),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                cancelText,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 50,
            child: ElevatedButton(
              onPressed: onConfirm,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.secondaryLight,
                disabledBackgroundColor: AppColors.bgBtnDisableLight,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                confirmText,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
