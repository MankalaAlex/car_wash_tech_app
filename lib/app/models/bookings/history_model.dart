import '../../helpers/service_localization.dart';

class Historymodel {
  Historymodel({required this.success, required this.bookings});

  final bool success;
  final List<HistoryBookingModel> bookings;

  factory Historymodel.fromJson(Map<String, dynamic> json) {
    return Historymodel(
      success: json["success"] ?? false,
      bookings: json["bookings"] == null
          ? []
          : List<HistoryBookingModel>.from(
              json["bookings"].map((x) => HistoryBookingModel.fromJson(x)),
            ),
    );
  }
}

class HistoryBookingModel {
  HistoryBookingModel({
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
    required this.images,
    required this.videos,
    this.formattedAddress,
    this.address,
    this.houseNumber,
    this.landmark,
    this.addressLabel,
    this.latitude,
    this.longitude,
    this.cancellationStatus,
    this.cancellationReasonLabel,
    this.cancellationNotes,
    this.cancellationReviewMessage,
    this.cancellationReviewedAt,
    this.cancellationRequestedBy,
  });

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

  // Cancellation request raised by this technician (pending / approved / rejected).
  final String? cancellationStatus;
  final String? cancellationReasonLabel;
  final String? cancellationNotes;
  final String? cancellationReviewMessage;
  final DateTime? cancellationReviewedAt;
  final String? cancellationRequestedBy;

  // Service location (returned by GET /api/employee/bookings/history as b.*)
  final String? formattedAddress;
  final String? address;
  final String? houseNumber;
  final String? landmark;
  final String? addressLabel;
  final double? latitude;
  final double? longitude;

  final List<BookingImage> images;
  final List<BookingVideo> videos;

  factory HistoryBookingModel.fromJson(Map<String, dynamic> json) {
    return HistoryBookingModel(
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
      washerId: json["washer_id"] ?? "",
      washerName: json["washer_name"] ?? "",
      status: json["status"] ?? "",
      amount: json["amount"]?.toString() ?? "",
      createdAt: DateTime.tryParse(json["created_at"] ?? ""),
      updatedAt: DateTime.tryParse(json["updated_at"] ?? ""),
      slotId: json["slot_id"] ?? 0,
      cancellationStatus: json["cancellation_status"],
      cancellationReasonLabel: json["cancellation_reason_label"],
      cancellationNotes: json["cancellation_notes"],
      cancellationReviewMessage: json["cancellation_review_message"],
      cancellationReviewedAt: DateTime.tryParse(
        json["cancellation_reviewed_at"] ?? "",
      ),
      cancellationRequestedBy: json["cancellation_requested_by"],
      formattedAddress: json["formatted_address"],
      address: json["address"],
      houseNumber: json["house_number"],
      landmark: json["landmark"],
      addressLabel: json["address_label"],
      latitude: json["latitude"] != null
          ? (json["latitude"] as num).toDouble()
          : null,
      longitude: json["longitude"] != null
          ? (json["longitude"] as num).toDouble()
          : null,
      images: json["images"] == null
          ? []
          : List<BookingImage>.from(
              json["images"].map((x) => BookingImage.fromJson(x)),
            ),
      videos: json["videos"] == null
          ? []
          : List<BookingVideo>.from(
              json["videos"].map((x) => BookingVideo.fromJson(x)),
            ),
    );
  }

  // 🔥 CLEAN FILTERED LISTS (USE THESE IN UI)

  List<String> get beforeImages =>
      images.where((i) => i.type == "BEFORE").map((i) => i.url).toList();

  List<String> get afterImages =>
      images.where((i) => i.type == "AFTER").map((i) => i.url).toList();

  List<String> get beforeVideos =>
      videos.where((v) => v.type == "BEFORE").map((v) => v.url).toList();

  List<String> get afterVideos =>
      videos.where((v) => v.type == "AFTER").map((v) => v.url).toList();

  /// Service name in the technician's selected language.
  String get localizedServiceName => localizedServiceNameFor(
    fallback: serviceName,
    nameEn: serviceNameEn,
    nameAr: serviceNameAr,
  );

  /// Full service address (formatted address preferred).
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

class BookingImage {
  final String url;
  final String type;

  BookingImage({required this.url, required this.type});

  factory BookingImage.fromJson(Map<String, dynamic> json) {
    return BookingImage(url: json["image_url"], type: json["image_type"]);
  }
}

class BookingVideo {
  final String url;
  final String type;

  BookingVideo({required this.url, required this.type});

  factory BookingVideo.fromJson(Map<String, dynamic> json) {
    return BookingVideo(url: json["video_url"], type: json["video_type"]);
  }
}
