import 'package:rasa/core/app/failure.dart';

/// The user said no to location (or blocked it for good).
class LocationPermissionFailure extends Failure {
  LocationPermissionFailure({this.permanently = false})
    : super(
        message: permanently
            ? 'Location is blocked for Rasa — enable it in Settings, or pick your city below.'
            : 'No worries — pick your city below 👇',
      );
  final bool permanently;
}

/// Phone's location (GPS) is switched off.
class LocationServiceOffFailure extends Failure {
  LocationServiceOffFailure()
    : super(
        message:
            'Phone ka location off hai — turn it on, ya city pick kar lo 👇',
      );
}

/// Couldn't get a fix in time.
class LocationUnavailableFailure extends Failure {
  LocationUnavailableFailure()
    : super(message: 'Location nahi mil paayi — city pick kar lo 👇');
}
