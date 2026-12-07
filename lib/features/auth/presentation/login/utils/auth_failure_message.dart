import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/l10n/app_strings.dart';

import '../../../domain/failures/auth_failures.dart';

/// The words for an auth failure, in the app language. The failures the app
/// knows get our own plain words; any other server error shows the server's
/// message as it is.
String authFailureMessage(Failure failure, AppStrings l10n) =>
    switch (failure) {
      InvalidOtpFailure() => l10n.auth.codeWrongOrExpired,
      AgeConfirmationRequiredFailure() => l10n.auth.confirmAgeFirst,
      OtpRateLimitedFailure() => l10n.auth.tooManyAttempts,
      NetworkFailure() => l10n.common.noInternet,
      // The answer had no usable body, so there is no server message.
      ServerFailure(errorCode: 'INVALID_RESPONSE') =>
        l10n.common.somethingBroke,
      _ when failure.message.trim().isEmpty => l10n.common.somethingBroke,
      _ => failure.message,
    };
