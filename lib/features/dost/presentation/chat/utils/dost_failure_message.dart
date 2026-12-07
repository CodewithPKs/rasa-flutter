import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/l10n/app_strings.dart';

import '../../../domain/failures/dost_failures.dart';

/// What the chat says when a message could not be sent, in the app language.
/// Dost's own refusals (DOST_LIMIT, DOST_RESTING, AI_BUSY, AI_ERROR,
/// DOST_OFF) show the server's words as they are (written for people, in the
/// app language); without them, and for anything else, the chat says it in
/// its own words instead of a raw error.
String dostFailureMessage(Failure failure, AppStrings words) =>
    switch (failure) {
      DostFailure(serverMessage: final said?) => said,
      DostLimitFailure() => words.dost.limitReached,
      DostBusyFailure() => words.dost.busy,
      DostOffFailure() => words.dost.switchedOff,
      NetworkFailure() => words.dost.offline,
      _ => words.dost.sendFailed,
    };
