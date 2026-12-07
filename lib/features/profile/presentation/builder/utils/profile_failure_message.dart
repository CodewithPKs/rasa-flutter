import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/l10n/app_strings.dart';

import '../../../domain/failures/profile_failures.dart';

/// The words for a profile builder failure, in the app language. A server
/// error with its own message shows that message as it is.
String profileFailureMessage(
  Failure failure,
  AppStrings l10n,
) => switch (failure) {
  ProfileBasicsMissingFailure() => l10n.profile.basicsFirst,
  // The photo storage turned the picture down (not the Rasa API).
  ServerFailure(errorCode: 'upload_failed') => l10n.profile.photoUploadFailed,
  NetworkFailure() => l10n.common.noInternet,
  // The answer had no usable body, so there is no server message.
  ServerFailure(errorCode: 'INVALID_RESPONSE') => l10n.common.somethingBroke,
  _ when failure.message.trim().isEmpty => l10n.common.somethingBroke,
  _ => failure.message,
};
