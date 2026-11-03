import 'package:car_wash_technician/app/custome_widgets/skeleton_box.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:car_wash_technician/app/custome_widgets/custome_confirmation_dialog.dart';
import 'package:car_wash_technician/app/helpers/booking_time.dart';
import 'package:car_wash_technician/app/helpers/distance_helper.dart';
import 'package:car_wash_technician/app/helpers/status_localization.dart';
import 'package:car_wash_technician/app/models/technician_model/booking_model.dart';
import 'package:car_wash_technician/app/routes/app_routes.dart';
import 'package:car_wash_technician/app/theme/app_theme.dart';
import '../../controllers/dashboard/dashboard_controller.dart';

class Page1View extends GetView<DashboardController> {
  const Page1View({super.key});

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: AppColors.bgLight,
      appBar: AppBar(
        backgroundColor: AppColors.bgLight,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            const CircleAvatar(
              radius: 22,
              backgroundImage: AssetImage("assets/car_tech/profile_avatar.png"),
            ),
            const SizedBox(width: 12),

            // Name + Greeting
            Obx(
              () => Text(
                controller.employeeName.value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ),
          ],
        ),
        // actions: [
        //   Padding(
        //     padding: const EdgeInsets.only(right: 12.0),
        //     child: IconButton(
        //       onPressed: () {
        //         Get.toNamed(Routes.notifications);
        //       },
        //       icon: const Icon(
        //         Icons.notifications_none,
        //         color: Colors.black,
        //         size: 28,
        //       ),
        //     ),
        //   ),
        // ],
      ),

      // ============================
      // BODY CONTENT with Pull-to-Refresh
      // ============================
      body: RefreshIndicator(
        onRefresh: controller.refreshAll,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // -------------------------------
              // SUMMARY CARD SECTION
              // -------------------------------
              Obx(
                () => Container(
                  width: screenWidth,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.grey,
                        blurRadius: 6,
                        offset: Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "todays_summary".tr,
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 15),
                      Row(
                        children: [
                          _summaryBox(
                            title: "total_jobs".tr,
                            value: controller.todaysTotalJobs.value.toString(),
                          ),
                          const SizedBox(width: 12),
                          _summaryBox(
                            title: "earnings".tr,
                            value: "₹${controller.todaysEarnings.value}",
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          _summaryBox(
                            title: "pending".tr,
                            value: controller.todaysPending.value.toString(),
                          ),
                          const SizedBox(width: 12),
                          _summaryBox(
                            title: "completed".tr,
                            value: controller.todaysCompleted.value.toString(),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),
              // Continue Work Card (if active booking exists)
              Obx(() {
                final active = controller.activeBooking.value;

                if (active == null) return const SizedBox.shrink();

                return Column(
                  children: [
                    _continueWorkCard(active),
                    const SizedBox(height: 20),
                  ],
                );
              }),

              Text(
                "todays_tasks".tr,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 15),
              Obx(() {
                final activeBookingId = controller.activeBooking.value?.id;

                final visibleTasks = controller.todaysTasks
                    .where((task) => task.id != activeBookingId)
                    .toList();

                if (visibleTasks.isEmpty) {
                  return Center(
                    child: Column(
                      children: [
                        Image.asset(
                          "assets/no_data/no_tasks.png",
                          height: 300,
                          width: 300,
                        ),
                        Text(
                          "no_tasks_available".tr,
                          style: const TextStyle(
                            fontSize: 20,
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return Column(
                  children: visibleTasks.map((task) {
                    return _todayTaskCard(task);
                  }).toList(),
                );
              }),

              const SizedBox(height: 20),
              Text(
                "pending_tasks".tr,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),

              const SizedBox(height: 15),

              Obx(() {
                if (controller.isLoading.value) {
                  return _pendingBookingsSkeleton();
                }

                if (controller.pendingBookings.isEmpty) {
                  return Center(
                    child: Column(
                      children: [
                        Image.asset(
                          "assets/no_data/no_pending_tasks.jpg",
                          height: 300,
                          width: 300,
                        ),
                        Text(
                          "no_pending_tasks_available".tr,
                          style: const TextStyle(
                            fontSize: 20,
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return Column(
                  children: controller.pendingBookings.map((booking) {
                    return _pendingBookingCard(controller, booking);
                  }).toList(),
                );
              }),
              // Obx(() {
              //   if (controller.isLoading.value) {
              //     return const Center(child: CircularProgressIndicator());
              //   }

              //   if (controller.pendingBookings.isEmpty) {
              //     return Center(
              //       child: Column(
              //         children: [
              //           Image.asset(
              //             "assets/no_data/no_pending_tasks.jpg",
              //             height: 300,
              //             width: 300,
              //           ),
              //           Text("no_pending_tasks_available".tr,
              //               style: const TextStyle(
              //                   fontSize: 20,
              //                   color: Colors.black,
              //                   fontWeight: FontWeight.bold)),
              //         ],
              //       ),
              //     );
              //   }

              //   return Column(
              //     children: controller.pendingBookings.map((booking) {
              //       return _pendingBookingCard(controller, booking);
              //     }).toList(),
              //   );
              // }),
            ],
          ),
        ),
      ),
    );
  }

  Widget _continueWorkCard(BookingModel booking) {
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
          Text(
            "resume_work".tr,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),

          // Customer / Vehicle / Service / Status
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "${'customer'.tr}: ${booking.customerName}",
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "${'vehicle'.tr}: ${booking.vehicle}",
                      style: const TextStyle(color: Colors.black87),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "${'service'.tr}: ${booking.localizedServiceName}",
                      style: const TextStyle(color: Colors.black87),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.successLight,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        localizedBookingStatus(booking.status),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                width: 120,
                child: ElevatedButton(
                  onPressed: () => controller.continueWork(booking),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.secondaryLight,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    "resume".tr,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _pendingBookingsSkeleton() {
    return Column(
      children: List.generate(
        3,
        (index) => Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [
              BoxShadow(
                color: Colors.grey,
                blurRadius: 6,
                offset: Offset(0, 5),
              ),
            ],
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SkeletonBox(width: 150, height: 18, radius: 6),
              SizedBox(height: 12),
              SkeletonBox(width: 200, height: 15, radius: 6),
              SizedBox(height: 12),
              SkeletonBox(width: 120, height: 15, radius: 6),
              SizedBox(height: 12),
              Row(
                children: [
                  SkeletonBox(width: 16, height: 16, radius: 4),
                  SizedBox(width: 5),
                  SkeletonBox(width: 70, height: 15, radius: 6),
                  SizedBox(width: 15),
                  SkeletonBox(width: 16, height: 16, radius: 4),
                  SizedBox(width: 5),
                  SkeletonBox(width: 100, height: 15, radius: 6),
                ],
              ),
              SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: SkeletonBox(
                      width: double.infinity,
                      height: 45,
                      radius: 12,
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: SkeletonBox(
                      width: double.infinity,
                      height: 45,
                      radius: 12,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // SUMMARY BOX (with bgLight color + shadow)
  // ------------------------------------------------------------
  Widget _summaryBox({required String title, required String value}) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.primaryLight,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.white.withValues(alpha: 0.25),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(color: Colors.black54, fontSize: 12),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                color: Colors.black,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _todayTaskCard(BookingModel booking) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(color: Colors.grey, blurRadius: 6, offset: Offset(0, 5)),
        ],
      ),
      child: Column(
        children: [
          // STATUS BADGE
          Align(
            alignment: Alignment.topLeft,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.successLight,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                localizedBookingStatus(booking.status),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),

          const SizedBox(height: 10),

          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      booking.customerName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      booking.localizedServiceName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      booking.vehicle,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      BookingTime.time(booking.scheduledAt),
                      style: const TextStyle(fontSize: 14, color: Colors.red),
                    ),
                  ],
                ),
              ),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  "assets/car_tech/profile_avatar.png",
                  width: 80,
                  height: 80,
                  fit: BoxFit.cover,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // START WORK BUTTON
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Get.toNamed(
                  Routes.custLocation,
                  arguments: booking, // type = BookingModel
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.secondaryLight,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                "start_work".tr,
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

  Widget _pendingBookingCard(
    DashboardController controller,
    BookingModel booking,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
          Text(
            booking.customerName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            booking.localizedServiceName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.black54),
          ),
          const SizedBox(height: 8),
          Text(
            BookingTime.date(booking.scheduledAt),
            style: const TextStyle(color: Colors.black54),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.access_time, size: 16, color: Colors.grey),
              const SizedBox(width: 5),
              Text(BookingTime.time(booking.scheduledAt)),
              const SizedBox(width: 15),
              const Icon(Icons.directions_car, size: 16, color: Colors.grey),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  booking.vehicle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          if (booking.displayAddress.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.location_on_outlined,
                    size: 16, color: Colors.grey),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    booking.displayAddress,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.black54),
                  ),
                ),
              ],
            ),
          ],
          // DISTANCE FROM TECHNICIAN
          // Has its own loading state: while the position is being resolved
          // only this row is a skeleton, the rest of the card is already loaded.
          Obx(() {
            final distance = controller.distanceOf(booking);

            if (distance != null) {
              return Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(
                  children: [
                    const Icon(
                      Icons.near_me_outlined,
                      size: 16,
                      color: Colors.grey,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      "distance_away".trParams(
                        {"distance": formatDistance(distance)},
                      ),
                      style: const TextStyle(color: Colors.black54),
                    ),
                  ],
                ),
              );
            }

            // Still resolving the technician position -> skeleton for this row
            if (controller.isDistanceLoading.value) {
              return const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Row(
                  children: [
                    SkeletonBox(width: 16, height: 16, radius: 4),
                    SizedBox(width: 5),
                    SkeletonBox(width: 90, height: 15, radius: 6),
                  ],
                ),
              );
            }

            // Location unavailable / failed -> hide the row completely
            return const SizedBox.shrink();
          }),
          const SizedBox(height: 15),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.red),
                  ),
                  onPressed: () {
                    Get.dialog(
                      CustomConfirmationDialog(
                        header: "reject_booking".tr,
                        body: "are_you_sure_you_want_to_reject_this_booking".tr,
                        yesText: "yes_reject".tr,
                        noText: "no".tr,
                        onYes: () async {
                          Get.back(); // close dialog first
                          await controller.rejectBooking(booking);
                        },
                        onNo: () {
                          Get.back(); // close dialog
                        },
                      ),
                      barrierDismissible: false, // user must choose Yes/No
                    );
                  },
                  child: Text(
                    "reject".tr,
                    style: const TextStyle(color: AppColors.errorLight),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    Get.dialog(
                      CustomConfirmationDialog(
                        header: "accept_booking".tr,
                        body: "are_you_sure_you_want_to_accept_this_booking".tr,
                        yesText: "yes_accept".tr,
                        noText: "no".tr,
                        onYes: () async {
                          Get.back(); // close dialog first
                          await controller.acceptBooking(booking);
                        },
                        onNo: () {
                          Get.back(); // close dialog
                        },
                      ),
                      barrierDismissible: false, // user must choose Yes/No
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.successLight,
                  ),
                  child: Text("accept".tr),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
