import 'package:flutter_test/flutter_test.dart';
import 'package:rasa/core/app/exceptions/api_exceptions.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/l10n/app_strings.dart';
import 'package:rasa/features/payments/data/datasources/payment_remote_data_source.dart';
import 'package:rasa/features/payments/data/models/checkout_info_model.dart';
import 'package:rasa/features/payments/data/repositories/payment_repository_impl.dart';
import 'package:rasa/features/payments/domain/entities/checkout_info.dart';
import 'package:rasa/features/payments/domain/failures/payment_failures.dart';
import 'package:rasa/features/payments/presentation/utils/payment_failure_message.dart';

/// Throws [error] from both calls.
class _FailingRemote implements PaymentRemoteDataSource {
  _FailingRemote(this.error);
  final Exception error;

  @override
  Future<CheckoutInfoModel> checkout({
    required String purpose,
    String? referenceId,
    String? plan,
  }) async => throw error;

  @override
  Future<void> verify({
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  }) async => throw error;
}

void main() {
  final en = AppStrings.english;
  final hi = AppStrings.hinglish;

  group('payment failures in words', () {
    test('the app’s own failures get plain words in both languages', () {
      expect(
        paymentFailureMessage(PaymentCancelledFailure(), en),
        'Payment cancelled.',
      );
      expect(
        paymentFailureMessage(PaymentCancelledFailure(), hi),
        hi.payments.cancelled,
      );
      expect(
        paymentFailureMessage(PaymentFailedFailure(), hi),
        hi.payments.failed,
      );
      expect(
        paymentFailureMessage(PaymentNotStartedFailure(errorCode: 'X'), en),
        en.payments.notStarted,
      );
      expect(
        paymentFailureMessage(PaymentNotVerifiedFailure(errorCode: 'X'), hi),
        hi.payments.notVerified,
      );
      expect(paymentFailureMessage(NetworkFailure(), hi), hi.common.noInternet);
    });

    test('the server’s words are shown as they are', () {
      expect(
        paymentFailureMessage(
          ServerFailure(errorCode: 'SLOT_TAKEN', message: 'Slot is taken'),
          hi,
        ),
        'Slot is taken',
      );
    });

    test('no usable words from the server: a plain "try again"', () {
      expect(
        paymentFailureMessage(ServerFailure(errorCode: 'INVALID_RESPONSE'), hi),
        hi.payments.somethingWentWrong,
      );
      expect(
        paymentFailureMessage(ServerFailure(errorCode: 'X', message: ' '), en),
        en.payments.somethingWentWrong,
      );
    });
  });

  group('repository', () {
    test(
      'an unreadable checkout answer is "payment could not start"',
      () async {
        final repo = PaymentRepositoryImpl(
          remote: _FailingRemote(
            const ServerException(code: 'INVALID_RESPONSE', status: 0),
          ),
        );
        final res = await repo.checkout(purpose: PaymentPurpose.subscription);
        final f = res.getLeft().toNullable();
        expect(f, isA<PaymentNotStartedFailure>());
        // Still a server failure for callers that check for one.
        expect(f, isA<ServerFailure>());
        expect(f!.message, 'Payment could not start.');
      },
    );

    test('a server error with words keeps them', () async {
      final repo = PaymentRepositoryImpl(
        remote: _FailingRemote(
          const ServerException(code: 'GONE', status: 409, detail: 'Held'),
        ),
      );
      final res = await repo.checkout(purpose: PaymentPurpose.spaBooking);
      final f = res.getLeft().toNullable();
      expect(f, isNot(isA<PaymentNotStartedFailure>()));
      expect(f, isA<ServerFailure>());
      expect(f!.message, 'Held');
    });

    test('an unreadable verify answer is "could not be verified"', () async {
      final repo = PaymentRepositoryImpl(
        remote: _FailingRemote(
          const ServerException(code: 'INVALID_RESPONSE', status: 0),
        ),
      );
      final res = await repo.verify(
        razorpayOrderId: 'o',
        razorpayPaymentId: 'p',
        razorpaySignature: 's',
      );
      expect(res.getLeft().toNullable(), isA<PaymentNotVerifiedFailure>());
    });

    test('no connection is a network failure', () async {
      final repo = PaymentRepositoryImpl(
        remote: _FailingRemote(const ConnectionException('offline')),
      );
      final res = await repo.checkout(purpose: PaymentPurpose.eventTicket);
      expect(res.getLeft().toNullable(), isA<NetworkFailure>());
    });
  });
}
