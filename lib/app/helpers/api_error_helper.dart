import 'package:dio/dio.dart';
import 'package:get/get.dart';

/// Extracts a readable message from a failed API call.
///
/// The forgot-password endpoints answer errors as
/// `{"success": false, "error": "...", "code": "..."}` (or `message`), so the
/// server text is preferred and [fallback] is used only when nothing useful is
/// returned.
String apiErrorMessage(DioException e, String fallback) {
  final data = e.response?.data;

  if (data is Map) {
    final serverMessage = data['error'] ?? data['message'];
    if (serverMessage != null && serverMessage.toString().trim().isNotEmpty) {
      return serverMessage.toString().trim();
    }
  }

  switch (e.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.connectionError:
      return "check_your_internet_connection".tr;
    default:
      return fallback;
  }
}

/// Server may return `retry_after_seconds` with a 429 (resend cooldown).
int? apiRetryAfterSeconds(DioException e) {
  final data = e.response?.data;
  if (data is Map) {
    final value = data['retry_after_seconds'];
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '');
  }
  return null;
}
