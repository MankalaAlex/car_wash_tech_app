import 'dart:io';
import 'package:car_wash_technician/app/helpers/booking_time.dart';
import 'package:car_wash_technician/app/helpers/fullscreen_image_view.dart';
import 'package:car_wash_technician/app/helpers/fullscreen_video_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:car_wash_technician/app/controllers/washing_flow/car_status_controller.dart';
import 'package:car_wash_technician/app/custome_widgets/cancel_wash_dialog.dart';
import 'package:car_wash_technician/app/custome_widgets/dialog_action_buttons.dart';
import 'package:car_wash_technician/app/custome_widgets/washgate_loading_overlay.dart';
import 'package:car_wash_technician/app/routes/app_routes.dart';
import 'package:car_wash_technician/app/theme/app_theme.dart';

class CarStatusView extends GetView<CarStatusController> {
  const CarStatusView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => WashGateLoadingOverlay(
        visible: controller.isLoading.value,
        semanticsLabel: "car_inspection".tr,
        child: PopScope(
          canPop: false, // 🚫 Completely disable back navigation
          child: Scaffold(
            backgroundColor: Colors.white,

            appBar: AppBar(
              backgroundColor: Colors.white,
              elevation: 0,
              automaticallyImplyLeading: false,
              centerTitle: true,
              title: Text(
                "car_inspection".tr,
                style: const TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                ),
              ),
              actions: [
                // The wash cannot be done (customer refused, vehicle condition,
                // equipment, safety…): cancel it. The office reviews it and
                // decides about the customer's refund.
                IconButton(
                  tooltip: "cancel_wash_help".tr,
                  icon: const Icon(
                    Icons.help_outline_rounded,
                    color: AppColors.secondaryLight,
                  ),
                  onPressed: () => showCancelWashRequestDialog(
                    onSubmit: (reasonCode, notes) async {
                      final sent = await controller.requestCancellation(
                        reasonCode: reasonCode,
                        notes: notes,
                      );
                      if (sent) Get.offAllNamed(Routes.dashboard);
                    },
                  ),
                ),
              ],
            ),

            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // CUSTOMER + JOB DETAILS (contact / navigate)
                  _customerDetailsCard(),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppColors.bgBlackLight,
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "service_package".tr,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: Colors.black54,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                controller
                                        .booking.localizedServiceName.isNotEmpty
                                    ? controller.booking.localizedServiceName
                                    : "premium_interior_exterior".tr,
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "before_wash".tr,
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Obx(
                        () => Text(
                          "${controller.beforePhotos.length}/"
                          "${CarStatusController.maxImagesPerSection}",
                          style: const TextStyle(
                            color: Colors.black45,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Obx(
                    () => SizedBox(
                      height: 160,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          // Images
                          ...controller.beforePhotos.asMap().entries.map(
                                (e) => _photoBox(
                                  e.value,
                                  () => controller.removeBefore(e.key),
                                ),
                              ),

                          // Videos (BESIDE images)
                          ...controller.beforeVideos.map(
                            (file) => _videoBox(
                              file,
                              () => controller.beforeVideos.remove(file),
                            ),
                          ),

                          // Add button (max 3 photos)
                          if (controller.canAddBeforePhoto)
                            _addPhotoBox(
                              () => controller.showImageSourceSheet(
                                isBefore: true,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "after_wash".tr,
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Obx(
                        () => Text(
                          "${controller.afterPhotos.length}/"
                          "${CarStatusController.maxImagesPerSection}",
                          style: const TextStyle(
                            color: Colors.black45,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Obx(
                    () => SizedBox(
                      height: 160,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          // Images
                          ...controller.afterPhotos.asMap().entries.map(
                                (e) => _photoBox(
                                  e.value,
                                  () => controller.removeAfter(e.key),
                                ),
                              ),

                          // Videos
                          ...controller.afterVideos.map(
                            (file) => _videoBox(
                              file,
                              () => controller.afterVideos.remove(file),
                            ),
                          ),

                          // Add button (max 3 photos)
                          if (controller.canAddAfterPhoto)
                            _addPhotoBox(
                              () => controller.showImageSourceSheet(
                                isBefore: false,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 50),
                ],
              ),
            ),

            // Submit Button
            bottomNavigationBar: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Obx(() {
                  final hasPhotos = controller.beforePhotos.isNotEmpty &&
                      controller.afterPhotos.isNotEmpty;
                  final busy = controller.isLoading.value;
                  final canContinue = hasPhotos && !busy;

                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        height: 55,
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: canContinue
                              ? () => controller.continueToPayment()
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.secondaryLight,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: Text(
                            "continue".tr,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      // No photos? The wash can still be finished (camera broken,
                      // phone died, customer refused to be photographed). It is
                      // flagged for the office before continuing.
                      if (!hasPhotos && !busy) ...[
                        const SizedBox(height: 10),
                        SizedBox(
                          height: 55,
                          width: double.infinity,
                          child: OutlinedButton(
                            onPressed: () => _confirmContinueWithoutImages(),
                            style: OutlinedButton.styleFrom(
                              backgroundColor: Colors.white,
                              side: const BorderSide(
                                color: AppColors.secondaryLight,
                                width: 1.5,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: Text(
                              "continue_without_photos".tr,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w600,
                                color: AppColors.secondaryLight,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  );
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // No photos? The wash can still be finished (camera broken, phone died,
  // customer refused to be photographed). Ask once, keep the reason, then go on.
  Future<void> _confirmContinueWithoutImages() async {
    final reasonController = TextEditingController();

    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        titlePadding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
        contentPadding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
        actionsPadding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        title: Text(
          "continue_without_photos_title".tr,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "continue_without_photos_message".tr,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textLightGrayLight,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: reasonController,
                maxLines: 2,
                decoration: InputDecoration(
                  hintText: "continue_without_photos_reason_hint".tr,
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
            confirmText: "continue".tr,
            onCancel: () => Get.back(result: false),
            onConfirm: () => Get.back(result: true),
          ),
        ],
      ),
      barrierDismissible: false,
    );

    final reason = reasonController.text.trim();
    reasonController.dispose();

    if (confirmed != true) return;

    controller.continueWithoutImages(reason: reason);
  }

  // CUSTOMER + JOB DETAILS CARD
  // Customer name / phone (contact button), car name, booked date & time,
  // address and a Navigate button (same behaviour as Customer Location).
  Widget _customerDetailsCard() {
    final booking = controller.booking;

    final String phone = booking.customerPhone.trim();
    final String address = booking.displayAddress.trim();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Colors.grey, blurRadius: 6, offset: Offset(0, 5)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ---------------- CUSTOMER + CONTACT ----------------
          Row(
            children: [
              const Icon(Icons.person_outline, size: 30, color: Colors.black54),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      booking.customerName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      phone.isEmpty ? "no_phone_number".tr : phone,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: controller.callCustomer,
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.blue.withValues(alpha: 0.1),
                  ),
                  child: const Icon(Icons.call, color: Colors.blue),
                ),
              ),
            ],
          ),

          const Divider(height: 24),

          // ---------------- JOB DETAILS ----------------
          _detailRow(
            Icons.directions_car_filled_outlined,
            "vehicle".tr,
            booking.vehicle,
          ),
          _detailRow(
            Icons.local_car_wash_outlined,
            "service".tr,
            booking.localizedServiceName,
          ),
          _detailRow(
            Icons.calendar_today_outlined,
            "date".tr,
            BookingTime.date(booking.scheduledAt),
          ),
          _detailRow(
            Icons.access_time,
            "time".tr,
            BookingTime.time(booking.scheduledAt),
          ),
          _detailRow(
            Icons.location_on_outlined,
            "destination_address".tr,
            address.isEmpty ? "no_address".tr : address,
          ),

          const SizedBox(height: 12),

          // ---------------- NAVIGATE ----------------
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.navigation, color: Colors.white),
              onPressed: controller.openGoogleMapsNavigation,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.secondaryLight,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              label: Text(
                "navigate".tr,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // One label / value line inside the customer details card.
  Widget _detailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(icon, size: 16, color: Colors.black45),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: const TextStyle(fontSize: 13, color: Colors.black54),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 6,
            child: Text(
              value.isEmpty ? "--" : value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // PHOTO BOX (Filled)
  Widget _photoBox(File file, VoidCallback onDelete) {
    return GestureDetector(
      onTap: () {
        Get.to(() => FullscreenImageView(file: file));
      },
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        width: 150,
        height: 160,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          image: DecorationImage(image: FileImage(file), fit: BoxFit.cover),
        ),
        child: Align(
          alignment: Alignment.topRight,
          child: GestureDetector(
            onTap: onDelete,
            child: Container(
              margin: const EdgeInsets.all(6),
              padding: const EdgeInsets.all(5),
              decoration: const BoxDecoration(
                color: Colors.black54,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.close, size: 20, color: Colors.white),
            ),
          ),
        ),
      ),
    );
  }

  // VIDEO BOX (Preview)
  Widget _videoBox(File file, VoidCallback onDelete) {
    return GestureDetector(
      onTap: () {
        Get.to(() => FullscreenVideoView(file: file));
      },
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        width: 150,
        height: 160,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: Colors.black12,
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            const Icon(Icons.play_circle_fill, size: 50, color: Colors.black54),
            Positioned(
              top: 6,
              right: 6,
              child: GestureDetector(
                onTap: onDelete,
                child: const CircleAvatar(
                  radius: 12,
                  backgroundColor: Colors.black54,
                  child: Icon(Icons.close, size: 16, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ADD PHOTO BOX (Light theme)
  Widget _addPhotoBox(VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 150,
        height: 160,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.black26, width: 1.5),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.camera_alt, color: Colors.black45, size: 35),
              const SizedBox(height: 6),
              Text(
                "add_photo".tr,
                style: const TextStyle(color: Colors.black87),
              ),
              Text(
                "camera_or_gallery".tr,
                style: const TextStyle(color: Colors.black45, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
