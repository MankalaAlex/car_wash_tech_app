import 'package:get/get.dart';

/// Localises a booking/job status sent by the backend.
///
/// The API always returns the status in English (`PENDING`, `ASSIGNED`,
/// `ARRIVED`, `IN_PROGRESS`, `COMPLETED`, `REJECTED`, ...). Those values are
/// used for business logic, so they must never be translated in the models or
/// controllers — only when they are rendered. This helper converts them to the
/// technician's currently selected language.
///
/// Unknown values are returned untouched so a new backend status never shows an
/// empty badge.
String localizedBookingStatus(String? status) {
  final String normalized =
      (status ?? '').trim().toUpperCase().replaceAll(' ', '_');

  switch (normalized) {
    case 'PENDING':
      return 'booking_status_pending'.tr;
    case 'ASSIGNED':
      return 'booking_status_assigned'.tr;
    case 'ARRIVED':
      return 'booking_status_arrived'.tr;
    case 'IN_PROGRESS':
    case 'STARTED':
    case 'ONGOING':
      return 'booking_status_in_progress'.tr;
    case 'COMPLETED':
    case 'DONE':
      return 'booking_status_completed'.tr;
    case 'REJECTED':
      return 'booking_status_rejected'.tr;
    case 'CANCELLED':
    case 'CANCELED':
      return 'booking_status_cancelled'.tr;
    case 'SCHEDULED':
    case 'BOOKED':
      return 'booking_status_scheduled'.tr;
    default:
      return status ?? '';
  }
}
