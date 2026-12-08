import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/services/payments/payment_gateway.dart';

import '../entities/checkout_info.dart';
import '../failures/payment_failures.dart';
import '../repositories/payment_repository.dart';

/// One place every feature pays through. Opens a checkout, then either verifies
/// immediately (dev-stub server) or collects via the Razorpay sheet and then
/// verifies. Returns `unit` only when the server confirmed the capture.
class PaymentFlow {
  PaymentFlow({
    required PaymentRepository repository,
    required PaymentGateway gateway,
  }) : _repo = repository,
       _gateway = gateway;

  final PaymentRepository _repo;
  final PaymentGateway _gateway;

  Future<Either<Failure, Unit>> pay({
    required PaymentPurpose purpose,
    String? referenceId,
    String? plan,
    required String description,
    String? contact,
  }) async {
    final checkout = await _repo.checkout(
      purpose: purpose,
      referenceId: referenceId,
      plan: plan,
    );
    return checkout.match((f) async => Left<Failure, Unit>(f), (info) async {
      if (!info.live) {
        return _repo.verify(
          razorpayOrderId: info.razorpayOrderId,
          razorpayPaymentId: info.devPaymentId ?? '',
          razorpaySignature: '',
        );
      }
      try {
        final payment = await _gateway.collect(
          GatewayCheckout(
            keyId: info.keyId,
            orderId: info.razorpayOrderId,
            amountPaise: info.amountMinor,
            merchantName: 'Relaxxify',
            description: description,
            contact: contact,
          ),
        );
        return _repo.verify(
          razorpayOrderId: payment.orderId,
          razorpayPaymentId: payment.paymentId,
          razorpaySignature: payment.signature,
        );
      } on GatewayPaymentException catch (e) {
        return Left(
          e.error.isCancellation
              ? PaymentCancelledFailure()
              : PaymentFailedFailure(),
        );
      }
    });
  }
}
