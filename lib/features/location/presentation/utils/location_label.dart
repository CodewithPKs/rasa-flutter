import 'package:rasa/core/l10n/strings/location_strings.dart';

import '../bloc/location_bloc.dart';

/// What the location chip and the Me tab call the browsing location: "Near
/// you · Indore" for a GPS fix inside coverage, otherwise the city's name.
String locationLabel(LocationStrings words, LocationState state) {
  final location = state.location;
  if (location == null) return state.city;
  return location.isGps ? words.nearYou(location.city) : location.city;
}
