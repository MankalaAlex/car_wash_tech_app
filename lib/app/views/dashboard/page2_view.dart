import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:car_wash_technician/app/controllers/dashboard/dashboard_controller.dart';
import 'package:car_wash_technician/app/custome_widgets/saudi_riyal_price.dart';
import 'package:car_wash_technician/app/helpers/booking_time.dart';
import 'package:car_wash_technician/app/helpers/status_localization.dart';
import 'package:car_wash_technician/app/models/bookings/history_model.dart';
import 'package:car_wash_technician/app/routes/app_routes.dart';
import 'package:car_wash_technician/app/theme/app_theme.dart';

class Page2View extends GetView<DashboardController> {
  const Page2View({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgLight,
      appBar: AppBar(
        title: Text(
          "booking_history".tr,
          style: const TextStyle(color: Colors.black),
        ),
        //centerTitle: true,
        backgroundColor: AppColors.bgLight,
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: controller.refreshAll,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            children: [
              // ---------------- SEARCH ----------------
              Padding(
                padding: const EdgeInsets.all(15),
                child: TextField(
                  onChanged: (v) => controller.searchText.value = v,
                  decoration: InputDecoration(
                    hintText: "search_by_name_service_or_booking_id".tr,
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Colors.white,
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(
                        color: AppColors.borderGray, // normal border color
                        width: 1,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: const BorderSide(
                        color: AppColors.bgBlackLight, // focused border color
                        width: 1.5,
                      ),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // ---------------- FILTERS ----------------
              _historyFilters(),

              const SizedBox(height: 16),

              // ---------------- LIST ----------------
              Obx(() {
                if (controller.filteredHistory.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 40),
                    child: Center(
                      child: Text(
                        "no_history_found".tr,
                        style: const TextStyle(color: Colors.black54),
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: controller.filteredHistory.length,
                  itemBuilder: (_, i) {
                    final booking = controller.filteredHistory[i];
                    return _historyCard(booking);
                  },
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // FILTER CHIPS (All / Today / Previous) + CALENDAR DATE
  // ------------------------------------------------------------
  Widget _historyFilters() {
    return Obx(() {
      final selectedDate = controller.historyDate.value;

      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 15),
        child: Row(
          children: [
            _filterChip(
              label: "all_tasks".tr,
              selected: selectedDate == null &&
                  controller.historyFilter.value == HistoryFilter.all,
              onTap: () => controller.setHistoryFilter(HistoryFilter.all),
            ),
            const SizedBox(width: 8),
            _filterChip(
              label: "todays_tasks".tr,
              selected: selectedDate == null &&
                  controller.historyFilter.value == HistoryFilter.today,
              onTap: () => controller.setHistoryFilter(HistoryFilter.today),
            ),
            const SizedBox(width: 8),
            _filterChip(
              label: "previous_tasks".tr,
              selected: selectedDate == null &&
                  controller.historyFilter.value == HistoryFilter.previous,
              onTap: () => controller.setHistoryFilter(HistoryFilter.previous),
            ),
            const SizedBox(width: 8),

            // CALENDAR
            Container(
              decoration: BoxDecoration(
                color: selectedDate == null
                    ? Colors.white
                    : AppColors.bgLightBlueLight,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: selectedDate == null
                      ? AppColors.borderGray
                      : AppColors.blue,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  InkWell(
                    onTap: controller.pickHistoryDate,
                    borderRadius: BorderRadius.circular(24),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.calendar_month_outlined,
                            size: 18,
                            color: selectedDate == null
                                ? AppColors.textLightGrayLight
                                : AppColors.blue,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            selectedDate == null
                                ? "select_date".tr
                                : BookingTime.date(selectedDate),
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: selectedDate == null
                                  ? AppColors.textLightGrayLight
                                  : AppColors.blue,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (selectedDate != null)
                    InkWell(
                      onTap: controller.clearHistoryDate,
                      borderRadius: BorderRadius.circular(24),
                      child: const Padding(
                        padding: EdgeInsets.only(right: 12, left: 2),
                        child: Icon(
                          Icons.close,
                          size: 16,
                          color: AppColors.blue,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _filterChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.secondaryLight : Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: selected ? AppColors.secondaryLight : AppColors.borderGray,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : AppColors.textLightGrayLight,
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // HISTORY CARD
  // ------------------------------------------------------------
  Widget _historyCard(HistoryBookingModel booking) {
    final bool isCompleted = booking.status == "COMPLETED";
    final Color statusColor = isCompleted ? Colors.green : Colors.red;

    return Container(
      margin: const EdgeInsets.only(bottom: 16, left: 15, right: 15),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bgLight,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(color: Colors.grey, blurRadius: 10, offset: Offset(0, 5)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // -------- TIME + STATUS (top small) --------
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                BookingTime.time(booking.scheduledAt),
                style: const TextStyle(
                  color: AppColors.successLight,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // -------- NAME + IMAGE --------
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      booking.customerName,
                      style: const TextStyle(
                        color: AppColors.bgBlackLight,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      booking.localizedServiceName,
                      style: const TextStyle(color: Colors.grey, fontSize: 14),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          "${"amount".tr}: ",
                          style: const TextStyle(
                            color: AppColors.errorLight,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SaudiRiyalPrice(
                          booking.amount,
                          style: const TextStyle(
                            color: AppColors.errorLight,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // IMAGE (unchanged)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  "assets/car_tech/profile_avatar.png",
                  width: 70,
                  height: 70,
                  fit: BoxFit.cover,
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // -------- VEHICLE --------
          Row(
            children: [
              const Icon(Icons.directions_car, color: Colors.black54, size: 20),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  booking.vehicle,
                  style: const TextStyle(color: Colors.black, fontSize: 14),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // -------- STATUS TEXT (INSTEAD OF BUTTON) --------
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                localizedBookingStatus(booking.status),
                style: TextStyle(
                  color: statusColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),

          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () {
                Get.toNamed(Routes.serviceHistory, arguments: booking);
              },
              style: OutlinedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text("view_details".tr),
            ),
          ),
        ],
      ),
    );
  }
}
