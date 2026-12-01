import 'dart:async';

import 'package:get/get.dart';
import 'package:car_wash_technician/app/models/bookings/history_model.dart';

class ServiceHistoryController extends GetxController {
  late HistoryBookingModel booking;

  /// While `true` the booking details are covered by the full-screen WashGate
  /// loader (with the page blurred behind it).
  ///
  /// The screen receives everything through `Get.arguments` — there is no API
  /// call — but pushing the route and laying out the image/video strips is not
  /// instant, so the overlay stays up until the page is really on screen.
  final isLoading = true.obs;

  /// Route push transition + first layout of the media strips.
  static const Duration revealDelay = Duration(milliseconds: 450);

  Timer? _revealTimer;

  @override
  void onInit() {
    booking = Get.arguments as HistoryBookingModel;
    super.onInit();

    _revealTimer = Timer(revealDelay, () => isLoading.value = false);
  }

  @override
  void onClose() {
    _revealTimer?.cancel();
    super.onClose();
  }
}
