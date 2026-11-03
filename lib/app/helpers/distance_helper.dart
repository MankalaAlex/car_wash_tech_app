/// Distance helpers used for the "distance from technician" label.
///
/// Values are stored in metres (what `Geolocator.distanceBetween` returns) and
/// formatted for display here.
library;

/// Formats a distance given in metres into a short human readable label,
/// e.g. `450 m`, `2.3 km`, `18 km`.
String formatDistance(double meters) {
  if (meters.isNaN || meters.isInfinite || meters < 0) return "";

  final double km = meters / 1000;

  if (km < 1) return "${meters.round()} m";
  if (km < 10) return "${km.toStringAsFixed(1)} km";
  if (km < 100) return "${km.toStringAsFixed(0)} km";

  return "${(km / 10).round() * 10} km";
}
