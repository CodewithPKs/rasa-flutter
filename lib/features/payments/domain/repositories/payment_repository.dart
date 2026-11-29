import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';

import '../entities/checkout_info.dart';

abstract interface class PaymentRepository {
  /// Open a checkout for a booking/ticket (referenceId) or a subscription (plan).
  Future<Either<Failure, CheckoutInfo>> checkout({
    required PaymentPurpose purpose,
    String? referenceId,
    String? plan,
  });

  /// Verify the collected payment; resolves to the captured payment on success.
  Future<Either<Failure, Unit>> verify({
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  });
}
