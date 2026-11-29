part of 'location_bloc.dart';

sealed class LocationEvent {
  const LocationEvent();
}

/// Restore the saved location at launch.
class LocationStarted extends LocationEvent {
  const LocationStarted();
}

/// "Use my location" — ask permission and read the GPS.
class LocationDetectRequested extends LocationEvent {
  const LocationDetectRequested();
}

/// The user picked a city by hand (onboarding or the switcher).
class LocationCityChosen extends LocationEvent {
  const LocationCityChosen(this.city);
  final RasaCity city;
}
