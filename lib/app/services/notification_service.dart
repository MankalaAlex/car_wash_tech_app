import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';

import '../controllers/dashboard/dashboard_controller.dart';
import '../helpers/flutter_toast.dart';
import '../helpers/secure_store.dart';
import '../helpers/shared_preferences.dart';
import '../repositories/notifications/fcm_repository.dart';
import '../routes/app_routes.dart';

/// Current state of the OS notification permission.
enum NotificationPermissionStatus {
  /// Notifications are allowed (provisional counts as allowed on iOS).
  granted,

  /// The system can still show its own permission prompt.
  canAsk,

  /// The technician denied it and the OS will not show the prompt again
  /// (Android "don't ask again", iOS after any denial). Only the system
  /// settings screen can change this now.
  blocked,
}

/// Firebase Cloud Messaging for the technician app.
///
/// Responsibilities:
///  * expose the notification permission state / prompt
///    (asked from the home screen, never on the language selection screen),
///  * register / refresh this device's FCM token with the backend
///    (`POST employee/fcm-token`) once an employee session exists,
///  * show incoming messages as local notifications while the app is in the
///    foreground (FCM does not display notification payloads itself then),
///  * route notification taps for background (`onMessageOpenedApp`) and
///    terminated (`getInitialMessage`) states.
///
/// Nothing here logs tokens or credentials.
class NotificationService extends GetxService {
  static NotificationService get to => Get.find<NotificationService>();

  /// Payload `type` sent by the backend for a newly created booking.
  static const String newBookingType = 'NEW_BOOKING';

  static const String _channelId = 'car_wash_technician_notifications';

  /// Channel name/description are shown in the Android notification settings,
  /// so they follow the technician's selected language.
  static String get _channelName => 'notification_channel_name'.tr;
  static String get _channelDescription =>
      'notification_channel_description'.tr;

  /// Must match `android/app/src/main/res/drawable/ic_notification.xml`
  /// (Android requires a white/transparent silhouette for the status bar).
  static const String _icon = 'ic_notification';

  /// Local (non-sensitive) copy of the last token sent to the backend. Used to
  /// skip duplicate registrations on app start and to remove the token on
  /// logout.
  static const String _tokenPrefsKey = 'fcmToken';

  final FcmRepository _repository = FcmRepository();
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  StreamSubscription<String>? _tokenRefreshSubscription;
  StreamSubscription<RemoteMessage>? _foregroundSubscription;
  StreamSubscription<RemoteMessage>? _openedSubscription;

  // ================= INIT =================

  /// Call once after the first frame (an Activity must exist for the
  /// permission request and for local notifications).
  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;

    try {
      await _initLocalNotifications();
    } catch (e) {
      debugPrint('[FCM] local notifications init failed: $e');
    }

    // The notification permission is intentionally NOT requested here: init()
    // runs while the splash / language selection screen is visible, so the OS
    // prompt showed up before the technician had even logged in. The prompt is
    // triggered from the home screen instead (see
    // `ensureNotificationPermission`), and repeated on every app start until
    // the permission is granted.

    // iOS: let the system display foreground pushes as well.
    try {
      await FirebaseMessaging.instance
          .setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );
    } catch (_) {
      // Android ignores this call.
    }

    // Foreground messages.
    _foregroundSubscription = FirebaseMessaging.onMessage.listen(
      _onForegroundMessage,
    );

    // Tap while the app is in the background.
    _openedSubscription = FirebaseMessaging.onMessageOpenedApp.listen(
      _onMessageOpened,
    );

    // Tap that launched the app from a terminated state.
    try {
      final initialMessage =
          await FirebaseMessaging.instance.getInitialMessage();
      if (initialMessage != null) {
        unawaited(_handleTerminatedMessage(initialMessage));
      }
    } catch (e) {
      debugPrint('[FCM] initial message unavailable: $e');
    }

    // Refreshed tokens must be pushed to the backend as well.
    _tokenRefreshSubscription =
        FirebaseMessaging.instance.onTokenRefresh.listen(_onTokenRefresh);

    // If a session already exists (app restart / hot restart), make sure the
    // current token is registered.
    await registerTokenForCurrentEmployee(force: false);
  }

  /// Makes sure the service exists and is listening.
  ///
  /// GetX tears down screens on `Get.offAllNamed` (logout -> login) and this
  /// service disappeared with them: after the first logout the app had no FCM
  /// token registration and no foreground listener any more, so pushes
  /// silently stopped arriving ("it worked yesterday, now it doesn't").
  /// Call this on every login.
  static Future<NotificationService> ensureStarted() async {
    final service = Get.isRegistered<NotificationService>()
        ? Get.find<NotificationService>()
        : Get.put(NotificationService(), permanent: true);

    await service.init();
    return service;
  }

  Future<void> _initLocalNotifications() async {
    const initializationSettings = InitializationSettings(
      android: AndroidInitializationSettings(_icon),
      iOS: DarwinInitializationSettings(
        // Permission is requested through FirebaseMessaging instead.
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    );

    await _localNotifications.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: _onLocalNotificationResponse,
    );

    if (!kIsWeb && Platform.isAndroid) {
      final channel = AndroidNotificationChannel(
        _channelId,
        _channelName,
        description: _channelDescription,
        importance: Importance.max,
        playSound: true,
      );

      final androidPlugin =
          _localNotifications.resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();

      await androidPlugin?.createNotificationChannel(channel);

      // The backend sends FCM messages with channelId
      // 'high_importance_channel'. If that channel does not exist Android
      // creates it with DEFAULT importance, so the booking alert arrives
      // silently (no heads-up banner). Create it here with max importance.
      await androidPlugin?.createNotificationChannel(
        AndroidNotificationChannel(
          'high_importance_channel',
          _channelName,
          description: _channelDescription,
          importance: Importance.max,
          playSound: true,
        ),
      );
    }

    // A local notification may have launched the app (terminated state).
    final launchDetails =
        await _localNotifications.getNotificationAppLaunchDetails();
    final payload = launchDetails?.notificationResponse?.payload;

    if (launchDetails?.didNotificationLaunchApp == true && payload != null) {
      unawaited(_handlePayload(payload));
    }
  }

  // ================= PERMISSION =================

  /// Reads the notification permission **without** showing any prompt.
  Future<NotificationPermissionStatus> permissionStatus() async {
    if (kIsWeb) return NotificationPermissionStatus.granted;

    try {
      if (Platform.isAndroid) {
        // permission_handler is the only plugin that can tell a plain denial
        // apart from "don't ask again" (permanently denied).
        final status = await Permission.notification.status;

        if (status.isGranted || status.isLimited) {
          return NotificationPermissionStatus.granted;
        }
        if (status.isPermanentlyDenied) {
          return NotificationPermissionStatus.blocked;
        }
        return NotificationPermissionStatus.canAsk;
      }

      // iOS asks only once: any earlier denial is permanent.
      final settings =
          await FirebaseMessaging.instance.getNotificationSettings();

      switch (settings.authorizationStatus) {
        case AuthorizationStatus.authorized:
        case AuthorizationStatus.provisional:
          return NotificationPermissionStatus.granted;
        case AuthorizationStatus.notDetermined:
          return NotificationPermissionStatus.canAsk;
        default:
          return NotificationPermissionStatus.blocked;
      }
    } catch (e) {
      debugPrint('[FCM] permission status unavailable: $e');
      // Treat it as "askable" so the caller still shows the prompt.
      return NotificationPermissionStatus.canAsk;
    }
  }

  /// Shows the OS permission prompt when the system still allows it and
  /// returns the resulting state.
  Future<NotificationPermissionStatus> requestPermission() async {
    if (kIsWeb) return NotificationPermissionStatus.granted;

    if (await permissionStatus() == NotificationPermissionStatus.blocked) {
      return NotificationPermissionStatus.blocked;
    }

    try {
      await _requestPermission();
    } catch (e) {
      debugPrint('[FCM] permission request failed: $e');
    }

    return permissionStatus();
  }

  /// Opens this app's notification settings inside the OS settings app.
  /// Returns false when the settings screen could not be opened.
  Future<bool> openSystemSettings() async {
    try {
      return await openAppSettings();
    } catch (e) {
      debugPrint('[FCM] could not open the settings app: $e');
      return false;
    }
  }

  Future<void> _requestPermission() async {
    final settings = await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.denied) {
      debugPrint('[FCM] notification permission denied by the user');
    }

    // Android 13+ runtime permission (POST_NOTIFICATIONS).
    if (!kIsWeb && Platform.isAndroid) {
      await _localNotifications
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
    }
  }

  // ================= TOKEN SYNC =================

  /// Obtains the current token and registers it for the logged in employee.
  ///
  /// [force] = true always calls the API (used right after login);
  /// [force] = false skips the call when the token was already registered
  /// (used on app start).
  Future<void> registerTokenForCurrentEmployee({bool force = true}) async {
    try {
      if (!await _hasSession()) return;

      // `getToken()` returns null on a fresh iOS install until APNs has
      // registered the device, and Android can answer null while the Firebase
      // app is still warming up. Returning here left the technician with NO
      // token on the server, so every "new booking" push for him was silently
      // skipped — this is the "sometimes I get no notification at all" case.
      // Retry a few times instead of giving up on the first null.
      String? token;
      for (var attempt = 1; attempt <= 5; attempt += 1) {
        token = await FirebaseMessaging.instance.getToken();
        if (token != null && token.isNotEmpty) break;

        debugPrint('[FCM] token not ready (attempt $attempt/5) — retrying');
        await Future.delayed(const Duration(seconds: 3));
      }

      if (token == null || token.isEmpty) {
        debugPrint(
          '[FCM] no FCM token available — remote push disabled for now',
        );
        return;
      }

      await _registerToken(token, force: force);
    } catch (e) {
      // Never block login / startup because of push notifications.
      debugPrint('[FCM] token registration failed: $e');
    }
  }

  /// Removes this device's token from the backend. Must be called while the
  /// employee access token still exists (i.e. before logout clears it).
  Future<void> unregisterToken() async {
    try {
      var token = await SharedPrefsHelper.getString(_tokenPrefsKey);

      if (token.isEmpty) {
        token = await FirebaseMessaging.instance.getToken() ?? '';
      }

      await SharedPrefsHelper.setString(_tokenPrefsKey, '');

      if (token.isEmpty) return;

      await _repository.removeToken(token);
    } catch (e) {
      debugPrint('[FCM] token removal failed: $e');
    }
  }

  Future<void> _registerToken(String token, {required bool force}) async {
    final lastRegistered = await SharedPrefsHelper.getString(_tokenPrefsKey);

    if (!force && lastRegistered == token) {
      debugPrint('[FCM] token already registered for this device');
      return;
    }

    final response = await _repository.registerToken(token);

    if (response != null &&
        (response.statusCode == 200 || response.statusCode == 201)) {
      await SharedPrefsHelper.setString(_tokenPrefsKey, token);
      debugPrint('[FCM] token registered with the backend');
    } else {
      // Keep the previous value so the next app start retries.
      debugPrint('[FCM] token registration rejected by the backend');
    }
  }

  Future<bool> _hasSession() async {
    final accessToken = await FlutterSecureStore().getSingleValue(
      SharedPrefsHelper.accessToken,
    );
    return accessToken != null && accessToken.isNotEmpty;
  }

  Future<void> _onTokenRefresh(String token) async {
    debugPrint('[FCM] token refreshed');
    try {
      if (!await _hasSession()) return;
      await _registerToken(token, force: true);
    } catch (e) {
      debugPrint('[FCM] refreshed token registration failed: $e');
    }
  }

  // ================= MESSAGE HANDLING =================

  Future<void> _onForegroundMessage(RemoteMessage message) async {
    debugPrint('[FCM] foreground message type=${message.data['type']}');
    await _showLocalNotification(message);

    // A booking can arrive while the technician is already sitting on the
    // dashboard: reload the Home tab so the new task is visible without a
    // manual pull-to-refresh.
    if (message.data['type']?.toString() == newBookingType) {
      unawaited(_refreshDashboardHome());
    }
  }

  Future<void> _showLocalNotification(RemoteMessage message) async {
    final notification = message.notification;
    final title = notification?.title ??
        message.data['title']?.toString() ??
        'new_notification'.tr;
    final body = notification?.body ?? message.data['body']?.toString() ?? '';

    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDescription,
        importance: Importance.max,
        priority: Priority.high,
        icon: _icon,
        styleInformation: body.isEmpty ? null : BigTextStyleInformation(body),
      ),
      iOS: const DarwinNotificationDetails(),
    );

    try {
      await _localNotifications.show(
        id: message.messageId?.hashCode ??
            DateTime.now().millisecondsSinceEpoch.remainder(100000),
        title: title,
        body: body,
        notificationDetails: details,
        payload: jsonEncode(message.data),
      );
    } catch (e) {
      debugPrint('[FCM] showing local notification failed: $e');
    }
  }

  void _onLocalNotificationResponse(NotificationResponse response) {
    final payload = response.payload;
    if (payload == null || payload.isEmpty) return;
    unawaited(_handlePayload(payload));
  }

  void _onMessageOpened(RemoteMessage message) {
    debugPrint('[FCM] notification tapped type=${message.data['type']}');
    _handleNotificationData(message.data);
  }

  Future<void> _handlePayload(String payload) async {
    try {
      final decoded = jsonDecode(payload);
      if (decoded is Map) {
        _handleNotificationData(Map<String, dynamic>.from(decoded));
      }
    } catch (e) {
      debugPrint('[FCM] payload parse failed: $e');
    }
  }

  /// The app is opened from a terminated state: wait until the splash screen
  /// finished routing so the navigation below is not overridden.
  ///
  /// The splash stays up for the full length of its Lottie animation (~4s) plus
  /// the token read, so allow well over that (30 x 500ms = 15s) before giving
  /// up on it.
  Future<void> _handleTerminatedMessage(
    RemoteMessage message, {
    int attempt = 0,
  }) async {
    if (Get.currentRoute == Routes.splash && attempt < 30) {
      await Future.delayed(const Duration(milliseconds: 500));
      return _handleTerminatedMessage(message, attempt: attempt + 1);
    }
    _handleNotificationData(message.data);
  }

  /// `{"type": "NEW_BOOKING", "booking_id": "BK-..."}` → open the pending
  /// bookings list (Dashboard), where the booking is accepted / rejected.
  void _handleNotificationData(Map<String, dynamic> data) {
    final type = data['type']?.toString();

    if (type == newBookingType) {
      final bookingId = data['booking_id']?.toString();
      unawaited(_openPendingBookings(bookingId: bookingId));
    }
  }

  Future<void> _openPendingBookings({String? bookingId}) async {
    // Never send a logged out employee into a protected screen.
    if (!await _hasSession()) {
      debugPrint('[FCM] ignored NEW_BOOKING tap: no active session');
      return;
    }

    final currentRoute = Get.currentRoute;

    // Already on the pending list: just reload it (the booking list is the
    // only screen that accepts a booking; there is no "booking by id" API).
    if (currentRoute == Routes.dashboard) {
      await _refreshPendingBookings();
      if (bookingId != null && bookingId.isNotEmpty) {
        successToast("new_task_assigned".tr);
      }
      return;
    }

    const safeRoutes = {
      Routes.splash,
      Routes.login,
      Routes.langeSelection,
      Routes.alltasks,
    };

    // Mid-flow (customer location, inspection, payment …): do not pull the
    // technician out of the current job, only inform him.
    if (!safeRoutes.contains(currentRoute)) {
      successToast("new_task_assigned".tr);
      return;
    }

    Get.offAllNamed(Routes.dashboard);
  }

  Future<void> _refreshPendingBookings() async {
    if (!Get.isRegistered<DashboardController>()) return;
    try {
      await Get.find<DashboardController>().fetchPendingBookings();
    } catch (e) {
      debugPrint('[FCM] refreshing pending bookings failed: $e');
    }
  }

  /// Reloads the whole Home tab (pending + assigned + history + summary).
  Future<void> _refreshDashboardHome() async {
    if (!Get.isRegistered<DashboardController>()) return;
    try {
      await Get.find<DashboardController>().refreshHomeData();
    } catch (e) {
      debugPrint('[FCM] refreshing dashboard failed: $e');
    }
  }

  @override
  void onClose() {
    _tokenRefreshSubscription?.cancel();
    _foregroundSubscription?.cancel();
    _openedSubscription?.cancel();
    super.onClose();
  }
}
