import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:car_wash_technician/app/controllers/washing_flow/task_completed_controller.dart';
import 'package:car_wash_technician/app/custome_widgets/saudi_riyal_price.dart';
import 'package:car_wash_technician/app/helpers/booking_time.dart';
import 'package:car_wash_technician/app/routes/app_routes.dart';
import 'package:car_wash_technician/app/theme/app_theme.dart';

class TaskCompletedView extends GetView<TaskCompletedController> {
  const TaskCompletedView({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true,
      child: Scaffold(
        backgroundColor: AppColors.bgLight,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
            child: Column(
              children: [
                // ===========================
                // BLUE CHECK ICON
                // ===============================
                Container(
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [
                        Color.fromARGB(255, 124, 245, 76),
                        Color.fromARGB(255, 0, 224, 120),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.blue.shade200.withValues(alpha: 0.3),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    size: 70,
                    color: Colors.white,
                  ),
                ),

                const SizedBox(height: 25),

                // ===============================
                // TITLE
                // ===============================
                Text(
                  "job_completed".tr,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  "the_service_has_been_successfully_completed".tr,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 15,
                    height: 1.3,
                    color: Colors.black54,
                  ),
                ),

                const SizedBox(height: 35),

                // ===============================
                // SUMMARY CARD
                // ===============================
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.grey,
                        blurRadius: 10,
                        offset: Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "job_summary".tr,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Colors.black45,
                        ),
                      ),

                      const SizedBox(height: 15),

                      _summaryRow(
                        icon: Icons.person_rounded,
                        title: controller.booking.customerName,
                        subtitle: "customer".tr,
                      ),

                      const Divider(height: 30),

                      _summaryRow(
                        icon: Icons.local_car_wash_rounded,
                        title: controller.booking.localizedServiceName,
                        subtitle: "service".tr,
                      ),

                      const Divider(height: 30),

                      _summaryRow(
                        icon: Icons.directions_car_filled_rounded,
                        title: controller.booking.vehicle,
                        subtitle: "vehicle".tr,
                      ),

                      const SizedBox(height: 20),

                      // --------------------------------
                      // SERVICE DATE + SLOT TIME
                      // --------------------------------
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.borderLightGrayLight,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "date".tr,
                                    style: const TextStyle(
                                      color: Colors.black45,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.calendar_today_outlined,
                                        size: 16,
                                        color: Colors.black54,
                                      ),
                                      const SizedBox(width: 5),
                                      Expanded(
                                        child: Text(
                                          BookingTime.date(
                                            controller.booking.scheduledAt,
                                          ),
                                          style: const TextStyle(
                                            color: Colors.black87,
                                            fontSize: 15,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              width: 1,
                              height: 34,
                              color: Colors.black12,
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "time".tr,
                                    style: const TextStyle(
                                      color: Colors.black45,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.access_time,
                                        size: 16,
                                        color: Colors.black54,
                                      ),
                                      const SizedBox(width: 5),
                                      Expanded(
                                        child: Text(
                                          BookingTime.time(
                                            controller.booking.scheduledAt,
                                          ),
                                          style: const TextStyle(
                                            color: Colors.black87,
                                            fontSize: 15,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 25),
                      // --------------------------------
                      // TIME ROW
                      // --------------------------------
                      // Container(
                      //   padding: const EdgeInsets.all(16),
                      //   decoration: BoxDecoration(
                      //     color: AppColors.borderLightGrayLight,
                      //     borderRadius: BorderRadius.circular(18),
                      //   ),
                      //   child: Row(
                      //     children: [
                      //       Expanded(
                      //         child: Column(
                      //           crossAxisAlignment: CrossAxisAlignment.start,
                      //           children: [
                      //             Text(
                      //               "start_time".tr,
                      //               style: const TextStyle(
                      //                 color: Colors.black45,
                      //                 fontSize: 12,
                      //                 fontWeight: FontWeight.w600,
                      //               ),
                      //             ),
                      //             const SizedBox(height: 6),
                      //             const Row(
                      //               children: [
                      //                 Icon(Icons.access_time,
                      //                     size: 16, color: Colors.black54),
                      //                 SizedBox(width: 5),
                      //                 Text(
                      //                   "10:00 AM",
                      //                   style: TextStyle(
                      //                     color: Colors.black87,
                      //                     fontSize: 15,
                      //                     fontWeight: FontWeight.w600,
                      //                   ),
                      //                 ),
                      //               ],
                      //             )
                      //           ],
                      //         ),
                      //       ),
                      //       Container(
                      //         width: 1,
                      //         height: 30,
                      //         color: Colors.black12,
                      //       ),
                      //       Expanded(
                      //         child: Column(
                      //           crossAxisAlignment: CrossAxisAlignment.end,
                      //           children: [
                      //             Text(
                      //               "end_time".tr,
                      //               style: const TextStyle(
                      //                 color: Colors.black45,
                      //                 fontSize: 12,
                      //                 fontWeight: FontWeight.w600,
                      //               ),
                      //             ),
                      //             const SizedBox(height: 6),
                      //             const Row(
                      //               mainAxisAlignment: MainAxisAlignment.end,
                      //               children: [
                      //                 Text(
                      //                   "11:30 AM",
                      //                   style: TextStyle(
                      //                     color: Colors.black87,
                      //                     fontSize: 15,
                      //                     fontWeight: FontWeight.w600,
                      //                   ),
                      //                 ),
                      //                 SizedBox(width: 5),
                      //                 Icon(Icons.access_time,
                      //                     size: 16, color: Colors.black54),
                      //               ],
                      //             )
                      //           ],
                      //         ),
                      //       ),
                      //     ],
                      //   ),
                      // ),

                      // --------------------------------
                      // TOTAL AMOUNT
                      // --------------------------------
                      Row(
                        children: [
                          Text(
                            "total_amount".tr,
                            style: const TextStyle(
                              color: Colors.black54,
                              fontSize: 16,
                            ),
                          ),
                          const Spacer(),
                          SaudiRiyalPrice(
                            controller.booking.amount,
                            style: const TextStyle(
                              color: AppColors.successLight,
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
            child: SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: () {
                  Get.offAllNamed(Routes.dashboard);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.secondaryLight,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text(
                  "back_to_dashboard".tr,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // SUMMARY ROW WIDGET
  Widget _summaryRow({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Row(
      children: [
        CircleAvatar(
          radius: 24,
          backgroundColor: AppColors.bgLight,
          child: Icon(icon, size: 26, color: AppColors.secondaryLight),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Colors.black87,
              ),
            ),
            Text(
              subtitle,
              style: const TextStyle(fontSize: 13, color: Colors.black45),
            ),
          ],
        ),
      ],
    );
  }
}
