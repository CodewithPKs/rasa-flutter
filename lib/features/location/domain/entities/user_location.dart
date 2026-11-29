import 'dart:math' as math;

import 'package:equatable/equatable.dart';

/// A city Rasa knows about. Only [live] cities have spas/events today; the
/// rest are shown as "coming soon" (a waitlist signal for expansion).
class RasaCity extends Equatable {
  const RasaCity(this.name, this.lat, this.lng, {this.live = true});
  final String name;
  final double lat;
  final double lng;
  final bool live;

  @override
  List<Object?> get props => [name];
}

const kRasaCities = <RasaCity>[
  RasaCity('Indore', 22.7196, 75.8577),
  RasaCity('Bhopal', 23.2599, 77.4126),
  RasaCity('Ujjain', 23.1765, 75.7885, live: false),
  RasaCity('Jabalpur', 23.1815, 79.9864, live: false),
  RasaCity('Gwalior', 26.2183, 78.1828, live: false),
  RasaCity('Raipur', 21.2514, 81.6296, live: false),
];

List<RasaCity> get kLiveCities => kRasaCities.where((c) => c.live).toList();

/// Within this distance of a live city we trust the user's GPS for distances.
const double kCoverageKm = 120;

enum LocationSource { gps, manual }

/// Where the user is browsing from. Every feed (spas, rooms, parties) uses it.
class UserLocation extends Equatable {
  const UserLocation({
    required this.city,
    required this.lat,
    required this.lng,
    required this.source,
    this.outsideCoverage = false,
  });

  final String city;
  final double lat;
  final double lng;
  final LocationSource source;

  /// GPS put the user far from every live city — we show the nearest one.
  final bool outsideCoverage;

  bool get isGps => source == LocationSource.gps && !outsideCoverage;

  String get label => isGps ? 'Near you · $city' : city;

  factory UserLocation.ofCity(RasaCity c) => UserLocation(
    city: c.name,
    lat: c.lat,
    lng: c.lng,
    source: LocationSource.manual,
  );

  /// Snap a GPS fix to the nearest live city; keep the exact point when the
  /// user is actually inside coverage (accurate "1.8 km away" distances).
  factory UserLocation.fromGps(double lat, double lng) {
    RasaCity? best;
    var bestKm = double.infinity;
    for (final c in kLiveCities) {
      final km = haversineKm(lat, lng, c.lat, c.lng);
      if (km < bestKm) {
        bestKm = km;
        best = c;
      }
    }
    final city = best ?? kLiveCities.first;
    final inside = bestKm <= kCoverageKm;
    return UserLocation(
      city: city.name,
      lat: inside ? lat : city.lat,
      lng: inside ? lng : city.lng,
      source: LocationSource.gps,
      outsideCoverage: !inside,
    );
  }

  @override
  List<Object?> get props => [city, lat, lng, source, outsideCoverage];
}

double haversineKm(double lat1, double lng1, double lat2, double lng2) {
  const r = 6371.0;
  double rad(double d) => d * math.pi / 180;
  final dLat = rad(lat2 - lat1);
  final dLng = rad(lng2 - lng1);
  final a =
      math.sin(dLat / 2) * math.sin(dLat / 2) +
      math.cos(rad(lat1)) *
          math.cos(rad(lat2)) *
          math.sin(dLng / 2) *
          math.sin(dLng / 2);
  return 2 * r * math.asin(math.sqrt(a));
}
