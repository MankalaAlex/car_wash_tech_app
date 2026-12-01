import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import 'package:car_wash_technician/app/helpers/contact_launcher.dart';
import 'package:car_wash_technician/app/helpers/flutter_toast.dart';
import 'package:car_wash_technician/app/helpers/inspection_media_store.dart';
import 'package:car_wash_technician/app/helpers/shared_preferences.dart';
import 'package:car_wash_technician/app/models/technician_model/booking_model.dart';
import 'package:car_wash_technician/app/repositories/bookings/bookings_repository.dart';
import 'package:car_wash_technician/app/repositories/bookings/booking_Image_repository.dart';
import 'package:car_wash_technician/app/routes/app_routes.dart';

class CarStatusController extends GetxController {
  final ImagePicker picker = ImagePicker();

  final BookingsRepository bookingsRepo = BookingsRepository();
  final BookingImageRepository imageRepo = BookingImageRepository();

  /// Maximum number of photos allowed per section (before / after).
  static const int maxImagesPerSection = 3;

  static const String _typeBefore = 'BEFORE';
  static const String _typeAfter = 'AFTER';

  late BookingModel booking;

  final beforePhotos = <File>[].obs;
  final afterPhotos = <File>[].obs;
  final beforeVideos = <File>[].obs;
  final afterVideos = <File>[].obs;

  final isLoading = false.obs;
  final isRestoring = false.obs;

  /// Asks the office to CANCEL this wash (ARRIVED / IN_PROGRESS).
  ///
  /// The booking is cancelled permanently (nothing to continue afterwards) and
  /// only the office decides about the customer's refund.
  Future<bool> requestCancellation({
    required String reasonCode,
    String? notes,
  }) async {
    try {
      isLoading(true);

      final empId = await SharedPrefsHelper.getString("employeeId");

      await bookingsRepo.postCancelRequestBooking({
        "booking_id": booking.id,
        "employee_id": empId,
        "reason_code": reasonCode,
        if (notes != null && notes.trim().isNotEmpty) "notes": notes.trim(),
      });

      successToast("cancel_wash_success".tr);
      return true;
    } catch (e) {
      errorToast("failed_to_cancel_wash".tr);
      return false;
    } finally {
      isLoading(false);
    }
  }

  /// Continues to the payment screen WITHOUT uploading photos.
  ///
  /// The photos are the normal rule, but the technician may not be able to take
  /// them (camera broken, phone died, customer refused). The completion is
  /// flagged so the office can see the wash was closed "blind".
  void continueWithoutImages({String? reason}) {
    Get.toNamed(
      Routes.paymentScreen,
      arguments: {
        'booking': booking,
        'skip_images': true,
        'skip_images_reason': reason ?? '',
      },
    );
  }

  bool get canAddBeforePhoto => beforePhotos.length < maxImagesPerSection;
  bool get canAddAfterPhoto => afterPhotos.length < maxImagesPerSection;

  @override
  void onInit() {
    booking = Get.arguments as BookingModel;
    super.onInit();
    _restoreSavedPhotos();
  }

  // ================= CUSTOMER CONTACT =================

  /// Opens the dialer with the customer number (Task Details behaviour).
  Future<void> callCustomer() => launchPhoneDialer(booking.customerPhone);

  /// Opens Google Maps driving navigation to the customer address
  /// (Customer Location screen behaviour).
  Future<void> openGoogleMapsNavigation() => launchGoogleMapsNavigation(
    latitude: booking.latitude,
    longitude: booking.longitude,
  );

  // ================= DRAFT PERSISTENCE =================

  /// Reloads photos that were picked in a previous app session.
  Future<void> _restoreSavedPhotos() async {
    isRestoring(true);
    try {
      final savedBefore = await InspectionMediaStore.load(
        bookingId: booking.id,
        type: _typeBefore,
      );
      final savedAfter = await InspectionMediaStore.load(
        bookingId: booking.id,
        type: _typeAfter,
      );

      if (savedBefore.isNotEmpty) {
        beforePhotos.assignAll(savedBefore.take(maxImagesPerSection));
      }
      if (savedAfter.isNotEmpty) {
        afterPhotos.assignAll(savedAfter.take(maxImagesPerSection));
      }
    } catch (_) {
      // Never block the screen if restoring fails.
    } finally {
      isRestoring(false);
    }
  }

  Future<void> _persistPhotos({required bool isBefore}) async {
    final files = isBefore ? beforePhotos : afterPhotos;
    await InspectionMediaStore.savePaths(
      bookingId: booking.id,
      type: isBefore ? _typeBefore : _typeAfter,
      paths: files.map((f) => f.path).toList(),
    );
  }

  // ================= IMAGE PICK =================

  Future<void> _pickImage({
    required ImageSource source,
    required bool isBefore,
  }) async {
    final photos = isBefore ? beforePhotos : afterPhotos;

    if (photos.length >= maxImagesPerSection) {
      errorToast("maximum_3_photos_allowed".tr);
      return;
    }

    final XFile? image = await picker.pickImage(
      source: source,
      imageQuality: 80,
    );

    if (image == null) return;

    try {
      // Copy into permanent app storage so the photo survives an app restart
      // (picker files live in a cache folder the OS may clear).
      final stored = await InspectionMediaStore.persist(
        File(image.path),
        bookingId: booking.id,
        type: isBefore ? _typeBefore : _typeAfter,
      );

      // Re-check after the async gap (double tap / fast picks).
      if (photos.length >= maxImagesPerSection) {
        await InspectionMediaStore.removeFile(stored);
        errorToast("maximum_3_photos_allowed".tr);
        return;
      }

      photos.add(stored);

      // Auto-save: no "Save" button needed, the draft is written immediately.
      await _persistPhotos(isBefore: isBefore);
    } catch (e) {
      errorToast("something_went_wrong".tr);
    }
  }

  void showImageSourceSheet({required bool isBefore}) {
    Get.bottomSheet(
      SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: Text("camera".tr),
                onTap: () {
                  Get.back();
                  _pickImage(source: ImageSource.camera, isBefore: isBefore);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: Text("gallery".tr),
                onTap: () {
                  Get.back();
                  _pickImage(source: ImageSource.gallery, isBefore: isBefore);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void removeBefore(int index) {
    final file = beforePhotos.removeAt(index);
    InspectionMediaStore.removeFile(file);
    _persistPhotos(isBefore: true);
  }

  void removeAfter(int index) {
    final file = afterPhotos.removeAt(index);
    InspectionMediaStore.removeFile(file);
    _persistPhotos(isBefore: false);
  }

  // ================= UPLOAD HELPERS =================

  Future<bool> uploadBeforeImages() async {
    if (beforePhotos.isEmpty) return true;

    final empId = await SharedPrefsHelper.getString("employeeId");

    try {
      await imageRepo.uploadMedia(
        bookingId: booking.id,
        employeeId: empId,
        imageType: "BEFORE",
        videoType: "BEFORE", // ✅ THIS IS REQUIRED
        images: beforePhotos,
        videos: beforeVideos,
      );

      return true;
    } catch (e) {
      debugPrint("uploadBeforeImages failed: $e");
      errorToast("failed_to_upload_before_images".tr);
      return false;
    }
  }

  Future<bool> uploadAfterImages() async {
    if (afterPhotos.isEmpty) return true;

    final empId = await SharedPrefsHelper.getString("employeeId");

    try {
      await imageRepo.uploadMedia(
        bookingId: booking.id,
        employeeId: empId,
        imageType: "AFTER",
        videoType: "AFTER", // ✅ THIS IS REQUIRED
        images: afterPhotos,
        videos: afterVideos,
      );

      return true;
    } catch (e) {
      debugPrint("uploadAfterImages failed: $e");
      errorToast("failed_to_upload_after_images".tr);
      return false;
    }
  }

  // ================= CONTINUE TO PAYMENT (UPLOAD IMAGES ONLY) =================
  /// This method is called from the Continue button on Car Inspection screen.
  /// It ONLY uploads the before and after images, then navigates to Payment screen.
  /// The booking completion happens from the Payment screen, NOT here.
  Future<void> continueToPayment() async {
    if (isLoading.value) return;

    isLoading(true);

    try {
      if (beforePhotos.isEmpty || afterPhotos.isEmpty) {
        errorToast("please_upload_before_after_images".tr);
        return;
      }

      final beforeOk = await uploadBeforeImages();
      if (!beforeOk) {
        errorToast("failed_to_upload_before_images".tr);
        return;
      }

      final afterOk = await uploadAfterImages();
      if (!afterOk) {
        errorToast("failed_to_upload_after_images".tr);
        return;
      }

      successToast("images_uploaded_successfully".tr);

      // Draft was uploaded – remove the local copies so they don't pile up.
      await InspectionMediaStore.clear(
        bookingId: booking.id,
        type: _typeBefore,
      );
      await InspectionMediaStore.clear(bookingId: booking.id, type: _typeAfter);

      Get.toNamed(Routes.paymentScreen, arguments: booking);
    } catch (e) {
      errorToast("something_went_wrong".tr);
    } finally {
      // ✅ THIS ALWAYS RUNS
      isLoading(false);
    }
  }
}
