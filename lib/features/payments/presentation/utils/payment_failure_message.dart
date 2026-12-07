import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/l10n/app_strings.dart';

import '../../domain/failures/payment_failures.dart';

/// The words for a failure while booking, paying or cancelling, in the app
/// language and in plain words (money is never a joke). Failures the app
/// raises itself (the sheet was closed, the payment was declined, no
/// internet) get the app's words; the server's own message is shown as it
/// is, since it is written for people.
String paymentFailureMessage(Failure failure, AppStrings words) =>
    switch (failure) {
      PaymentCancelledFailure() => words.payments.cancelled,
      PaymentFailedFailure() => words.payments.failed,
      PaymentNotStartedFailure() => words.payments.notStarted,
      PaymentNotVerifiedFailure() => words.payments.notVerified,
      NetworkFailure() => words.common.noInternet,
      // No usable answer, so no server words to show.
      ServerFailure(errorCode: 'INVALID_RESPONSE') =>
        words.payments.somethingWentWrong,
      _ when failure.message.trim().isEmpty =>
        words.payments.somethingWentWrong,
      _ => failure.message,
    };
