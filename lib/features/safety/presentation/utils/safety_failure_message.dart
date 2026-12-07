import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/l10n/app_strings.dart';

import '../../domain/failures/safety_failures.dart';

/// The words for a safety [failure], in the app language. The server's own
/// message is shown as it is (it is written for people); failures the app
/// raises itself get the app's words.
String safetyFailureMessage(Failure failure, AppStrings words) =>
    switch (failure) {
      NetworkFailure() => words.common.noInternet,
      ContactsPermissionFailure() => words.safety.contactsPermissionOff,
      NoContactsFailure() => words.safety.noContactNumbers,
      // No usable answer, so no server words to show.
      ServerFailure(errorCode: 'INVALID_RESPONSE') =>
        words.common.somethingBroke,
      _ => failure.message,
    };
