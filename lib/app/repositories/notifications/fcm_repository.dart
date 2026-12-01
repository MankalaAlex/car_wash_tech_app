import 'package:dio/dio.dart';

import '../../services/api_service.dart';
import '../../services/endpoints.dart';
import '../../services/notification_language.dart';

/// Registers / removes this device's Firebase Cloud Messaging token for the
/// authenticated employee.
///
/// Both endpoints require the employee access token, which [ApiService] adds
/// from secure storage (`SharedPrefsHelper.accessToken`). The base URL already
/// ends with `/api/`, so the endpoint constants are relative paths.
class FcmRepository {
  /// POST employee/fcm-token  body: {"fcm_token": "...", "language": "ar"}
  ///
  /// The language rides along because the BACKEND renders the notification
  /// text (the phone only draws it), so it must know which one to use.
  Future<Response?> registerToken(String fcmToken) async {
    return await ApiService.post(EndPoints.apiPostFcmToken, {
      'fcm_token': fcmToken,
      'language': await currentNotificationLanguage(),
    }, requireAuthToken: true);
  }

  /// DELETE employee/fcm-token  body: {"fcm_token": "..."}
  Future<Response?> removeToken(String fcmToken) async {
    return await ApiService.delete(
      EndPoints.apiDeleteFcmToken,
      body: {'fcm_token': fcmToken},
      requireAuthToken: true,
    );
  }
}
