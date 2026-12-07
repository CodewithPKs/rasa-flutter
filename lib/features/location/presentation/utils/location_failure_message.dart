import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/l10n/app_strings.dart';

import '../../domain/failures/location_failures.dart';

/// The words for a location failure, in the app language.
String locationFailureMessage(Failure failure, AppStrings l10n) =>
    switch (failure) {
      LocationPermissionFailure(permanently: true) =>
        l10n.location.permissionBlocked,
      LocationPermissionFailure() => l10n.location.permissionDenied,
      LocationServiceOffFailure() => l10n.location.locationOff,
      LocationUnavailableFailure() => l10n.location.locationUnavailable,
      NetworkFailure() => l10n.common.noInternet,
      _ when failure.message.trim().isEmpty => l10n.common.somethingBroke,
      _ => failure.message,
    };
