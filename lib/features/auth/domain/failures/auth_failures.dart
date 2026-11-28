import 'package:rasa/core/app/failure.dart';

/// The OTP code was wrong or has expired.
class InvalidOtpFailure extends Failure {
  InvalidOtpFailure({super.message = 'That code is wrong or has expired.'})
    : super(code: 401);
}

/// Sign-up needs the 18+ confirmation and it was not given.
class AgeConfirmationRequiredFailure extends Failure {
  AgeConfirmationRequiredFailure({
    super.message = 'Please confirm you are 18 or older.',
  }) : super(code: 400);
}

/// Too many OTP requests in a short window.
class OtpRateLimitedFailure extends Failure {
  OtpRateLimitedFailure({
    super.message = 'Too many attempts. Please wait a moment and try again.',
  }) : super(code: 429);
}
