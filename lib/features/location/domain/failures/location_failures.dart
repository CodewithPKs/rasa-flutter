import 'package:rasa/core/app/failure.dart';

// The words on screen for these come from `LocationStrings`
// (`locationFailureMessage`); the messages here are only defaults for logs.

/// The user said no to location (or blocked it for good).
class LocationPermissionFailure extends Failure {
  LocationPermissionFailure({this.permanently = false})
    : super(
        message: permanently
            ? 'Location permission is blocked for good.'
            : 'Location permission was denied.',
      );
  final bool permanently;
}

/// Phone's location (GPS) is switched off.
class LocationServiceOffFailure extends Failure {
  LocationServiceOffFailure()
    : super(message: 'Location services are switched off.');
}

/// Couldn't get a fix in time.
class LocationUnavailableFailure extends Failure {
  LocationUnavailableFailure()
    : super(message: 'Could not get a location fix in time.');
}
