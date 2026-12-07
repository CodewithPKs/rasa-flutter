import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/l10n/app_strings.dart';

/// The words for a dating failure, in the app language. A server error with
/// its own message (e.g. today's likes are used up) shows it as it is.
String datingFailureMessage(Failure failure, AppStrings l10n) =>
    switch (failure) {
      NetworkFailure() => l10n.common.noInternet,
      // The answer had no usable body, so there is no server message.
      ServerFailure(errorCode: 'INVALID_RESPONSE') =>
        l10n.common.somethingBroke,
      _ when failure.message.trim().isEmpty => l10n.common.somethingBroke,
      _ => failure.message,
    };
