import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:car_wash_technician/app/controllers/washing_flow/payment_screen_controller.dart';
import 'package:car_wash_technician/app/custome_widgets/saudi_riyal_price.dart';
import 'package:car_wash_technician/app/custome_widgets/washgate_loading_overlay.dart';
import 'package:car_wash_technician/app/theme/app_theme.dart';

class PaymentScreenView extends GetView<PaymentScreenController> {
  const PaymentScreenView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => WashGateLoadingOverlay(
        visible: controller.isLoading.value,
        semanticsLabel: "payment".tr,
        child: PopScope(
          canPop: true,
          child: Scaffold(
            backgroundColor: AppColors.bgLight, // light grey like your image

            appBar: AppBar(
              backgroundColor: AppColors.bgLight,
              elevation: 0.4,
              automaticallyImplyLeading: false,
              title: Text(
                "payment".tr,
                style: const TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.w600,
                ),
              ),
              centerTitle: true,
            ),

            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.grey,
                        blurRadius: 10,
                        offset: Offset(0, 5),
                      )
                    ],
                  ),
                  child: Column(
                    children: [
                      Text(
                        "${'customer'.tr}: ${controller.booking.customerName}",
                        style: const TextStyle(
                          fontSize: 15,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "amount_to_collect".tr,
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SaudiRiyalPrice(
                        controller.booking.amount,
                        style: const TextStyle(
                          color: AppColors.successLight,
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 6,
                          horizontal: 16,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.successLight,
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Text(
                          "payment_completed".tr,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),

                  // ==========================
                  // UPI PAYMENT CARD
                  // ==========================
                  // Container(
                  //   padding: const EdgeInsets.all(18),
                  //   decoration: BoxDecoration(
                  //     color: Colors.white,
                  //     borderRadius: BorderRadius.circular(22),
                  //     boxShadow: [
                  //       BoxShadow(
                  //         color: Colors.black.withValues(alpha: 0.06),
                  //         blurRadius: 15,
                  //         offset: const Offset(0, 4),
                  //       )
                  //     ],
                  //   ),
                  //   child: Column(
                  //     crossAxisAlignment: CrossAxisAlignment.start,
                  //     children: [
                  //       // Title Row
                  //       Row(
                  //         children: [
                  //           const Icon(Icons.qr_code_rounded,
                  //               size: 22, color: Colors.black),
                  //           const SizedBox(width: 8),
                  //           Text(
                  //             "upi_payment".tr,
                  //             style: const TextStyle(
                  //               fontWeight: FontWeight.bold,
                  //               fontSize: 17,
                  //             ),
                  //           ),
                  //           const Spacer(),
                  //           const Icon(Icons.volume_up_rounded,
                  //               size: 22, color: Colors.grey),
                  //         ],
                  //       ),

                  //       const SizedBox(height: 4),
                  //       Text(
                  //         "scan_qr_to_pay".tr,
                  //         style:
                  //             const TextStyle(color: Colors.black54, fontSize: 13),
                  //       ),

                  //       const SizedBox(height: 18),

                  //       // QR IMAGE
                  //       Center(
                  //         child: ClipRRect(
                  //           borderRadius: BorderRadius.circular(16),
                  //           child: Image.asset(
                  //             "assets/car_tech/qr.png",
                  //             width: 220,
                  //             height: 220,
                  //           ),
                  //         ),
                  //       ),

                  //       const SizedBox(height: 18),

                  //       Text(
                  //         "upi_id".tr,
                  //         style: const TextStyle(
                  //           fontSize: 13,
                  //           color: Colors.black54,
                  //         ),
                  //       ),

                  //       const SizedBox(height: 6),

                  //       Container(
                  //         padding: const EdgeInsets.symmetric(
                  //             horizontal: 14, vertical: 14),
                  //         decoration: BoxDecoration(
                  //           color: AppColors.borderLightGrayLight,
                  //           borderRadius: BorderRadius.circular(14),
                  //         ),
                  //         child: const Row(
                  //           children: [
                  //             Expanded(
                  //               child: Text(
                  //                 "john.doe@upi",
                  //                 style: TextStyle(
                  //                   fontSize: 15,
                  //                   color: Colors.black87,
                  //                   fontWeight: FontWeight.w500,
                  //                 ),
                  //               ),
                  //             ),
                  //             Icon(Icons.copy, color: Colors.black87),
                  //           ],
                  //         ),
                  //       ),

                  //       const SizedBox(height: 10),
                  //       Center(
                  //         child: Text(
                  //           "supported_by_gpay_phonepe_paytm".tr,
                  //           style: const TextStyle(
                  //             color: Colors.black,
                  //             fontSize: 12,
                  //             fontWeight: FontWeight.w500,
                  //           ),
                  //         ),
                  //       ),
                  //     ],
                  //   ),
                  // ),

                  // ==========================
                  // CASH RECEIVED BUTTON
                  // ==========================
                  // ==========================
                  // CASH RECEIVED BUTTON (NOW FUNCTIONS AS MARK PAID)
                  // ==========================
                  // SizedBox(
                  //   width: double.infinity,
                  //   height: 55,
                  //   child: Obx(
                  //     () => OutlinedButton(
                  //       onPressed: controller.isPaid.value
                  //           ? null
                  //           : () {
                  //               controller.markPaid();
                  //             },
                  //       style: OutlinedButton.styleFrom(
                  //         side: BorderSide(
                  //           color: controller.isPaid.value
                  //               ? Colors.green
                  //               : Colors.black12,
                  //         ),
                  //         shape: RoundedRectangleBorder(
                  //           borderRadius: BorderRadius.circular(14),
                  //         ),
                  //       ),
                  //       child: Text(
                  //         "cash_received".tr,
                  //         style: TextStyle(
                  //           color: controller.isPaid.value
                  //               ? Colors.green
                  //               : Colors.black87,
                  //           fontSize: 16,
                  //           fontWeight: FontWeight.w600,
                  //         ),
                  //       ),
                  //     ),
                  //   ),
                  // ),
                ),
              ),
            ),

            bottomNavigationBar: Obx(
              () => SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                  child: SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      onPressed: controller.isLoading.value
                          ? null
                          : () => controller.completeWash(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.secondaryLight,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                        "proceed_to_summary".tr,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
