import 'package:equatable/equatable.dart';

/// A licensed spa/salon venue as shown in the customer app.
class Spa extends Equatable {
  const Spa({
    required this.id,
    required this.name,
    required this.description,
    required this.city,
    required this.area,
    required this.addressLine,
    required this.photos,
    required this.homeVisitAvailable,
    required this.coupleFriendly,
    required this.ratingAvg,
    required this.ratingCount,
    required this.licenceNo,
    this.amenities = const [],
    this.distanceMeters,
  });

  final String id;
  final String name;
  final String description;
  final String city;
  final String area;
  final String addressLine;
  final List<String> photos;
  final bool homeVisitAvailable;
  final bool coupleFriendly;
  final double ratingAvg;
  final int ratingCount;
  final String licenceNo;

  /// Facilities the spa switched on in the partner desk (Steam, Parking…).
  final List<String> amenities;
  final double? distanceMeters;

  String? get firstPhoto => photos.isNotEmpty ? photos.first : null;

  double? get distanceKm =>
      distanceMeters == null ? null : (distanceMeters! / 1000);

  @override
  List<Object?> get props => [id, name, area, city, ratingAvg, distanceMeters];
}
