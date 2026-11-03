import '../../helpers/service_localization.dart';

class BookingModel {
  final String id;
  final String bookingCode;
  final String customerId;
  final String customerName;
  final String customerPhone;
  final String vehicle;
  final String serviceId;
  final String serviceName;
  final String? serviceNameEn;
  final String? serviceNameAr;
  final String? serviceDescriptionEn;
  final String? serviceDescriptionAr;
  final DateTime? scheduledAt;
  final String washerId;
  final String washerName;
  final String status;
  final String amount;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final int slotId;
  final double? latitude;
  final double? longitude;

  final String? formattedAddress;
  final String? address;
  final String? houseNumber;
  final String? landmark;
  final String? addressLabel;

  // For Future (Before / After Images)
  final List<String>? beforeImages;
  final List<String>? afterImages;
  final List<String>? beforeVideos;
  final List<String>? afterVideos;

  BookingModel({
    required this.id,
    required this.bookingCode,
    required this.customerId,
    required this.customerName,
    required this.customerPhone,
    required this.vehicle,
    required this.serviceId,
    required this.serviceName,
    required this.scheduledAt,
    this.serviceNameEn,
    this.serviceNameAr,
    this.serviceDescriptionEn,
    this.serviceDescriptionAr,
    required this.washerId,
    required this.washerName,
    required this.status,
    required this.amount,
    required this.createdAt,
    required this.updatedAt,
    required this.slotId,
    this.beforeImages,
    this.afterImages,
    this.beforeVideos,
    this.afterVideos,
    this.latitude,
    this.longitude,
    this.formattedAddress,
    this.address,
    this.houseNumber,
    this.landmark,
    this.addressLabel,
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    return BookingModel(
      id: json["id"] ?? "",
      bookingCode: json["booking_code"] ?? "",
      customerId: json["customer_id"]?.toString() ?? "",
      customerName: json["customer_name"] ?? "",
      customerPhone: json["customer_phone"] ?? "",
      vehicle: json["vehicle"] ?? "",
      serviceId: json["service_id"]?.toString() ?? "",
      serviceName: json["service_name"] ?? "",
      serviceNameEn: json["service_name_en"],
      serviceNameAr: json["service_name_ar"],
      serviceDescriptionEn: json["service_description_en"],
      serviceDescriptionAr: json["service_description_ar"],
      scheduledAt: DateTime.tryParse(json["scheduled_at"] ?? ""),
      washerId: json["washer_id"]?.toString() ?? "",
      washerName: json["washer_name"] ?? "",
      status: json["status"] ?? "",
      amount: json["amount"] ?? "",
      createdAt: DateTime.tryParse(json["created_at"] ?? ""),
      updatedAt: DateTime.tryParse(json["updated_at"] ?? ""),
      slotId: json["slot_id"] ?? 0,
      beforeImages: json["before_images"] == null
          ? []
          : List<String>.from(json["before_images"]),
      afterImages: json["after_images"] == null
          ? []
          : List<String>.from(json["after_images"]),
      beforeVideos: json["before_videos"] == null
          ? []
          : List<String>.from(json["before_videos"]),
      afterVideos: json["after_videos"] == null
          ? []
          : List<String>.from(json["after_videos"]),
      latitude: json["latitude"] != null
          ? (json["latitude"] as num).toDouble()
          : null,
      longitude: json["longitude"] != null
          ? (json["longitude"] as num).toDouble()
          : null,
      formattedAddress: json["formatted_address"],
      address: json["address"],
      houseNumber: json["house_number"],
      landmark: json["landmark"],
      addressLabel: json["address_label"],
    );
  }

  /// Service name in the technician's selected language.
  String get localizedServiceName => localizedServiceNameFor(
        fallback: serviceName,
        nameEn: serviceNameEn,
        nameAr: serviceNameAr,
      );

  /// Full address shown on booking cards (formatted address preferred).
  String get displayAddress {
    final full = (formattedAddress ?? '').trim();
    if (full.isNotEmpty) return full;
    final parts = <String>[
      if ((houseNumber ?? '').trim().isNotEmpty) houseNumber!.trim(),
      if ((address ?? '').trim().isNotEmpty) address!.trim(),
      if ((landmark ?? '').trim().isNotEmpty) landmark!.trim(),
    ];
    return parts.join(', ');
  }

  /// Service description in the technician's selected language.
  String get localizedServiceDescription => localizedServiceDescriptionFor(
        descriptionEn: serviceDescriptionEn,
        descriptionAr: serviceDescriptionAr,
      );
}
