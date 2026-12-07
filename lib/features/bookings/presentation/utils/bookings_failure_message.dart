import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/l10n/app_strings.dart';

/// The words for a failure loading My bookings, in the app language. The
/// server's own message is shown as it is (it is written for people);
/// failures the app raises itself get the app's words. A failed cancel uses
/// `paymentFailureMessage`, since it is about a refund.
String bookingsFailureMessage(Failure failure, AppStrings words) =>
    switch (failure) {
      NetworkFailure() => words.common.noInternet,
      // No usable answer, so no server words to show.
      ServerFailure(errorCode: 'INVALID_RESPONSE') =>
        words.common.somethingBroke,
      _ when failure.message.trim().isEmpty => words.common.somethingBroke,
      _ => failure.message,
    };
