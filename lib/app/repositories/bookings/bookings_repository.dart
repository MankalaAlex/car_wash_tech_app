import 'package:dio/dio.dart';
import '../../services/api_service.dart';
import '../../services/endpoints.dart';

class BookingsRepository {
  Future<Response> postAcceptBooking(requestBody) async {
    return await ApiService.post(
      EndPoints.apipostacceptbookings,
      requestBody,
      requireAuthToken: true,
    );
  }

  Future<Response> postRejectBooking(requestBody) async {
    return await ApiService.post(
      EndPoints.apipostrejectbookings,
      requestBody,
      requireAuthToken: true,
    );
  }

  /// Hands an already accepted booking back to the dispatch pool.
  ///
  /// The backend notifies the other technicians and pushes a "we are assigning
  /// another technician" message to the customer.
  Future<Response> postReleaseBooking(requestBody) async {
    return await ApiService.post(
      EndPoints.apiPostReleaseBooking,
      requestBody,
      requireAuthToken: true,
    );
  }

  /// ARRIVED / IN_PROGRESS: ask the office to cancel this wash.
  /// The booking leaves the technician's list until the office decides.
  Future<Response> postCancelRequestBooking(requestBody) async {
    return await ApiService.post(
      EndPoints.apiPostCancelRequestBooking,
      requestBody,
      requireAuthToken: true,
    );
  }

  Future<Response> postStartWashing(requestBody) async {
    return await ApiService.post(
      EndPoints.apipoststartwashing,
      requestBody,
      requireAuthToken: true,
    );
  }

  Future<Response> postArrivedBooking(requestBody) async {
    return await ApiService.post(
      EndPoints.apipostarrivedbookings,
      requestBody,
      requireAuthToken: true,
    );
  }

  Future<Response> postCompleteWash(Map<String, dynamic> body) async {
    return await ApiService.post(
      EndPoints.apiPostCompleteWash,
      body,
      requireAuthToken: true,
    );
  }

  Future<Response> getApiPendingBokkings() async {
    return await ApiService.get(
      EndPoints.apigetpendingbookings,
      requireAuthToken: true, // ✅
    );
  }

  Future<Response> getApiAssignedBookings({Map<String, dynamic>? query}) async {
    return await ApiService.get(
      EndPoints.apigetassignedbookings,
      queryParameters: query,
      requireAuthToken: true,
    );
  }

  Future<Response> getApiBookingHistory({Map<String, dynamic>? query}) async {
    return await ApiService.get(
      EndPoints.apigetbookinghistory,
      queryParameters: query,
      requireAuthToken: true,
    );
  }

  Future<Response> postNavigationRoute(Map<String, dynamic> body) async {
    return await ApiService.post(
      EndPoints.apiPostnavigationroute,
      body,
      requireAuthToken: true,
    );
  }
}
