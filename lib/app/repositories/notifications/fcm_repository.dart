import 'package:dio/dio.dart';

import '../../services/api_service.dart';
import '../../services/endpoints.dart';

/// Registers / removes this device's Firebase Cloud Messaging token for the
/// authenticated employee.
///
/// Both endpoints require the employee access token, which [ApiService] adds
/// from secure storage (`SharedPrefsHelper.accessToken`). The base URL already
/// ends with `/api/`, so the endpoint constants are relative paths.
class FcmRepository {
  /// POST employee/fcm-token  body: {"fcm_token": "..."}
  Future<Response?> registerToken(String fcmToken) async {
    return await ApiService.post(
      EndPoints.apiPostFcmToken,
      {'fcm_token': fcmToken},
      requireAuthToken: true,
    );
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
