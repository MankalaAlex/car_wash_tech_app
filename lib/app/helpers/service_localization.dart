import 'package:get/get.dart';

/// Shared helpers for localising backend-managed booking fields.
///
/// Service names/descriptions are stored on the backend in both English and
/// Arabic. These helpers pick the version matching the technician's currently
/// selected language, falling back to the stored snapshot value when the
/// localised version is missing.

bool get isArabicLocale => Get.locale?.languageCode == 'ar';

String localizedServiceNameFor({
  required String fallback,
  String? nameEn,
  String? nameAr,
}) {
  if (isArabicLocale) {
    if (nameAr != null && nameAr.trim().isNotEmpty) return nameAr;
    return fallback;
  }
  if (nameEn != null && nameEn.trim().isNotEmpty) return nameEn;
  return fallback;
}

String localizedServiceDescriptionFor({
  String? descriptionEn,
  String? descriptionAr,
}) {
  final description = isArabicLocale ? descriptionAr : descriptionEn;
  if (description != null && description.trim().isNotEmpty) {
    return description;
  }
  return '';
}
