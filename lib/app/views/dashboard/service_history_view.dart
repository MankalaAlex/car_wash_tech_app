import 'package:car_wash_technician/app/helpers/fullscreen_video_history.dart';
import 'package:car_wash_technician/app/helpers/video_thumbnail.dart';
import 'package:car_wash_technician/app/models/bookings/history_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:car_wash_technician/app/config/constants.dart';
import 'package:car_wash_technician/app/controllers/dashboard/service_history_controller.dart';
import 'package:car_wash_technician/app/custome_widgets/skeleton_box.dart';
import 'package:car_wash_technician/app/theme/app_theme.dart';

class ServiceHistoryView extends GetView<ServiceHistoryController> {
  const ServiceHistoryView({super.key});

  @override
  Widget build(BuildContext context) {
    final HistoryBookingModel booking = Get.arguments as HistoryBookingModel;

    return Scaffold(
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
            const SizedBox(height: 20),
            _customerCard(booking),
            const SizedBox(height: 20),
            _vehicleCard(booking),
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
    );
  }

  // ================= JOB STATUS =================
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
                status,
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
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            booking.vehicle,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            booking.serviceName,
            style: const TextStyle(color: Colors.black54),
          ),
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
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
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
                    // Clean the path - remove backslashes and ensure it starts with /
                    String cleanPath = imagePath.replaceAll("\\", "/");

// Ensure leading slash
                    if (!cleanPath.startsWith("/")) {
                      cleanPath = "/$cleanPath";
                    }

                    final fullUrl = "${Constants.imageBaseUrl}$cleanPath";

                    // Debug logging
                    print("Image URL: $fullUrl");

                    return GestureDetector(
                      onTap: () {
                        Get.to(() => FullscreenMediaViewer(
                              url: fullUrl,
                              isVideo: false,
                            ));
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
                              print("Image load error for $fullUrl: $error");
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
                                        "Failed to load\n$cleanPath",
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
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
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

                    String cleanPath = videoPath.replaceAll("\\", "/");

                    if (!cleanPath.startsWith("/")) {
                      cleanPath = "/$cleanPath";
                    }

                    final fileName = cleanPath.split('/').last;

                    final fullUrl =
                        "${Constants.imageBaseUrl}/api/employee/bookings/stream/$fileName";

                    print("TECH VIDEO URL: $fullUrl");

                    return VideoThumbnail(
                      videoUrl: fullUrl,
                      onTap: () {
                        Get.to(() => FullscreenMediaViewer(
                              url: fullUrl,
                              isVideo: true,
                            ));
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
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 12),
          _row("service".tr, booking.serviceName),
          _row("amount".tr, "₹ ${booking.amount}"),
          _row("status".tr, booking.status),
        ],
      ),
    );
  }

  // ================= HELPERS =================
  Widget _row(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Text(
            "$title:",
            style: const TextStyle(color: Colors.black54),
          ),
          const Spacer(),
          Text(
            value,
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
