import 'package:get/get.dart';
import 'package:car_wash_technician/app/helpers/secure_store.dart';
import 'package:car_wash_technician/app/helpers/shared_preferences.dart';
import 'package:car_wash_technician/app/helpers/flutter_toast.dart';
import 'package:car_wash_technician/app/models/technician_model/booking_model.dart';
import 'package:car_wash_technician/app/repositories/auth/auth_repository.dart';
import 'package:car_wash_technician/app/repositories/bookings/bookings_repository.dart';
import 'package:car_wash_technician/app/models/bookings/history_model.dart';
import 'package:car_wash_technician/app/routes/app_routes.dart';
import 'package:car_wash_technician/app/services/socket_service.dart';

class DashboardController extends GetxController {
  final BookingsRepository repository = BookingsRepository();
  final AuthRepository authRepo = AuthRepository();
  final SocketService socketService = Get.find<SocketService>();

  /// Prevent duplicate pull-to-refresh calls
  var isRefreshing = false.obs;
  var todaysTotalJobs = 0.obs;
  var todaysPending = 0.obs;
  var todaysCompleted = 0.obs;
  var todaysEarnings = 0.obs;

  var selectedIndex = 0.obs;
  void updateIndex(int index) {
    selectedIndex.value = index;
  }

  // USING SINGLE MODEL
  var pendingBookings = <BookingModel>[].obs;
  var todaysTasks = <BookingModel>[].obs;

  var isLoading = false.obs;
  // Currently active booking to continue work on (ASSIGNED / ARRIVED / IN_PROGRESS)
  Rxn<BookingModel> activeBooking = Rxn<BookingModel>();
  RxString employeeName = ''.obs;
  RxString designation = ''.obs;

  // HISTORY
  var historyBookings = <HistoryBookingModel>[].obs;
  var searchText = "".obs;

  @override
  void onInit() {
    super.onInit();
    _initializeAsync();
  }

  /// Initialize all async operations
  Future<void> _initializeAsync() async {
    await loadEmployeeData();
    await initData();
    _setupSocketListeners();
  }

//////////////////////////////////////////
  /// Setup real-time socket event listeners
  void _setupSocketListeners() {
    try {
      // Listen to new booking created
      socketService.bookingCreatedEvent.listen((bookingData) {
        if (bookingData != null) {
          _handleBookingCreated(bookingData);
        }
      });

      // Listen to booking accepted
      socketService.bookingAcceptedEvent.listen((bookingData) {
        if (bookingData != null) {
          _handleBookingStatusChange(bookingData, "ASSIGNED");
        }
      });

      // Listen to booking arrived
      socketService.bookingArrivedEvent.listen((bookingData) {
        if (bookingData != null) {
          _handleBookingStatusChange(bookingData, "ARRIVED");
        }
      });

      // Listen to booking started
      socketService.bookingStartedEvent.listen((bookingData) {
        if (bookingData != null) {
          _handleBookingStatusChange(bookingData, "IN_PROGRESS");
        }
      });

      // Listen to booking completed
      socketService.bookingCompletedEvent.listen((bookingData) {
        if (bookingData != null) {
          _handleBookingStatusChange(bookingData, "COMPLETED");
        }
      });
    } catch (e) {
      print("Socket listeners setup error: $e");
    }
  }

  /// Handle new booking created event
  void _handleBookingCreated(Map<String, dynamic> bookingData) {
    try {
      final raw = bookingData['booking'] ?? bookingData;
      final booking = BookingModel.fromJson(raw);

      if (!pendingBookings.any((b) => b.id == booking.id)) {
        pendingBookings.insert(0, booking);
        calculateSummary();
        _updateActiveBooking();
      }
    } catch (e) {
      print("booking_created parse error: $e");
    }
  }

  /// Handle booking status change event
  void _handleBookingStatusChange(
      Map<String, dynamic> bookingData, String expectedStatus) {
    try {
      final raw = bookingData['booking'] ?? bookingData;
      final bookingId = raw['id'];

      if (bookingId == null) return;

      // Remove from pending
      pendingBookings.removeWhere((b) => b.id == bookingId);

      final index = todaysTasks.indexWhere((b) => b.id == bookingId);

      if (index != -1) {
        // ✅ UPDATE STATUS WITHOUT copyWith
        final updated = BookingModel.fromJson({
          ...raw,
          'status': expectedStatus,
        });

        todaysTasks[index] = updated;
      } else if (expectedStatus == "ASSIGNED") {
        final booking = BookingModel.fromJson(raw);

        todaysTasks.removeWhere((b) => b.id == booking.id);
        todaysTasks.insert(0, booking);
      }

      calculateSummary();
      _updateActiveBooking();
    } catch (e) {
      print("Error handling status change event: $e");
    }
  }

  /// Determine and set the active booking (priority: IN_PROGRESS > ARRIVED > ASSIGNED)
  void _updateActiveBooking() {
    try {
      if (todaysTasks.isEmpty) {
        activeBooking.value = null;
        return;
      }

      final inProgressList =
          todaysTasks.where((b) => b.status == "IN_PROGRESS").toList();
      if (inProgressList.isNotEmpty) {
        activeBooking.value = inProgressList.first;
        return;
      }

      final arrivedList =
          todaysTasks.where((b) => b.status == "ARRIVED").toList();
      if (arrivedList.isNotEmpty) {
        activeBooking.value = arrivedList.first;
        return;
      }

      final assignedList =
          todaysTasks.where((b) => b.status == "ASSIGNED").toList();
      if (assignedList.isNotEmpty) {
        activeBooking.value = assignedList.first;
        return;
      }

      // No active bookings found
      activeBooking.value = null;
    } catch (e) {
      print("_updateActiveBooking error: $e");
      activeBooking.value = null;
    }
  }

  /// Continue work handler - navigates to appropriate screen based on status
  void continueWork(BookingModel booking) {
    final status = booking.status;

    if (status == "IN_PROGRESS") {
      // Go to car status (continue work in-progress)
      Get.toNamed(Routes.carstatus, arguments: booking);
      return;
    }

    if (status == "ARRIVED") {
      // ARRIVED: go to Task Details (ARRIVED workflow)
      Get.toNamed(Routes.taskDetails, arguments: booking);
      return;
    }

    if (status == "ASSIGNED") {
      // ASSIGNED: go to Task Details (technician can view details/accept/start)
      Get.toNamed(Routes.custLocation, arguments: booking);
      return;
    }

    // For any other status, do nothing
    print("continueWork: no action for status: $status");
  }

  Future<void> initData() async {
    isLoading(true);
    try {
      // Run both API calls in parallel
      await Future.wait([
        loadEmployeeData(),
        fetchPendingBookings(),
        fetchAssignedBookings(),
        fetchBookingHistory(),
      ]);

      calculateSummary();
      _updateActiveBooking();
    } finally {
      isLoading(false);
    }
  }

  // void populateTodaysTasks() {
  //   // Get today's assigned bookings from history
  //   final assignedToday = historyBookings
  //       .where((b) => b.status == "ASSIGNED" && isToday(b.updatedAt))
  //       .toList();
  //   todaysTasks.assignAll(
  //     assignedToday
  //         .map((h) => BookingModel(
  //               id: h.id,
  //               bookingCode: h.bookingCode,
  //               customerId: h.customerId,
  //               customerName: h.customerName,
  //               customerPhone: h.customerPhone,
  //               vehicle: h.vehicle,
  //               serviceId: h.serviceId,
  //               serviceName: h.serviceName,
  //               scheduledAt: h.scheduledAt,
  //               washerId: h.washerId,
  //               washerName: h.washerName,
  //               status: h.status,
  //               amount: h.amount,
  //               createdAt: h.createdAt,
  //               updatedAt: h.updatedAt,
  //               slotId: h.slotId,
  //             ))
  //         .toList(),
  //   );
  // }

  bool isToday(DateTime? date) {
    if (date == null) return false;
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  void calculateSummary() {
    int pending = 0;
    int accepted = 0;
    int completed = 0;
    int earnings = 0;

    /// PENDING TODAY (created today)
    for (var booking in pendingBookings) {
      if (isToday(booking.createdAt)) {
        pending++;
      }
    }

    /// ACCEPTED TODAY (status became ASSIGNED today)
    /// ACCEPTED / ACTIVE TODAY
    for (var booking in todaysTasks) {
      if (booking.status == "ASSIGNED" ||
          booking.status == "ARRIVED" ||
          booking.status == "IN_PROGRESS") {
        accepted++;
      }
    }

    /// COMPLETED TODAY + EARNINGS
    for (var booking in historyBookings) {
      if (booking.status == "COMPLETED" && isToday(booking.updatedAt)) {
        completed++;
        earnings += int.tryParse(booking.amount) ?? 0;
      }
    }

    todaysPending.value = pending;
    todaysCompleted.value = completed;
    todaysEarnings.value = earnings;
    todaysTotalJobs.value = pending + accepted + completed;
  }

  Future<void> loadEmployeeData() async {
    employeeName.value = await SharedPrefsHelper.getString("employeeName");
    designation.value =
        await SharedPrefsHelper.getString("employeeDesignation");
  }

  // ---------------------------------------
  // FETCH PENDING BOOKINGS
  // ---------------------------------------
  Future<void> fetchPendingBookings() async {
    try {
      final response = await repository.getApiPendingBokkings();

      final data = response.data?["bookings"] ?? [];

      if (data is List) {
        pendingBookings.assignAll(
          data.map((e) => BookingModel.fromJson(e)).toList(),
        );
      } else {
        print("fetchPendingBookings: unexpected data format: ${response.data}");
      }
    } catch (e) {
      print("Error fetching pending bookings: $e");
      errorToast("failed_to_load_pending_bookings".tr);
    }
  }

  // ---------------------------------------
  // ACCEPTED BOOKING
  // ---------------------------------------
  Future<void> fetchAssignedBookings() async {
    try {
      final employeeId = await SharedPrefsHelper.getString("employeeId");

      if (employeeId.isEmpty) {
        errorToast("employee_id_not_found".tr);
        return;
      }

      final response = await repository.getApiAssignedBookings(
        query: {
          "employee_id": employeeId,
        },
      );

      final data = response.data?["bookings"] ?? [];

      if (data is List) {
        todaysTasks.assignAll(
          data.map((e) => BookingModel.fromJson(e)).toList(),
        );
      } else {
        print(
          "fetchAssignedBookings: unexpected data format: ${response.data}",
        );
      }
    } catch (e) {
      print("Error fetching assigned bookings: $e");
      //errorToast("failed_to_load_assigned_bookings".tr);
    }
  }

  // ---------------------------------------
  // ACCEPT BOOKING
  // ---------------------------------------
  Future<void> acceptBooking(BookingModel booking) async {
    try {
      final empId = await SharedPrefsHelper.getString("employeeId");
      final empName = await SharedPrefsHelper.getString("employeeName");

      final body = {
        "booking_id": booking.id,
        "employee_id": empId,
        "employee_name": empName,
      };

      final response = await repository.postAcceptBooking(body);

      final newBooking = BookingModel.fromJson(response.data["booking"]);

      // remove from pending
      pendingBookings.removeWhere((b) => b.id == booking.id);

      todaysTasks.removeWhere((b) => b.id == newBooking.id);
      todaysTasks.insert(0, newBooking);

      calculateSummary();

      successToast("booking_assigned".tr);
    } catch (e) {
      errorToast("failed_to_accept_booking".tr);
    }
  }

  // ---------------------------------------
  // REJECT BOOKING
  // ---------------------------------------
  Future<void> rejectBooking(BookingModel booking) async {
    try {
      final empId = await SharedPrefsHelper.getString("employeeId");

      final body = {
        "booking_id": booking.id,
        "employee_id": empId,
      };

      await repository.postRejectBooking(body);

      successToast("booking_rejected".tr);

      await refreshAll();
    } catch (e) {
      print("Error rejecting booking: $e");
      errorToast("failed_to_reject_booking".tr);
    }
  }
  // Future<void> rejectBooking(BookingModel booking) async {
  //   try {
  //     final empId = await SharedPrefsHelper.getString("employeeId");

  //     final body = {
  //       "booking_id": booking.id,
  //       "employee_id": empId,
  //     };

  //     // Call reject API
  //     await repository.postRejectBooking(body);

  //     successToast("booking_rejected".tr);

  //     // Refresh the entire dashboard
  //     await refreshAll();
  //   } catch (e) {
  //     print("Error rejecting booking: $e");
  //     errorToast("failed_to_reject_booking".tr);
  //   }
  // }
  // Future<void> rejectBooking(BookingModel booking) async {
  //   try {
  //     final empId = await SharedPrefsHelper.getString("employeeId");

  //     final body = {
  //       "booking_id": booking.id,
  //       "employee_id": empId,
  //     };

  //     await repository.postRejectBooking(body);

  //     pendingBookings.removeWhere((b) => b.id == booking.id);
  //     calculateSummary();
  //     successToast("booking_rejected".tr);
  //   } catch (e) {
  //     errorToast("failed_to_reject_booking".tr);
  //   }
  // }

  // ---------------------------------------
  // HISTORY
  // ---------------------------------------
  List<HistoryBookingModel> get filteredHistory {
    if (searchText.value.isEmpty) return historyBookings;

    final q = searchText.value.toLowerCase();

    return historyBookings.where((b) {
      return b.customerName.toLowerCase().contains(q) ||
          b.serviceName.toLowerCase().contains(q) ||
          b.bookingCode.toLowerCase().contains(q);
    }).toList();
  }

  Future<void> fetchBookingHistory() async {
    try {
      final employeeId = await SharedPrefsHelper.getString("employeeId");

      if (employeeId.isEmpty) {
        errorToast("employee_id_not_found".tr);
        return;
      }

      final response = await repository.getApiBookingHistory(
        query: {"employee_id": employeeId},
      );

      try {
        final data = Historymodel.fromJson(response.data);
        historyBookings.assignAll(data.bookings);
      } catch (e) {
        print("fetchBookingHistory: parse error: $e - data: ${response.data}");
      }
    } catch (e) {
      print("Error fetching booking history: $e");
      errorToast("failed_to_load_booking_history".tr);
    }
  }

  //todasy Summary
  int get totalJobsToday {
    return todaysTasks.length;
  }

  int get pendingCount {
    return pendingBookings.length;
  }

  int get completedCount {
    return historyBookings.length;
  }

  String get earningsToday {
    int total = 0;

    for (var booking in historyBookings) {
      total += int.tryParse(booking.amount.toString()) ?? 0;
    }

    return total.toString();
  }

  Future<void> logout() async {
    try {
      // Disconnect socket before logout
      socketService.disconnect();
      // no periodic polling anymore

      await authRepo.logoutTechnician();
    } catch (e) {
      print("Logout API error: $e");
    } finally {
      await SharedPrefsHelper.clearAll();

      await FlutterSecureStore().storeSingleValue(
        SharedPrefsHelper.accessToken,
        "",
      );

      Get.deleteAll(force: true);

      if (Get.currentRoute != Routes.login) {
        Get.offAllNamed(Routes.login);
      }
    }
  }

  /// Pull-to-refresh handler for the entire dashboard.
  /// Prevents duplicate concurrent refreshes.
  // Future<void> refreshAll() async {
  //   if (isRefreshing.value) return;
  //   isRefreshing.value = true;
  //   try {
  //     await Future.wait([
  //       loadEmployeeData(),
  //       fetchPendingBookings(),
  //       fetchBookingHistory(),
  //     ]);

  //     populateTodaysTasks();
  //     calculateSummary();
  //   } finally {
  //     isRefreshing.value = false;
  //   }
  // }
  Future<void> refreshAll() async {
    if (isRefreshing.value) return;

    isRefreshing.value = true;
    isLoading.value = true;

    try {
      await Future.wait([
        loadEmployeeData(),
        fetchPendingBookings(),
        fetchAssignedBookings(),
        fetchBookingHistory(),
      ]);

      //populateTodaysTasks();
      calculateSummary();
      _updateActiveBooking();
    } finally {
      isLoading.value = false;
      isRefreshing.value = false;
    }
  }
}
