import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:car_wash_technician/app/helpers/booking_time.dart';
import 'package:car_wash_technician/app/helpers/notification_permission_helper.dart';
import 'package:car_wash_technician/app/helpers/secure_store.dart';
import 'package:car_wash_technician/app/helpers/shared_preferences.dart';
import 'package:car_wash_technician/app/helpers/flutter_toast.dart';
import 'package:car_wash_technician/app/models/technician_model/booking_model.dart';
import 'package:car_wash_technician/app/repositories/auth/auth_repository.dart';
import 'package:car_wash_technician/app/repositories/bookings/bookings_repository.dart';
import 'package:car_wash_technician/app/models/bookings/history_model.dart';
import 'package:car_wash_technician/app/routes/app_routes.dart';
import 'package:car_wash_technician/app/services/socket_service.dart';

/// Which slice of the booking history is currently shown.
enum HistoryFilter {
  /// Everything (default).
  all,

  /// Jobs whose slot is today (Saudi day).
  today,

  /// Jobs whose slot is before today.
  previous,
}

class DashboardController extends GetxController with WidgetsBindingObserver {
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

  /// Guards against overlapping tab refreshes (fast tab tapping).
  bool _isTabRefreshing = false;

  /// Tab requested while a refresh was still running.
  ///
  /// Previously this was silently dropped, so a quick "History → Home" tap
  /// kept the old Home data (a booking created in the meantime never showed up
  /// until a manual pull-to-refresh). The last request wins and is replayed as
  /// soon as the running refresh finishes.
  int? _queuedTabIndex;

  /// Bottom navigation tap: switch tab and reload that tab's data.
  void updateIndex(int index) {
    selectedIndex.value = index;
    refreshTab(index);
  }

  /// Reloads the data used by the tapped tab.
  /// Runs silently (no full-page skeleton) so the tab keeps showing the
  /// previous data until the fresh response arrives.
  Future<void> refreshTab(int index) async {
    if (_isTabRefreshing) {
      _queuedTabIndex = index;
      debugPrint("[tab] refresh tab #$index queued");
      return;
    }

    _isTabRefreshing = true;
    debugPrint("[tab] refresh tab #$index");

    try {
      await _loadTabData(index);
    } catch (e) {
      debugPrint("refreshTab($index) error: $e");
    } finally {
      _isTabRefreshing = false;
    }

    // Replay the tab the technician tapped while this refresh was running.
    final queued = _queuedTabIndex;
    _queuedTabIndex = null;

    if (queued != null) {
      await refreshTab(queued);
    }
  }

  /// Reloads everything shown on the Home tab (pending + assigned + history +
  /// summary + distance). Same effect as pull-to-refresh.
  ///
  /// Called when the technician returns to Home, when the app comes back to the
  /// foreground and when a "new booking" push arrives, so a freshly booked
  /// service shows up without a manual refresh.
  Future<void> refreshHomeData() => refreshTab(0);

  Future<void> _loadTabData(int index) async {
    switch (index) {
      // HOME
      case 0:
        await Future.wait([
          loadEmployeeData(),
          fetchPendingBookings(),
          fetchAssignedBookings(),
          fetchBookingHistory(),
        ]);
        calculateSummary();
        _updateActiveBooking();
        loadTechnicianLocation(); // refresh the distance row
        break;

      // HISTORY
      case 1:
        await fetchBookingHistory();
        break;

      // PROFILE
      case 2:
        await loadEmployeeData();
        break;
    }
  }

  // USING SINGLE MODEL
  var pendingBookings = <BookingModel>[].obs;
  var todaysTasks = <BookingModel>[].obs;

  var isLoading = false.obs;

  // ---------------------------------------
  // DASHBOARD SECTIONS (TODAY / REMAINING)
  // ---------------------------------------
  /// Pending bookings whose slot is **today** (Saudi wall-clock day),
  /// earliest slot first.
  ///
  /// Bookings without a slot time are kept here so they can never disappear
  /// from the dashboard.
  List<BookingModel> get todayPendingTasks => _sortedBySlot(
        pendingBookings.where(
          (b) => b.scheduledAt == null || BookingTime.isToday(b.scheduledAt),
        ),
      );

  /// Accepted bookings (ASSIGNED / ARRIVED / IN_PROGRESS) scheduled today,
  /// earliest slot first. Merged with [todayPendingTasks] into one single
  /// "Today's Tasks" block.
  List<BookingModel> get todayAcceptedTasks => _sortedBySlot(
        todaysTasks.where((b) => BookingTime.isToday(b.scheduledAt)),
      );

  /// The "Today's Tasks" list: today's accepted + today's pending jobs,
  /// interleaved in ascending slot order.
  List<BookingModel> get todaySectionTasks =>
      _sortedBySlot([...todayAcceptedTasks, ...todayPendingTasks]);

  /// Pending bookings scheduled **after** today (tomorrow or later),
  /// earliest slot first. Shown in the "Remaining Tasks" block.
  List<BookingModel> get upcomingPendingTasks => _sortedBySlot(
        pendingBookings.where((b) => BookingTime.isAfterToday(b.scheduledAt)),
      );

  /// Number shown in the "N Pending" badge of the Today's Tasks header.
  int get todayPendingCount => todayPendingTasks.length;

  static List<BookingModel> _sortedBySlot(Iterable<BookingModel> bookings) {
    final list = bookings.toList();
    list.sort((a, b) => BookingTime.compareSlots(a.scheduledAt, b.scheduledAt));
    return list;
  }

  // ---------------------------------------
  // TECHNICIAN LOCATION → DISTANCE TO BOOKING
  // ---------------------------------------
  /// True only while the technician location is being resolved.
  /// Kept separate from [isLoading] so the distance label can show its own
  /// skeleton while the rest of the card is already rendered from the API.
  var isDistanceLoading = false.obs;

  /// Distance in metres per booking id.
  /// Missing entry => the row is not shown at all.
  final RxMap<String, double> bookingDistances = <String, double>{}.obs;

  Position? _technicianPosition;

  /// Straight-line distance (metres) between the technician and the booking
  /// location, or null when it could not be determined.
  double? distanceOf(BookingModel booking) => bookingDistances[booking.id];

  // Currently active booking to continue work on (ASSIGNED / ARRIVED / IN_PROGRESS)
  Rxn<BookingModel> activeBooking = Rxn<BookingModel>();
  RxString employeeName = ''.obs;
  RxString designation = ''.obs;
  RxString serviceAreas = ''.obs;

  // HISTORY
  var historyBookings = <HistoryBookingModel>[].obs;
  var searchText = "".obs;

  /// Quick filter chips on the History tab.
  var historyFilter = HistoryFilter.all.obs;

  /// Exact day picked from the calendar (wins over [historyFilter]).
  /// Both sides are compared as **Saudi wall-clock** dates.
  Rxn<DateTime> historyDate = Rxn<DateTime>();

  /// Applies a quick filter and clears any calendar date.
  void setHistoryFilter(HistoryFilter filter) {
    historyFilter.value = filter;
    historyDate.value = null;
  }

  /// Opens the calendar so the technician can jump to one specific day.
  Future<void> pickHistoryDate() async {
    final context = Get.context;
    if (context == null) return;

    final today = BookingTime.nowWallClock();
    final initial =
        historyDate.value ?? DateTime(today.year, today.month, today.day);

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(today.year - 2),
      lastDate: DateTime(today.year + 1, 12, 31),
    );

    if (picked != null) {
      historyDate.value = picked;
    }
  }

  /// Removes the calendar date and shows everything again.
  void clearHistoryDate() {
    historyDate.value = null;
    historyFilter.value = HistoryFilter.all;
  }

  @override
  void onInit() {
    super.onInit();

    // Coming back from the background (e.g. tapped a push notification) should
    // reload the Home tab so a new booking is visible immediately.
    WidgetsBinding.instance.addObserver(this);

    _initializeAsync();
  }

  @override
  void onReady() {
    super.onReady();

    // The notification permission is asked here - on the home screen, after
    // login - instead of on the language selection / login screens. It is asked
    // again on every app start until the technician accepts it.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ensureNotificationPermission();
    });
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }

  /// True once the app was actually backgrounded, so the very first
  /// `resumed` event of a cold start does not trigger a second load.
  bool _wasBackgrounded = false;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden) {
      _wasBackgrounded = true;
      return;
    }

    if (state == AppLifecycleState.resumed && _wasBackgrounded) {
      _wasBackgrounded = false;

      // Still not granted -> ask again. Silently returns when it is granted,
      // and shows no dialog so he is not interrupted when just switching back
      // to the app (e.g. after allowing it in the system settings).
      ensureNotificationPermission(showSettingsDialog: false);

      if (selectedIndex.value == 0) {
        debugPrint("[tab] app resumed -> refresh home");
        refreshHomeData();
      }
    }
  }

  /// Initialize all async operations
  Future<void> _initializeAsync() async {
    await loadEmployeeData();
    await initData();
    _setupSocketListeners();

    // Fire-and-forget: resolving the location must never block the dashboard.
    loadTechnicianLocation();
  }

  // ---------------------------------------
  // LOCATION → DISTANCE
  // ---------------------------------------
  /// Resolves the technician position and recalculates the distances to the
  /// pending bookings.
  /// Fails silently: when the position cannot be obtained, no distance is
  /// shown in the cards.
  Future<void> loadTechnicianLocation() async {
    if (isDistanceLoading.value) return;
    isDistanceLoading.value = true;

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        debugPrint("[distance] location service is disabled -> no distance");
        return;
      }

      var permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        debugPrint("[distance] permission $permission -> no distance");
        return;
      }

      final position = await _resolvePosition();

      if (position == null) {
        debugPrint("[distance] no position available -> no distance");
        return;
      }

      _technicianPosition = position;

      debugPrint(
        "[distance] technician at ${position.latitude},${position.longitude}",
      );

      _recalculateDistances();
    } catch (e) {
      // Timeouts, denied location, no fix, ... -> simply no distance shown.
      debugPrint("[distance] loadTechnicianLocation error: $e");
    } finally {
      isDistanceLoading.value = false;
    }
  }

  /// Gets the technician position from the device.
  ///
  /// A **fresh GPS fix is always preferred** — the cached "last known" position
  /// can be hours old and would produce a wrong distance. The cache is only
  /// used as a fallback when the device cannot deliver a live fix.
  Future<Position?> _resolvePosition() async {
    // 1) Live fix from the device (GPS / fused provider).
    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );
    } catch (e) {
      debugPrint("[distance] getCurrentPosition(high) failed: $e");
    }

    // 2) Retry with a coarser accuracy (fast on weak GPS signal).
    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 15),
        ),
      );
    } catch (e) {
      debugPrint("[distance] getCurrentPosition(medium) failed: $e");
    }

    // 3) Last resort: cached fix from the OS.
    try {
      final lastKnown = await Geolocator.getLastKnownPosition();
      if (lastKnown != null) {
        debugPrint(
          "[distance] fell back to cached position "
          "${lastKnown.latitude},${lastKnown.longitude}",
        );
      }
      return lastKnown;
    } catch (e) {
      debugPrint("[distance] getLastKnownPosition failed: $e");
      return null;
    }
  }

  /// Fills [bookingDistances] for the current pending bookings.
  void _recalculateDistances() {
    final position = _technicianPosition;

    if (position == null) {
      bookingDistances.clear();
      return;
    }

    final result = <String, double>{};

    for (final booking in pendingBookings) {
      final lat = booking.latitude;
      final lng = booking.longitude;

      if (lat == null || lng == null) {
        debugPrint("[distance] booking ${booking.id} has no coordinates");
        continue;
      }

      result[booking.id] = Geolocator.distanceBetween(
        position.latitude,
        position.longitude,
        lat,
        lng,
      );
    }

    debugPrint("[distance] computed ${result.length} distance(s)");
    bookingDistances.assignAll(result);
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
        _recalculateDistances();
        _updateActiveBooking();
      }
    } catch (e) {
      print("booking_created parse error: $e");
    }
  }

  /// Handle booking status change event
  void _handleBookingStatusChange(
    Map<String, dynamic> bookingData,
    String expectedStatus,
  ) {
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
      _recalculateDistances();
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

  bool isToday(DateTime? date) => BookingTime.isToday(date);

  void calculateSummary() {
    /// Every counter below is based on the **slot date** (the day the job is
    /// scheduled for, Saudi time) — never on the creation date.
    ///
    /// Counting by `created_at` made a job booked today for tomorrow show up
    /// in "Today's Summary" (TOTAL JOBS 2 / PENDING 2) while "Today's Tasks"
    /// only listed one. The card is titled *Today's* Summary, so it must match
    /// the jobs scheduled for today.

    /// PENDING TODAY (pending jobs whose slot is today)
    final int pending = todayPendingTasks.length;

    /// ACCEPTED / ACTIVE TODAY (accepted jobs whose slot is today)
    final int accepted = todayAcceptedTasks.where((booking) {
      return booking.status == "ASSIGNED" ||
          booking.status == "ARRIVED" ||
          booking.status == "IN_PROGRESS";
    }).length;

    /// COMPLETED TODAY + EARNINGS
    ///
    /// A finished job counts for today when its slot was today **or** when it
    /// was actually completed today (late completion of an older slot), so
    /// work done today is never hidden from the summary.
    int completed = 0;
    int earnings = 0;

    for (final booking in historyBookings) {
      if (booking.status != "COMPLETED") continue;

      final bool slotToday = BookingTime.isToday(booking.scheduledAt);
      final bool completedToday = BookingTime.isToday(booking.updatedAt);

      if (!slotToday && !completedToday) continue;

      completed++;
      earnings += int.tryParse(booking.amount) ?? 0;
    }

    todaysPending.value = pending;
    todaysCompleted.value = completed;
    todaysEarnings.value = earnings;
    todaysTotalJobs.value = pending + accepted + completed;
  }

  Future<void> loadEmployeeData() async {
    employeeName.value = await SharedPrefsHelper.getString("employeeName");
    designation.value = await SharedPrefsHelper.getString(
      "employeeDesignation",
    );

    // Coverage is saved under two keys by the login flow:
    //   employeeServiceZones -> the map areas the admin drew (the real one now)
    //   employeeServiceAreas -> the legacy pincode list (usually empty)
    // Reading only the legacy key left the profile chip blank for every
    // technician who has zones but no pincode areas.
    final zones = await _readStoredList("employeeServiceZones");
    final areas = await _readStoredList("employeeServiceAreas");

    serviceAreas.value = <String>{...zones, ...areas}.join(', ');
  }

  /// Reads a JSON array of strings from SharedPreferences.
  ///
  /// Older builds stored raw text, so a value that is not valid JSON is used
  /// as a single entry instead of being dropped.
  Future<List<String>> _readStoredList(String key) async {
    final raw = await SharedPrefsHelper.getString(key);
    if (raw.trim().isEmpty) return const [];

    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded
            .map((item) => item.toString())
            .where((item) => item.trim().isNotEmpty)
            .toList();
      }
    } catch (_) {
      // not JSON — fall through and treat it as plain text
    }

    return [raw];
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
        _recalculateDistances();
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
        query: {"employee_id": employeeId},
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
    // ONE JOB AT A TIME: while a job is ASSIGNED / ARRIVED / IN_PROGRESS the
    // technician must finish (or release) it before he can take another one.
    // The backend enforces the same rule, this is only the fast, friendly check.
    final active = activeBooking.value;
    if (active != null && active.id != booking.id) {
      errorToast("already_have_active_service".tr);
      return;
    }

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

      // Show the accepted job in the "Resume work" card immediately instead
      // of waiting for the next pull-to-refresh.
      _updateActiveBooking();
      _recalculateDistances();

      successToast("booking_assigned".tr);
    } on DioException catch (e) {
      // The backend refuses the accept with a reason (e.g. the customer asked
      // to cancel the booking). Show that reason instead of a generic failure
      // and drop the booking from the list so it cannot be tapped again.
      final data = e.response?.data;
      final message = data is Map ? data["message"]?.toString() : null;
      final code = data is Map ? data["error"]?.toString() : null;

      if (code == "CANCELLATION_REQUESTED") {
        pendingBookings.removeWhere((b) => b.id == booking.id);
        calculateSummary();
      }

      // The backend refused because another job is still active (two devices,
      // or a booking assigned by the admin in the meantime): reload so the
      // "Resume work" card reflects the real active job.
      if (code == "ACTIVE_BOOKING_EXISTS") {
        await refreshHomeData();
      }

      errorToast(
        (message != null && message.isNotEmpty)
            ? message
            : "failed_to_accept_booking".tr,
      );
    } catch (e) {
      print("Error accepting booking: $e");
      errorToast("failed_to_accept_booking".tr);
    }
  }

  // ---------------------------------------
  // REJECT BOOKING
  // ---------------------------------------
  Future<void> rejectBooking(BookingModel booking) async {
    try {
      final empId = await SharedPrefsHelper.getString("employeeId");

      final body = {"booking_id": booking.id, "employee_id": empId};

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
  // RELEASE AN ACCEPTED BOOKING
  // ---------------------------------------

  /// Reasons offered in the "can't do this booking" dialog.
  /// The code is what the backend receives, the label is what the technician reads.
  static const List<Map<String, String>> releaseReasons = [
    {
      'code': 'accepted_by_mistake',
      'key': 'release_reason_accepted_by_mistake',
    },
    {'code': 'too_far', 'key': 'release_reason_too_far'},
    {'code': 'vehicle_issue', 'key': 'release_reason_vehicle_issue'},
    {'code': 'not_available', 'key': 'release_reason_not_available'},
    {'code': 'other', 'key': 'release_reason_other'},
  ];

  /// Hands an ALREADY ACCEPTED booking back to the pool.
  ///
  /// The booking does not disappear: the backend puts it back to PENDING (with
  /// no technician), notifies the other eligible technicians and pushes a
  /// "we are assigning another technician" message to the customer.
  Future<bool> releaseBooking(
    BookingModel booking, {
    required String reasonCode,
    String? reason,
  }) async {
    try {
      final empId = await SharedPrefsHelper.getString("employeeId");
      final empName = await SharedPrefsHelper.getString("employeeName");

      await repository.postReleaseBooking({
        "booking_id": booking.id,
        "employee_id": empId,
        "employee_name": empName,
        "reason_code": reasonCode,
        if (reason != null && reason.trim().isNotEmpty) "reason": reason.trim(),
      });

      // Drop it from this technician's lists right away: it is not his anymore.
      todaysTasks.removeWhere((b) => b.id == booking.id);
      pendingBookings.removeWhere((b) => b.id == booking.id);
      if (activeBooking.value?.id == booking.id) {
        activeBooking.value = null;
      }
      calculateSummary();

      successToast("booking_released_success".tr);

      await refreshAll();
      return true;
    } on DioException catch (e) {
      final data = e.response?.data;
      final message = data is Map ? data["message"]?.toString() : null;

      errorToast(
        (message != null && message.isNotEmpty)
            ? message
            : "failed_to_release_booking".tr,
      );
      return false;
    } catch (e) {
      print("Error releasing booking: $e");
      errorToast("failed_to_release_booking".tr);
      return false;
    }
  }

  // ---------------------------------------
  // CANCEL A WASH (request, ARRIVED / IN_PROGRESS)
  // ---------------------------------------

  /// Reasons offered when the technician asks to CANCEL a wash he already
  /// arrived at / already started. The code goes to the backend.
  static const List<Map<String, String>> cancelWashReasons = [
    {'code': 'CUSTOMER_REFUSED', 'key': 'cancel_reason_customer_refused'},
    {'code': 'VEHICLE_CONDITION', 'key': 'cancel_reason_vehicle_condition'},
    {'code': 'EQUIPMENT_ISSUE', 'key': 'cancel_reason_equipment'},
    {'code': 'SAFETY_ISSUE', 'key': 'cancel_reason_safety'},
    {'code': 'OTHER', 'key': 'cancel_reason_other'},
  ];

  /// Sends a cancellation request to the office for an ARRIVED / IN_PROGRESS
  /// booking.
  ///
  /// This is NOT a release: the customer is only refunded if the office
  /// approves it. The booking leaves this technician's lists right away (it
  /// shows up in his history as "under review"), so he can take other jobs. If
  /// the office rejects the request the booking comes back to him.
  Future<bool> requestCancellation(
    BookingModel booking, {
    required String reasonCode,
    String? notes,
  }) async {
    try {
      final empId = await SharedPrefsHelper.getString("employeeId");

      await repository.postCancelRequestBooking({
        "booking_id": booking.id,
        "employee_id": empId,
        "reason_code": reasonCode,
        if (notes != null && notes.trim().isNotEmpty) "notes": notes.trim(),
      });

      // Not his to work on any more — remove it from the active lists.
      todaysTasks.removeWhere((b) => b.id == booking.id);
      pendingBookings.removeWhere((b) => b.id == booking.id);
      if (activeBooking.value?.id == booking.id) {
        activeBooking.value = null;
      }
      calculateSummary();

      successToast("cancel_wash_success".tr);

      await refreshAll();
      return true;
    } on DioException catch (e) {
      final data = e.response?.data;
      final message = data is Map ? data["message"]?.toString() : null;

      errorToast(
        (message != null && message.isNotEmpty)
            ? message
            : "failed_to_cancel_wash".tr,
      );
      return false;
    } catch (e) {
      print("Error requesting cancellation: $e");
      errorToast("failed_to_cancel_wash".tr);
      return false;
    }
  }

  // ---------------------------------------
  // HISTORY
  // ---------------------------------------
  List<HistoryBookingModel> get filteredHistory {
    List<HistoryBookingModel> list = historyBookings;

    // 1) DATE / QUICK FILTER
    final pickedDay = historyDate.value;

    if (pickedDay != null) {
      // Exact day selected in the calendar.
      list = list.where((b) {
        final slot = BookingTime.wallClock(b.scheduledAt);
        if (slot == null) return false;

        return slot.year == pickedDay.year &&
            slot.month == pickedDay.month &&
            slot.day == pickedDay.day;
      }).toList();
    } else if (historyFilter.value != HistoryFilter.all) {
      list = list.where((b) {
        if (historyFilter.value == HistoryFilter.today) {
          return BookingTime.isToday(b.scheduledAt);
        }

        // previous = any slot before today
        final slot = BookingTime.wallClock(b.scheduledAt);
        if (slot == null) return false;

        final today = BookingTime.nowWallClock();

        return DateTime(
          slot.year,
          slot.month,
          slot.day,
        ).isBefore(DateTime(today.year, today.month, today.day));
      }).toList();
    }

    // 2) SEARCH TEXT
    if (searchText.value.isEmpty) return list;

    final q = searchText.value.toLowerCase();

    return list.where((b) {
      return b.customerName.toLowerCase().contains(q) ||
          b.serviceName.toLowerCase().contains(q) ||
          b.localizedServiceName.toLowerCase().contains(q) ||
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

      // Refresh the technician position (own loading state, does not block).
      loadTechnicianLocation();
    } finally {
      isLoading.value = false;
      isRefreshing.value = false;
    }
  }
}
