/// Shared "contact the customer" actions used by the washing-flow screens
/// (Task Details, Car Inspection, Customer Location) so every screen opens the
/// dialer / Google Maps in exactly the same way.
///
/// Kept in a helper instead of being duplicated per controller — the
/// `url_launcher` pitfalls below only need to be fixed in one place.
library;

import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import 'flutter_toast.dart';

/// Opens the phone dialer with [phone] pre-filled.
///
/// Uses ACTION_DIAL (not ACTION_CALL): no CALL_PHONE permission is needed, the
/// number is pre-filled and the technician presses the green button himself.
Future<void> launchPhoneDialer(String phone) async {
  // Keep digits and a leading "+" only, e.g. "+966 50 123 1234" -> "+966501231234".
  final String normalized = phone.replaceAll(RegExp(r'[^\d+]'), '').trim();

  if (normalized.isEmpty) {
    errorToast("customer_phone_not_available".tr);
    return;
  }

  final uri = Uri.parse('tel:$normalized');

  try {
    // Do NOT gate this behind canLaunchUrl(): on Android 11+ it returns false
    // unless the dialer is declared in <queries>, which caused
    // "This device cannot place a call."
    final launched = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );

    if (!launched) {
      errorToast("device_cannot_place_call".tr);
    }
  } catch (_) {
    errorToast("device_cannot_place_call".tr);
  }
}

/// Opens Google Maps turn-by-turn driving navigation to the customer's
/// coordinates.
///
/// Same behaviour as the Customer Location screen's "Navigate" button.
Future<void> launchGoogleMapsNavigation({
  double? latitude,
  double? longitude,
}) async {
  if (latitude == null || longitude == null) {
    errorToast("customer_location_not_available".tr);
    return;
  }

  final Uri googleMapsUrl = Uri.parse(
    "https://www.google.com/maps/dir/?api=1"
    "&destination=$latitude,$longitude&travelmode=driving",
  );

  try {
    // Not gated by canLaunchUrl(): on Android 11+ it can return false for
    // installed apps (package visibility), see the <queries> in the manifest.
    final launched = await launchUrl(
      googleMapsUrl,
      mode: LaunchMode.externalApplication,
    );

    if (!launched) {
      errorToast("unable_to_open_maps".tr);
    }
  } catch (_) {
    errorToast("unable_to_open_maps".tr);
  }
}
