import 'package:rasa/core/app/failure.dart';

/// The customer closed the Razorpay sheet without paying. Not an error to shout.
class PaymentCancelledFailure extends Failure {
  PaymentCancelledFailure({super.message = 'Payment cancelled.'});
}

/// The sheet reported a real payment failure (declined, timeout, etc.).
class PaymentFailedFailure extends Failure {
  PaymentFailedFailure({
    super.message = 'Payment did not go through. Please try again.',
  });
}

/// The checkout could not be opened and the server's answer had no words
/// to show (a server error with its own message stays a [ServerFailure]).
class PaymentNotStartedFailure extends ServerFailure {
  PaymentNotStartedFailure({
    required super.errorCode,
    super.message = 'Payment could not start.',
    super.code,
  });
}

/// The payment could not be verified and the server's answer had no words
/// to show (a server error with its own message stays a [ServerFailure]).
class PaymentNotVerifiedFailure extends ServerFailure {
  PaymentNotVerifiedFailure({
    required super.errorCode,
    super.message = 'Payment verification failed.',
    super.code,
  });
}
