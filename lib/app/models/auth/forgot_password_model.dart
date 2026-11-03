// Models for the employee forgot-password flow:
//   1. POST employee/forgot-password/send-otp
//   2. POST employee/forgot-password/verify-otp
//   3. POST employee/forgot-password/reset-password

/// Technician returned by the forgot-password endpoints.
class ForgotPasswordEmployeeModel {
  final String id;
  final String empCode;
  final String firstName;
  final String lastName;
  final String designation;
  final String userId;
  final String contactNumber;

  ForgotPasswordEmployeeModel({
    required this.id,
    required this.empCode,
    required this.firstName,
    required this.lastName,
    required this.designation,
    required this.userId,
    required this.contactNumber,
  });

  factory ForgotPasswordEmployeeModel.fromJson(Map<String, dynamic> json) {
    return ForgotPasswordEmployeeModel(
      id: json['id']?.toString() ?? '',
      empCode: json['emp_code']?.toString() ?? '',
      firstName: json['first_name']?.toString() ?? '',
      lastName: json['last_name']?.toString() ?? '',
      designation: json['designation']?.toString() ?? '',
      userId: json['user_id']?.toString() ?? '',
      contactNumber: json['contact_number']?.toString() ?? '',
    );
  }

  String get fullName => '$firstName $lastName'.trim();
}

/// Response of `send-otp`.
class SendOtpModel {
  final bool success;
  final String message;
  final String mobile;
  final String mobileMasked;

  /// OTP length (6) – configured on the server (OTP_LENGTH).
  final int otpLength;

  /// OTP validity (EMPLOYEE_OTP_TTL_MINUTES, default 300 seconds).
  final int expiresInSeconds;

  /// Cooldown before a new code can be requested
  /// (EMPLOYEE_OTP_RESEND_COOLDOWN_SECONDS, default 60 seconds).
  final int resendAfterSeconds;

  final ForgotPasswordEmployeeModel? employee;

  SendOtpModel({
    required this.success,
    required this.message,
    required this.mobile,
    required this.mobileMasked,
    required this.otpLength,
    required this.expiresInSeconds,
    required this.resendAfterSeconds,
    this.employee,
  });

  factory SendOtpModel.fromJson(Map<String, dynamic> json) {
    return SendOtpModel(
      success: json['success'] == true,
      message: json['message']?.toString() ?? '',
      mobile: json['mobile']?.toString() ?? '',
      mobileMasked: json['mobile_masked']?.toString() ?? '',
      otpLength: _asInt(json['otp_length'], fallback: 6),
      expiresInSeconds: _asInt(json['expires_in_seconds'], fallback: 300),
      resendAfterSeconds: _asInt(json['resend_after_seconds'], fallback: 60),
      employee: json['employee'] != null
          ? ForgotPasswordEmployeeModel.fromJson(
              Map<String, dynamic>.from(json['employee']),
            )
          : null,
    );
  }
}

/// Response of `verify-otp`.
class VerifyOtpModel {
  final bool success;
  final bool verified;
  final String message;
  final String resetToken;

  /// Reset-token validity (EMPLOYEE_RESET_TOKEN_TTL_MINUTES, default 900 s).
  final int tokenExpiresInSeconds;

  final String mobileMasked;
  final ForgotPasswordEmployeeModel? employee;

  VerifyOtpModel({
    required this.success,
    required this.verified,
    required this.message,
    required this.resetToken,
    required this.tokenExpiresInSeconds,
    required this.mobileMasked,
    this.employee,
  });

  factory VerifyOtpModel.fromJson(Map<String, dynamic> json) {
    return VerifyOtpModel(
      success: json['success'] == true,
      verified: json['verified'] == true,
      message: json['message']?.toString() ?? '',
      resetToken: json['reset_token']?.toString() ?? '',
      tokenExpiresInSeconds: _asInt(
        json['token_expires_in_seconds'],
        fallback: 900,
      ),
      mobileMasked: json['mobile_masked']?.toString() ?? '',
      employee: json['employee'] != null
          ? ForgotPasswordEmployeeModel.fromJson(
              Map<String, dynamic>.from(json['employee']),
            )
          : null,
    );
  }
}

/// Response of `reset-password`.
class ResetPasswordModel {
  final bool success;
  final String message;
  final String loginIdentifier;
  final ForgotPasswordEmployeeModel? employee;

  ResetPasswordModel({
    required this.success,
    required this.message,
    required this.loginIdentifier,
    this.employee,
  });

  factory ResetPasswordModel.fromJson(Map<String, dynamic> json) {
    return ResetPasswordModel(
      success: json['success'] == true,
      message: json['message']?.toString() ?? '',
      loginIdentifier: json['login_identifier']?.toString() ?? '',
      employee: json['employee'] != null
          ? ForgotPasswordEmployeeModel.fromJson(
              Map<String, dynamic>.from(json['employee']),
            )
          : null,
    );
  }
}

int _asInt(dynamic value, {required int fallback}) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? fallback;
}
