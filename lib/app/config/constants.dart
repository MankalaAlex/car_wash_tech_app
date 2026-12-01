import 'package:flutter/material.dart';

import 'environment.dart';

class Constants {
  static Color primaryColor = const Color(0xFFA32C2C);

  static Color bgBackDropColor = Colors.transparent;

  /// Origin of the backend that serves the uploaded files/images.
  ///
  /// Uploaded media lives on the **same** server as the API
  /// (`/uploads/bookings/...`), so this is derived from `API_BASE_URL`
  /// (`http://10.0.2.2:3000/api/` -> `http://10.0.2.2:3000`).
  ///
  /// A hard-coded production host used to be used here, which made every
  /// image fail to load ("Failed to load /uploads/bookings/...") whenever the
  /// app was pointed at a dev / staging / on-premise backend.
  static String get imageBaseUrl {
    const String fallback = "https://www.washgate4carwash.com";

    const String base = Environment.baseUrl; // e.g. "https://host/api/"
    if (base.trim().isEmpty) return fallback;

    final Uri? uri = Uri.tryParse(base);
    if (uri == null || uri.host.isEmpty) return fallback;

    final String port = uri.hasPort ? ":${uri.port}" : "";
    return "${uri.scheme}://${uri.host}$port";
  }
}
