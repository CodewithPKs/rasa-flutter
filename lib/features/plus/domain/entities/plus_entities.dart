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
    required this.wasMinor,
    required this.nowMinor,
    required this.rating,
    required this.photoUrl,
  });
  final String name;
  final String area;
  final int wasMinor;
  final int nowMinor;
  final double rating;
  final String photoUrl;
  @override
  List<Object?> get props => [name, area, nowMinor];
}

const kRasaStays = <Stay>[
  Stay(
    name: 'Lotus Residency',
    area: 'Vijay Nagar, Indore',
    wasMinor: 249900,
    nowMinor: 149900,
    rating: 4.4,
    photoUrl: 'https://codewithpks.github.io/rasa-app/img/room-premium.jpg',
  ),
  Stay(
    name: 'Lakeside Courtyard',
    area: 'Shyamla Hills, Bhopal',
    wasMinor: 299900,
    nowMinor: 179900,
    rating: 4.6,
    photoUrl: 'https://codewithpks.github.io/rasa-app/img/goa-pool.jpg',
  ),
  Stay(
    name: 'Ahilya Heritage Stay',
    area: 'Maheshwar',
    wasMinor: 379900,
    nowMinor: 239900,
    rating: 4.7,
    photoUrl: 'https://codewithpks.github.io/rasa-app/img/resort-night.jpg',
  ),
];
