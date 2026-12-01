import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../helpers/booking_time.dart';
import '../helpers/distance_helper.dart';
import '../helpers/status_localization.dart';
import '../models/technician_model/booking_model.dart';
import '../theme/app_theme.dart';
import 'saudi_riyal_price.dart';

/// Opens the read-only "whole details" dialog of a booking.
///
/// Used by the dashboard task cards (Today's Tasks / Remaining Tasks) so the
/// technician can review every detail of a job **before** accepting or
/// rejecting it.
Future<void> showBookingDetailsDialog(
  BookingModel booking, {
  double? distance,
}) {
  return Get.dialog<void>(
    BookingDetailsDialog(booking: booking, distance: distance),
    barrierDismissible: true,
  );
}

/// Read-only summary of every field the technician has about a booking:
/// customer, service, vehicle, schedule, location and booking metadata.
class BookingDetailsDialog extends StatelessWidget {
  final BookingModel booking;

  /// Distance from the technician in metres (null = not available).
  final double? distance;

  const BookingDetailsDialog({
    super.key,
    required this.booking,
    this.distance,
  });

  /// Colour of the status pill, matching the job state.
  Color get _statusColor {
    switch (booking.status.trim().toUpperCase()) {
      case 'PENDING':
        return AppColors.warningLight;
      case 'ASSIGNED':
      case 'ARRIVED':
        return AppColors.blue;
      case 'IN_PROGRESS':
        return AppColors.secondaryLight;
      case 'COMPLETED':
        return AppColors.successLight;
      case 'REJECTED':
      case 'CANCELLED':
      case 'CANCELED':
        return AppColors.errorLight;
      default:
        return AppColors.textLightGrayLight;
    }
  }

  @override
  Widget build(BuildContext context) {
    final double maxHeight = MediaQuery.of(context).size.height * 0.82;

    return Dialog(
      backgroundColor: AppColors.bgLight,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _header(),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // -------------------- STATUS + CODE --------------------
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: _statusColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            localizedBookingStatus(booking.status),
                            style: TextStyle(
                              color: _statusColor,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        if (booking.bookingCode.trim().isNotEmpty) ...[
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              booking.bookingCode,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textLightGrayLight,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),

                    const SizedBox(height: 14),

                    // -------------------- CUSTOMER --------------------
                    _section(
                      title: "customer".tr,
                      icon: Icons.person_outline,
                      rows: [
                        _row(
                          Icons.badge_outlined,
                          "customer_name".tr,
                          booking.customerName,
                        ),
                        _row(
                          Icons.call_outlined,
                          "phone_number".tr,
                          booking.customerPhone.trim().isEmpty
                              ? "no_phone_number".tr
                              : booking.customerPhone,
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // -------------------- SERVICE / VEHICLE --------------------
                    _section(
                      title: "service".tr,
                      icon: Icons.local_car_wash_outlined,
                      rows: [
                        _row(
                          Icons.local_car_wash_outlined,
                          "service".tr,
                          booking.localizedServiceName,
                        ),
                        _row(
                          Icons.directions_car_outlined,
                          "vehicle".tr,
                          booking.vehicle,
                        ),
                        _row(
                          Icons.payments_outlined,
                          "amount".tr,
                          "",
                          valueWidget: SaudiRiyalPrice(
                            booking.amount,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                      ],
                    ),

                    // Service description (when the backend provides it).
                    if (booking.localizedServiceDescription
                        .trim()
                        .isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.bgLightBlueLight,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "service_description".tr,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textLightBlueLight,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              booking.localizedServiceDescription,
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.textLightGrayLight,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    const SizedBox(height: 12),

                    // -------------------- SCHEDULE --------------------
                    _section(
                      title: "schedule".tr,
                      icon: Icons.event_available_outlined,
                      rows: [
                        _row(
                          Icons.calendar_today_outlined,
                          "date".tr,
                          BookingTime.date(booking.scheduledAt),
                        ),
                        _row(
                          Icons.access_time,
                          "time".tr,
                          BookingTime.time(booking.scheduledAt),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // -------------------- LOCATION --------------------
                    _section(
                      title: "location".tr,
                      icon: Icons.location_on_outlined,
                      rows: [
                        _row(
                          Icons.place_outlined,
                          "destination_address".tr,
                          booking.displayAddress.isEmpty
                              ? "no_address".tr
                              : booking.displayAddress,
                        ),
                        if ((booking.houseNumber ?? '').trim().isNotEmpty)
                          _row(
                            Icons.home_outlined,
                            "house_no".tr,
                            booking.houseNumber!.trim(),
                          ),
                        if ((booking.landmark ?? '').trim().isNotEmpty)
                          _row(
                            Icons.flag_outlined,
                            "landmark".tr,
                            booking.landmark!.trim(),
                          ),
                        if (distance != null)
                          _row(
                            Icons.near_me_outlined,
                            "distance".tr,
                            "distance_away".trParams(
                              {"distance": formatDistance(distance!)},
                            ),
                          ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // -------------------- BOOKING INFO --------------------
                    // _section(
                    //   title: "booking_information".tr,
                    //   icon: Icons.receipt_long_outlined,
                    //   rows: [
                    //     _row(
                    //       Icons.confirmation_number_outlined,
                    //       "booking_code".tr,
                    //       booking.bookingCode,
                    //     ),
                    //     if (booking.washerName.trim().isNotEmpty)
                    //       _row(
                    //         Icons.engineering_outlined,
                    //         "technician".tr,
                    //         booking.washerName,
                    //       ),
                    //     _row(
                    //       Icons.add_circle_outline,
                    //       "created_at".tr,
                    //       BookingTime.dateTime(booking.createdAt),
                    //     ),
                    //     _row(
                    //       Icons.update,
                    //       "updated_at".tr,
                    //       BookingTime.dateTime(booking.updatedAt),
                    //     ),
                    //   ],
                    // ),
                  ],
                ),
              ),
            ),

            // -------------------- CLOSE --------------------
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: Get.back,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.secondaryLight,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    "close".tr,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 8, 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              "booking_details".tr,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textLightBlueLight,
              ),
            ),
          ),
          IconButton(
            onPressed: Get.back,
            icon: const Icon(Icons.close, color: AppColors.textLightGrayLight),
          ),
        ],
      ),
    );
  }

  /// White card holding a group of detail rows.
  Widget _section({
    required String title,
    required IconData icon,
    required List<Widget> rows,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderLightGrayLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: AppColors.blue),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textLightBlueLight,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...rows,
        ],
      ),
    );
  }

  /// One label / value line. Renders nothing when both value sources are empty.
  Widget _row(
    IconData icon,
    String label,
    String value, {
    Widget? valueWidget,
  }) {
    if (valueWidget == null && value.trim().isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(icon, size: 16, color: AppColors.textLightGrayLight),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textLightGrayLight,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 6,
            child: valueWidget ??
                Text(
                  value,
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
}
