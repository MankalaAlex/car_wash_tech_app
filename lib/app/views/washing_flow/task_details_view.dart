import 'package:car_wash_technician/app/helpers/flutter_toast.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:car_wash_technician/app/controllers/washing_flow/task_details_controller.dart';
import 'package:car_wash_technician/app/theme/app_theme.dart';

class TaskDetailsView extends GetView<TaskDetailsController> {
  const TaskDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false, // 🚫 Completely disable back navigation
      child: Scaffold(
        backgroundColor: AppColors.bgLight,
        appBar: AppBar(
          backgroundColor: AppColors.bgLight,
          elevation: 0,
          automaticallyImplyLeading: false,
          title: Center(
            child: Text(
              "task_details".tr,
              style: const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),

        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // ============================
              // CUSTOMER SECTION
              // ============================
              _card(
                child: Row(
                  children: [
                    const Icon(
                      Icons.person_outline,
                      size: 30,
                      color: Colors.black54,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            controller.booking.customerName,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Row(
                            children: [
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  controller.booking.customerPhone
                                          .trim()
                                          .isEmpty
                                      ? "no_phone_number".tr
                                      : controller.booking.customerPhone,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: Colors.black54,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () async {
                        // Keep digits and a leading "+" only, e.g.
                        // "+966 50 123 1234" → "+966501231234".
                        final phone = controller.booking.customerPhone
                            .replaceAll(RegExp(r'[^\d+]'), '')
                            .trim();

                        if (phone.isEmpty) {
                          errorToast("customer_phone_not_available".tr);
                          return;
                        }

                        // ACTION_DIAL, not ACTION_CALL: no CALL_PHONE
                        // permission needed, the number is pre-filled and the
                        // technician presses the green button himself.
                        final uri = Uri.parse('tel:$phone');

                        try {
                          // Do NOT gate this behind canLaunchUrl(): on
                          // Android 11+ it returns false unless the dialer is
                          // declared in <queries>, which caused
                          // "This device cannot place a call."
                          final launched = await launchUrl(
                            uri,
                            mode: LaunchMode.externalApplication,
                          );

                          if (!launched) {
                            errorToast("device_cannot_place_call".tr);
                          }
                        } catch (_) {
                          errorToast("device_cannot_place_call".tr);
                        }
                      },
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
              ),

              const SizedBox(height: 18),

              _card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "vehicle_service_details".tr,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),

                    const SizedBox(height: 16),

                    // VEHICLE
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.directions_car_filled_outlined,
                          size: 34,
                          color: Colors.black45,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _Kv("vehicle".tr, controller.booking.vehicle),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),
                    const Divider(),
                    const SizedBox(height: 10),

                    // SERVICE
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.local_car_wash_outlined,
                          size: 32,
                          color: Colors.black45,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _Kv(
                                "service".tr,
                                controller.booking.localizedServiceName,
                              ),
                              const SizedBox(height: 6),
                              _Kv("amount".tr, "₹${controller.booking.amount}"),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // ============================
              // LOCATION
              // ============================
              // _card(
              //   child: Column(
              //     crossAxisAlignment: CrossAxisAlignment.start,
              //     children: [
              //       Text(
              //         "location".tr,
              //         style: const TextStyle(
              //           fontSize: 15,
              //           fontWeight: FontWeight.bold,
              //           color: Colors.black87,
              //         ),
              //       ),
              //       const SizedBox(height: 10),
              //       Row(
              //         children: [
              //           const Icon(Icons.location_on_outlined,
              //               color: Colors.blue),
              //           const SizedBox(width: 10),
              //           Column(
              //             crossAxisAlignment: CrossAxisAlignment.start,
              //             children: [
              //               Text(
              //                 "address_line1".tr,
              //                 style: const TextStyle(
              //                     fontSize: 16, fontWeight: FontWeight.w600),
              //               ),
              //               const SizedBox(height: 3),
              //               Text(
              //                 "address_line2".tr,
              //                 style: const TextStyle(color: Colors.black54),
              //               ),
              //             ],
              //           )
              //         ],
              //       ),
              //       const SizedBox(height: 12),
              //       ClipRRect(
              //         borderRadius: BorderRadius.circular(12),
              //         child: Image.asset(
              //           "assets/car_tech/map.png",
              //           height: 180,
              //           width: double.infinity,
              //           fit: BoxFit.cover,
              //         ),
              //       ),
              //       const SizedBox(height: 12),
              //       Center(
              //         child: TextButton.icon(
              //           onPressed: () {},
              //           icon: const Icon(Icons.navigation, color: Colors.blue),
              //           label: Text(
              //             "get_directions".tr,
              //             style: const TextStyle(color: Colors.blue),
              //           ),
              //         ),
              //       )
              //     ],
              //   ),
              // ),
              const SizedBox(height: 18),

              // ============================
              // TOTAL PRICE
              // ============================
              _card(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "total_price".tr,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      "₹${controller.booking.amount}",
                      style: const TextStyle(
                        fontSize: 18,
                        color: Colors.blue,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),
            ],
          ),
        ),

        // ============================
        // START TASK BUTTON
        // ============================
        bottomNavigationBar: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              height: 55,
              child: ElevatedButton(
                onPressed: () {
                  controller.startWork();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.secondaryLight,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  "start_task".tr,
                  style: const TextStyle(
                    fontSize: 17,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Common Card Widget
  Widget _card({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Colors.grey, blurRadius: 10, offset: Offset(0, 5)),
        ],
      ),
      child: child,
    );
  }
}

class _Kv extends StatelessWidget {
  final String k;
  final String v;
  const _Kv(this.k, this.v);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min, // PREVENT unbounded width
      children: [
        SizedBox(
          width: 110,
          child: Text(
            k,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: Colors.black54,
            ),
          ),
        ),
        Flexible(
          fit: FlexFit.loose, // FIX: instead of Expanded
          child: Text(
            v,
            style: const TextStyle(fontSize: 16, color: Colors.black87),
          ),
        ),
      ],
    );
  }
}
