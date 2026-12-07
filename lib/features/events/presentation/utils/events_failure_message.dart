import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/l10n/app_strings.dart';

/// The words for an events list or event page [failure], in the app
/// language. The server's own message is shown as it is (it is written for
/// people); failures the app raises itself get the app's words. Ticket,
/// pass and publishing failures use `paymentFailureMessage` instead.
String eventsFailureMessage(Failure failure, AppStrings words) =>
    switch (failure) {
      NetworkFailure() => words.common.noInternet,
      // No usable answer, so no server words to show.
      ServerFailure(errorCode: 'INVALID_RESPONSE') =>
        words.common.somethingBroke,
      _ when failure.message.trim().isEmpty => words.common.somethingBroke,
      _ => failure.message,
    };
