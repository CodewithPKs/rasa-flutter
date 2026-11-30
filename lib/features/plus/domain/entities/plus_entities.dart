import 'package:equatable/equatable.dart';

class PlusPlan extends Equatable {
  const PlusPlan({
    required this.plan,
    required this.priceMinor,
    required this.days,
    required this.label,
  });
  final String plan; // monthly | quarterly | yearly
  final int priceMinor;
  final int days;
  final String label;
  @override
  List<Object?> get props => [plan, priceMinor, days];
}

/// A couple-stay offer. Static catalogue (no backend yet).
class Stay extends Equatable {
  const Stay({
    required this.name,
    required this.area,
    required this.city,
    required this.wasMinor,
    required this.nowMinor,
    required this.rating,
    required this.photoUrl,
  });
  final String name;
  final String area;

  /// The Rasa city this stay is listed under (getaways list under the
  /// nearest city).
  final String city;
  final int wasMinor;
  final int nowMinor;
  final double rating;
  final String photoUrl;
  @override
  List<Object?> get props => [name, area, city, nowMinor];
}

/// Partner couple stays. Empty until real hotels sign up — the app shows
/// "coming soon" instead of made-up listings.
const kRasaStays = <Stay>[];

/// Stays for [city] first, then the rest — so every city sees something.
List<Stay> staysFor(String city) => [
  ...kRasaStays.where((s) => s.city == city),
  ...kRasaStays.where((s) => s.city != city),
];
