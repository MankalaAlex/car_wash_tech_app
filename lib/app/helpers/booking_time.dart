import 'package:get/get.dart';
import 'package:intl/intl.dart';

/// Booking times must always be shown in **Saudi wall-clock time**, the same
/// time the customer picked, no matter what timezone the phone is in.
///
/// The API returns `scheduled_at` as the true instant with a `Z` suffix, e.g. a
/// 09:00 Riyadh slot is `2026-11-04T06:00:00.000Z`. Two wrong ways to read it:
///   - `toLocal()`: shifts by the device offset (an emulator in India, UTC+5:30,
///     turned 09:00 into 14:30).
///   - reading the UTC components as-is: shows 06:00 for a 09:00 booking.
///
/// Saudi Arabia has no daylight saving (always UTC+03:00), so the correct
/// conversion is a fixed +3 hours, independent of the device timezone.
///
/// The output is formatted using the technician's selected language
/// (English or Arabic).
class BookingTime {
  BookingTime._();

  static const String fallback = "--";

  /// Asia/Riyadh is permanently UTC+03:00 (no DST).
  static const Duration _riyadhOffset = Duration(hours: 3);

  /// Locale used for date/time formatting (matches the app language).
  static String get _locale => Get.locale?.languageCode == 'ar' ? 'ar' : 'en';

  /// Converts the stored instant into a date whose UTC fields are the Saudi
  /// wall-clock values.
  static DateTime? _riyadhWallClock(DateTime? dateTime) {
    if (dateTime == null) return null;
    return dateTime.toUtc().add(_riyadhOffset);
  }

  /// `2026-11-04`
  static String date(DateTime? dateTime) {
    final value = _riyadhWallClock(dateTime);
    if (value == null) return fallback;
    return DateFormat("yyyy-MM-dd", _locale).format(value);
  }

  /// `09:00 AM` (12h)
  static String time(DateTime? dateTime) {
    final value = _riyadhWallClock(dateTime);
    if (value == null) return fallback;
    return DateFormat("hh:mm a", _locale).format(value);
  }

  /// `2026-11-04 09:00 AM`
  static String dateTime(DateTime? dateTime) {
    final value = _riyadhWallClock(dateTime);
    if (value == null) return fallback;
    return "${date(value)} ${time(value)}";
  }
}
