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
