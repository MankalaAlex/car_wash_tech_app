import 'package:car_wash_technician/app/helpers/booking_time.dart';
import 'package:car_wash_technician/app/helpers/fullscreen_video_history.dart';
import 'package:car_wash_technician/app/helpers/status_localization.dart';
import 'package:car_wash_technician/app/helpers/video_thumbnail.dart';
import 'package:car_wash_technician/app/models/bookings/history_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:car_wash_technician/app/config/constants.dart';
import 'package:car_wash_technician/app/controllers/dashboard/service_history_controller.dart';
import 'package:car_wash_technician/app/custome_widgets/saudi_riyal_price.dart';
import 'package:car_wash_technician/app/custome_widgets/skeleton_box.dart';
import 'package:car_wash_technician/app/custome_widgets/washgate_loading_overlay.dart';
import 'package:car_wash_technician/app/theme/app_theme.dart';

class ServiceHistoryView extends GetView<ServiceHistoryController> {
  const ServiceHistoryView({super.key});

  @override
  Widget build(BuildContext context) {
    final HistoryBookingModel booking = Get.arguments as HistoryBookingModel;

    return Obx(
      () => WashGateLoadingOverlay(
        visible: controller.isLoading.value,
        semanticsLabel: "booking_details".tr,
        child: Scaffold(
          backgroundColor: AppColors.bgLight,
          appBar: AppBar(
            backgroundColor: AppColors.bgLight,
            elevation: 0,
            centerTitle: true,
            title: Text(
              "booking_details".tr,
              //"Booking ${booking.bookingCode}",
              style: const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.w600,
              ),
            ),
            leading: const BackButton(color: Colors.black),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _jobStatus(booking.status),
                if ((booking.cancellationStatus ?? '').isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _cancellationCard(booking),
                ],
                const SizedBox(height: 16),
                _bookingInfoCard(booking),
                const SizedBox(height: 16),
                _customerCard(booking),
                const SizedBox(height: 16),
                _vehicleCard(booking),
                if (booking.displayAddress.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  _addressCard(booking),
                ],
                const SizedBox(height: 24),
                _imageSection(
                  "before_wash".tr,
                  booking.images
                      .where((e) => e.type == "BEFORE")
                      .map((e) => e.url)
                      .toList(),
                ),
                const SizedBox(height: 16),
                _videoSection(
                  "before_wash_videos".tr,
                  booking.videos
                      .where((e) => e.type == "BEFORE")
                      .map((e) => e.url)
                      .toList(),
                ),
                const SizedBox(height: 24),
                _imageSection(
                  "after_wash".tr,
                  booking.images
                      .where((e) => e.type == "AFTER")
                      .map((e) => e.url)
                      .toList(),
                ),
                const SizedBox(height: 16),
                _videoSection(
                  "after_wash_videos".tr,
                  booking.videos
                      .where((e) => e.type == "AFTER")
                      .map((e) => e.url)
                      .toList(),
                ),
                const SizedBox(height: 24),
                _serviceSummary(booking),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ================= JOB STATUS =================
  /// Cancellation request this technician raised (under review / approved /
  /// rejected). The refund itself is decided by the office, never automatically.
  Widget _cancellationCard(HistoryBookingModel booking) {
    final state = (booking.cancellationStatus ?? '').toUpperCase();
    final isRequested = state == 'REQUESTED';
    final isRejected = state == 'REJECTED';

    final Color color = isRequested
        ? Colors.orange
        : isRejected
        ? Colors.red
        : Colors.green;

    final IconData icon = isRequested
        ? Icons.hourglass_top_rounded
        : isRejected
        ? Icons.undo_rounded
        : Icons.cancel_rounded;

    final String title = isRequested
        ? "cancellation_under_review".tr
        : isRejected
        ? "cancellation_rejected_by_office".tr
        : "cancellation_approved_by_office".tr;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
          if (isRequested) ...[
            const SizedBox(height: 6),
            Text(
              "cancellation_under_review_hint".tr,
              style: const TextStyle(fontSize: 12, color: Colors.black87),
            ),
          ],
          if ((booking.cancellationReasonLabel ?? '').isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              "${booking.cancellationReasonLabel}"
              "${(booking.cancellationNotes ?? '').isNotEmpty ? ' — ${booking.cancellationNotes}' : ''}",
              style: const TextStyle(fontSize: 12, color: Colors.black54),
            ),
          ],
          if ((booking.cancellationReviewMessage ?? '').isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              "${'cancellation_review_message'.tr}: ${booking.cancellationReviewMessage}",
              style: const TextStyle(fontSize: 12, color: Colors.black87),
            ),
          ],
        ],
      ),
    );
  }

  Widget _jobStatus(String status) {
    final isCompleted = status.toUpperCase() == "COMPLETED";

    return Row(
      children: [
        Expanded(
          child: Text(
            "job_status".tr,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: isCompleted
                ? Colors.green.withValues(alpha: 0.15)
                : Colors.orange.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              Icon(
                isCompleted ? Icons.check_circle : Icons.access_time,
                color: isCompleted ? Colors.green : Colors.orange,
                size: 16,
              ),
              const SizedBox(width: 6),
              Text(
                localizedBookingStatus(status),
                style: TextStyle(
                  color: isCompleted ? Colors.green : Colors.orange,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ================= CUSTOMER =================
  Widget _customerCard(booking) {
    return _card(
      child: Row(
        children: [
          const CircleAvatar(
            radius: 26,
            backgroundColor: Colors.black12,
            child: Icon(Icons.person, size: 28, color: Colors.black54),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                booking.customerName,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                "customer".tr,
                style: const TextStyle(color: Colors.black45),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ================= VEHICLE =================
  Widget _vehicleCard(booking) {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "vehicle_detail".tr,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 10),
          Text(
            booking.vehicle,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(
            booking.localizedServiceName,
            style: const TextStyle(color: Colors.black54),
          ),
        ],
      ),
    );
  }

  // ================= BOOKING INFO (DATE / TIME / CODE / TECHNICIAN) =================
  Widget _bookingInfoCard(HistoryBookingModel booking) {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "booking_information".tr,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 12),
          _row("booking_code".tr, value: booking.bookingCode),
          _row("date".tr, value: BookingTime.date(booking.scheduledAt)),
          _row("time".tr, value: BookingTime.time(booking.scheduledAt)),
          _row(
            "technician".tr,
            value: booking.washerName.trim().isEmpty
                ? "--"
                : booking.washerName,
          ),
          _row("created_at".tr, value: BookingTime.dateTime(booking.createdAt)),
          _row("updated_at".tr, value: BookingTime.dateTime(booking.updatedAt)),
        ],
      ),
    );
  }

  // ================= SERVICE ADDRESS =================
  Widget _addressCard(HistoryBookingModel booking) {
    final house = (booking.houseNumber ?? '').trim();
    final landmark = (booking.landmark ?? '').trim();

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "destination_address".tr,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.location_on_outlined,
                size: 18,
                color: AppColors.secondaryLight,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  booking.displayAddress,
                  style: const TextStyle(fontSize: 14, height: 1.35),
                ),
              ),
            ],
          ),
          if (house.isNotEmpty) _row("house_no".tr, value: house),
          if (landmark.isNotEmpty) _row("landmark".tr, value: landmark),
        ],
      ),
    );
  }

  // ================= IMAGES =================
  Widget _imageSection(String title, List<String> images) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 160,
          child: images.isEmpty
              ? Center(child: Text("no_images_available".tr))
              : ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: images.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (_, i) {
                    final imagePath = images[i];
                    final fullUrl = _mediaUrl(imagePath);

                    return GestureDetector(
                      onTap: () {
                        Get.to(
                          () => FullscreenMediaViewer(
                            url: fullUrl,
                            isVideo: false,
                          ),
                        );
                      },
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: SizedBox(
                          width: 260,
                          child: Image.network(
                            fullUrl,
                            fit: BoxFit.cover,
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;

                              return const SkeletonBox(
                                width: 260,
                                height: 160,
                                radius: 16,
                              );
                            },
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: Colors.grey.shade200,
                                alignment: Alignment.center,
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(
                                      Icons.broken_image,
                                      size: 40,
                                      color: Colors.grey,
                                    ),
                                    const SizedBox(height: 8),
                                    Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Text(
                                        "${'failed_to_load'.tr}\n$imagePath",
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          fontSize: 10,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  // ================= VIDEOS =================
  Widget _videoSection(String title, List<String> videos) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 160,
          child: videos.isEmpty
              ? Center(child: Text("no_videos_available".tr))
              : ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: videos.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (_, i) {
                    final videoPath = videos[i];

                    final String fullUrl = _mediaUrl(videoPath, isVideo: true);

                    return VideoThumbnail(
                      videoUrl: fullUrl,
                      onTap: () {
                        Get.to(
                          () => FullscreenMediaViewer(
                            url: fullUrl,
                            isVideo: true,
                          ),
                        );
                      },
                    );
                  },
                ),
        ),
      ],
    );
  }

  // ================= SUMMARY =================
  Widget _serviceSummary(booking) {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "service_summary".tr,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 12),
          _row("service".tr, value: booking.localizedServiceName),
          _row(
            "amount".tr,
            valueWidget: SaudiRiyalPrice(
              booking.amount,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          _row("status".tr, value: localizedBookingStatus(booking.status)),
          _row("customer".tr, value: booking.customerName),
          _row(
            "phone_number".tr,
            value: booking.customerPhone.trim().isEmpty
                ? "--"
                : booking.customerPhone,
          ),
          _row("vehicle".tr, value: booking.vehicle),
        ],
      ),
    );
  }

  // ================= HELPERS =================
  /// Absolute URL for a media path returned by the API.
  ///
  /// The API stores paths like `/uploads/bookings/image-123.jpg`; those files
  /// live on the **same** host as the API ([Constants.imageBaseUrl] is derived
  /// from `API_BASE_URL`). Already-absolute URLs are returned untouched.
  String _mediaUrl(String rawPath, {bool isVideo = false}) {
    final String path = rawPath.trim();
    if (path.startsWith("http://") || path.startsWith("https://")) return path;

    String cleanPath = path.replaceAll("\\", "/");
    if (!cleanPath.startsWith("/")) cleanPath = "/$cleanPath";

    if (!isVideo) return "${Constants.imageBaseUrl}$cleanPath";

    // Videos are streamed through the API instead of being served directly.
    final fileName = cleanPath.split('/').last;
    return "${Constants.imageBaseUrl}/api/employee/bookings/stream/$fileName";
  }

  Widget _row(String title, {String? value, Widget? valueWidget}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Text("$title:", style: const TextStyle(color: Colors.black54)),
          const Spacer(),
          valueWidget ??
              Text(
                value ?? '',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
        ],
      ),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}
