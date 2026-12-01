import 'package:car_wash_technician/app/custome_widgets/skeleton_box.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:car_wash_technician/app/custome_widgets/booking_details_dialog.dart';
import 'package:car_wash_technician/app/custome_widgets/cancel_wash_dialog.dart';
import 'package:car_wash_technician/app/custome_widgets/custome_confirmation_dialog.dart';
import 'package:car_wash_technician/app/custome_widgets/dialog_action_buttons.dart';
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
                          // const SizedBox(width: 12),
                          // _summaryBox(
                          //   title: "earnings".tr,
                          //   valueWidget: SaudiRiyalPrice(
                          //     controller.todaysEarnings.value.toString(),
                          //     style: const TextStyle(
                          //       color: Colors.black,
                          //       fontSize: 22,
                          //       fontWeight: FontWeight.bold,
                          //     ),
                          //   ),
                          // ),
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

              // -------------------------------
              // TODAY'S TASKS
              // Only today's slots, ordered by slot time (ascending).
              // -------------------------------
              Obx(
                () => _sectionHeader(
                  icon: Icons.calendar_month_rounded,
                  iconBackground: AppColors.bgLightBlueLight,
                  iconColor: AppColors.blue,
                  title: "todays_tasks".tr,
                  subtitle: "todays_tasks_subtitle".tr,
                  badge: controller.todayPendingCount > 0
                      ? "pending_count".trParams({
                          "count": controller.todayPendingCount.toString(),
                        })
                      : null,
                ),
              ),
              const SizedBox(height: 14),
              Obx(() {
                final activeBookingId = controller.activeBooking.value?.id;

                // Today's accepted + today's pending jobs, ascending by slot.
                final visibleTasks = controller.todaySectionTasks
                    .where((task) => task.id != activeBookingId)
                    .toList();

                if (visibleTasks.isEmpty) {
                  if (controller.isLoading.value) {
                    return _pendingBookingsSkeleton();
                  }

                  return _emptyTasksState(
                    asset: "assets/no_data/no_tasks.png",
                    message: "no_tasks_available".tr,
                  );
                }

                return Column(
                  children: visibleTasks.map((task) {
                    // PENDING jobs still need an accept / reject decision,
                    // accepted ones continue with the washing flow.
                    return task.status == "PENDING"
                        ? _pendingBookingCard(controller, task)
                        : _todayTaskCard(task);
                  }).toList(),
                );
              }),

              const SizedBox(height: 24),

              // -------------------------------
              // REMAINING TASKS
              // Pending jobs scheduled for upcoming dates (not today).
              // -------------------------------
              _sectionHeader(
                icon: Icons.history_toggle_off_rounded,
                iconBackground: AppColors.textLightBlueLight,
                iconColor: Colors.white,
                circle: true,
                title: "remaining_tasks".tr,
                subtitle: "remaining_tasks_subtitle".tr,
              ),
              const SizedBox(height: 14),
              Obx(() {
                final remaining = controller.upcomingPendingTasks;

                if (remaining.isEmpty) {
                  if (controller.isLoading.value) {
                    return _pendingBookingsSkeleton();
                  }

                  return _emptyTasksState(message: "no_remaining_tasks".tr);
                }

                return Column(
                  children: remaining.map((booking) {
                    return _pendingBookingCard(controller, booking);
                  }).toList(),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // SECTION HEADER (icon + title + subtitle + counter badge)
  // ------------------------------------------------------------
  Widget _sectionHeader({
    required IconData icon,
    required Color iconBackground,
    required Color iconColor,
    required String title,
    required String subtitle,
    String? badge,
    bool circle = false,
  }) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: iconBackground,
            shape: circle ? BoxShape.circle : BoxShape.rectangle,
            borderRadius: circle ? null : BorderRadius.circular(14),
          ),
          child: Icon(icon, size: 22, color: iconColor),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textLightBlueLight,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textLightGrayLight,
                ),
              ),
            ],
          ),
        ),
        if (badge != null) ...[
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.bgLightBlueLight,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              badge,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: AppColors.blue,
              ),
            ),
          ),
        ],
      ],
    );
  }

  // ------------------------------------------------------------
  // EMPTY STATE (big image for today, compact card for remaining)
  // ------------------------------------------------------------
  Widget _emptyTasksState({required String message, String? asset}) {
    if (asset == null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.borderLightGrayLight),
        ),
        child: Column(
          children: [
            const Icon(
              Icons.event_note_outlined,
              size: 32,
              color: AppColors.textLightGrayLight,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textLightGrayLight,
              ),
            ),
          ],
        ),
      );
    }

    return Center(
      child: Column(
        children: [
          Image.asset(asset, height: 300, width: 300),
          Text(
            message,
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

  // ------------------------------------------------------------
  // VIEW DETAILS BUTTON (whole booking details dialog)
  // ------------------------------------------------------------
  Widget _viewDetailsButton(BookingModel booking) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: () => showBookingDetailsDialog(
          booking,
          distance: controller.distanceOf(booking),
        ),
        icon: const Icon(
          Icons.visibility_outlined,
          size: 18,
          color: AppColors.secondaryLight,
        ),
        label: Text(
          "view_details".tr,
          style: const TextStyle(
            color: AppColors.secondaryLight,
            fontWeight: FontWeight.w600,
          ),
        ),
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: AppColors.secondaryLight, width: 1.2),
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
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
          Row(
            children: [
              Expanded(
                child: Text(
                  "continue".tr,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              // "Accepted by mistake?" help button
              _releaseHelpButton(booking),
            ],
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
                    // Booked date + slot time of the active job
                    Wrap(
                      spacing: 14,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.calendar_today_outlined,
                              size: 15,
                              color: Colors.black45,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              BookingTime.date(booking.scheduledAt),
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Colors.black87,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.access_time,
                              size: 15,
                              color: Colors.black45,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              BookingTime.time(booking.scheduledAt),
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Colors.red,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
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

  // ------------------------------------------------------------
  // HELP → "I can't do this booking" (release an accepted job)
  // ------------------------------------------------------------

  /// Small help icon shown in the corner of an active booking.
  ///
  /// The action depends on the state:
  ///   * ASSIGNED               -> "Return booking" (the job goes back to the pool),
  ///   * ARRIVED / IN_PROGRESS  -> "Cancel wash" (a REQUEST the office reviews;
  ///                               only they decide about the refund).
  /// Anything else (COMPLETED / CANCELLED) shows nothing.
  Widget _releaseHelpButton(BookingModel booking) {
    final status = booking.status.toUpperCase();
    final isCancellable = status == 'ARRIVED' || status == 'IN_PROGRESS';

    if (status != 'ASSIGNED' && !isCancellable) {
      return const SizedBox.shrink();
    }

    return IconButton(
      tooltip:
          isCancellable ? "cancel_wash_help".tr : "release_booking_help".tr,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(),
      visualDensity: VisualDensity.compact,
      onPressed: () => isCancellable
          ? _showCancelWashDialog(booking)
          : _showReleaseDialog(booking),
      icon: const Icon(
        Icons.help_outline_rounded,
        size: 22,
        color: AppColors.secondaryLight,
      ),
    );
  }

  /// Asks WHY the wash is being cancelled, then asks the office to cancel it.
  ///
  /// Nothing is cancelled here: the booking goes to the admin "Cancellation
  /// Requests" queue, leaves this technician's list (so he can take other jobs)
  /// and only the office decides whether the customer is refunded. If they
  /// reject it, the booking comes back to him.
  Future<void> _showCancelWashDialog(BookingModel booking) =>
      showCancelWashRequestDialog(
        onSubmit: (reasonCode, notes) => controller.requestCancellation(
          booking,
          reasonCode: reasonCode,
          notes: notes,
        ),
      );

  /// Asks WHY the booking is being released, then returns it to the pool.
  Future<void> _showReleaseDialog(BookingModel booking) async {
    const reasons = DashboardController.releaseReasons;
    String selectedCode = reasons.first['code']!;
    final noteController = TextEditingController();

    final confirmed = await Get.dialog<bool>(
      StatefulBuilder(
        builder: (context, setDialogState) {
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
              "release_booking_title".tr,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "release_booking_message".tr,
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
                  if (selectedCode == 'other') ...[
                    const SizedBox(height: 8),
                    TextField(
                      controller: noteController,
                      maxLines: 2,
                      decoration: InputDecoration(
                        hintText: "release_booking_note_hint".tr,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              DialogActionButtons(
                cancelText: "cancel".tr,
                confirmText: "release_booking_confirm".tr,
                onCancel: () => Get.back(result: false),
                onConfirm: () => Get.back(result: true),
              ),
            ],
          );
        },
      ),
      barrierDismissible: false,
    );

    if (confirmed != true) {
      noteController.dispose();
      return;
    }

    await controller.releaseBooking(
      booking,
      reasonCode: selectedCode,
      reason: selectedCode == 'other' ? noteController.text : null,
    );

    noteController.dispose();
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
  Widget _summaryBox({
    required String title,
    String? value,
    Widget? valueWidget,
  }) {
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
            valueWidget ??
                Text(
                  value ?? '',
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
          // STATUS BADGE + "accepted by mistake?" help
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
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
              _releaseHelpButton(booking),
            ],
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
                    const SizedBox(height: 8),
                    // Booked date + slot time (both shown after accepting too)
                    Wrap(
                      spacing: 14,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.calendar_today_outlined,
                              size: 15,
                              color: Colors.black45,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              BookingTime.date(booking.scheduledAt),
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Colors.black87,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.access_time,
                              size: 15,
                              color: Colors.black45,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              BookingTime.time(booking.scheduledAt),
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Colors.red,
                              ),
                            ),
                          ],
                        ),
                      ],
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

          const SizedBox(height: 10),

          // WHOLE BOOKING DETAILS
          _viewDetailsButton(booking),
        ],
      ),
    );
  }

  Widget _pendingBookingCard(
    DashboardController controller,
    BookingModel booking,
  ) {
    // A service can only be accepted / rejected on the day it is scheduled for.
    // Accepting a future job removed it from "Remaining Tasks" while it could
    // not appear in "Today's Tasks" either, so the card seemed to vanish.
    // (`scheduledAt == null` on legacy rows is treated as allowed.)
    final bool canDecideToday =
        booking.scheduledAt == null || BookingTime.isToday(booking.scheduledAt);

    // ONE JOB AT A TIME: while another job is accepted (ASSIGNED / ARRIVED /
    // IN_PROGRESS) a second one cannot be accepted - only rejected.
    final bool hasActiveJob = controller.activeBooking.value != null;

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
                const Icon(
                  Icons.location_on_outlined,
                  size: 16,
                  color: Colors.grey,
                ),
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
                      "distance_away".trParams({
                        "distance": formatDistance(distance),
                      }),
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
                    side: BorderSide(
                      color: canDecideToday
                          ? AppColors.errorLight
                          : AppColors.bgBtnDisableLight,
                    ),
                  ),
                  onPressed: canDecideToday
                      ? () {
                          Get.dialog(
                            CustomConfirmationDialog(
                              header: "reject_booking".tr,
                              body:
                                  "are_you_sure_you_want_to_reject_this_booking"
                                      .tr,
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
                            barrierDismissible:
                                false, // user must choose Yes/No
                          );
                        }
                      : null,
                  child: Text(
                    "reject".tr,
                    style: TextStyle(
                      color: canDecideToday
                          ? AppColors.errorLight
                          : AppColors.textLightGrayLight,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: canDecideToday && !hasActiveJob
                      ? () {
                          Get.dialog(
                            CustomConfirmationDialog(
                              header: "accept_booking".tr,
                              body:
                                  "are_you_sure_you_want_to_accept_this_booking"
                                      .tr,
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
                            barrierDismissible:
                                false, // user must choose Yes/No
                          );
                        }
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.successLight,
                    disabledBackgroundColor: AppColors.bgBtnDisableLight,
                    disabledForegroundColor: AppColors.textLightGrayLight,
                  ),
                  child: Text("accept".tr),
                ),
              ),
            ],
          ),

          // WHY the buttons are disabled (simple explanation)
          if (!canDecideToday) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.bgLightSecondaryLight,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.borderLightGrayLight),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.info_outline,
                    size: 18,
                    color: AppColors.warningLight,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      "service_not_today_message".trParams({
                        "date": BookingTime.date(booking.scheduledAt),
                        "time": BookingTime.time(booking.scheduledAt),
                      }),
                      style: const TextStyle(
                        fontSize: 12,
                        height: 1.4,
                        color: AppColors.textLightGrayLight,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          // WHY accept is disabled: another job is still running
          if (canDecideToday && hasActiveJob) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.bgLightSecondaryLight,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.borderLightGrayLight),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.work_outline,
                    size: 18,
                    color: AppColors.warningLight,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      "already_have_active_service".tr,
                      style: const TextStyle(
                        fontSize: 12,
                        height: 1.4,
                        color: AppColors.textLightGrayLight,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 10),

          // WHOLE BOOKING DETAILS
          _viewDetailsButton(booking),
        ],
      ),
    );
  }
}
