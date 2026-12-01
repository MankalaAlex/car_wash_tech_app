class EndPoints {
  //auth
  static const apipostlogin = 'employee/login';
  static const apipostacceptbookings = 'employee/bookings/accept';
  static const apigetpendingbookings = 'employee/bookings/pending';
  static const apigetassignedbookings = 'employee/bookings/assigned';
  static const apipostrejectbookings = 'employee/bookings/reject';
  // Give an accepted booking back to the pool (accepted by mistake / too far).
  static const apiPostReleaseBooking = 'employee/bookings/release';
  // ARRIVED / IN_PROGRESS: ask the office to cancel (they decide the refund).
  static const apiPostCancelRequestBooking = 'employee/bookings/cancel-request';
  static const apiPostCompleteWash = 'employee/bookings/complete';
  static const apipoststartwashing = 'employee/bookings/start';
  static const apipostarrived = 'employee/bookings/arrived';
  static const apigetbookinghistory = 'employee/bookings/history';
  static const apipostarrivedbookings = 'employee/bookings/arrived';
  static const apiPostChangePassword = 'employee/change-password';
  static const apiTechnicianLogout = 'employee/logout';
  static const apiPostUploadImages = 'employee/bookings/upload-images';
  static const apiPostnavigationroute = 'employee/navigation/route';

  //forgot password
  static const apiPostForgotPasswordSendOtp =
      'employee/forgot-password/send-otp';
  static const apiPostForgotPasswordResendOtp =
      'employee/forgot-password/resend-otp';
  static const apiPostForgotPasswordVerifyOtp =
      'employee/forgot-password/verify-otp';
  static const apiPostForgotPasswordResetPassword =
      'employee/forgot-password/reset-password';

  //push notifications (FCM device token)
  static const apiPostFcmToken = 'employee/fcm-token';
  static const apiDeleteFcmToken = 'employee/fcm-token';

  //push notification language (backend renders the banner text)
  static const apiPutLanguage = 'employee/language';
}
