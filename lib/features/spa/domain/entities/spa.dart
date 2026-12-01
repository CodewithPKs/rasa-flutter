import 'package:equatable/equatable.dart';

/// One day of a spa's weekly opening hours, as the owner set them in the
/// partner desk. [weekday] follows the API: 0 = Sunday … 6 = Saturday.
class SpaHours extends Equatable {
  const SpaHours({
    required this.weekday,
    required this.open,
    required this.close,
    this.closed = false,
  });

  final int weekday;

  /// 24-hour 'HH:mm'.
  final String open;
  final String close;
  final bool closed;

  @override
  List<Object?> get props => [weekday, open, close, closed];
}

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
    this.licenceVerified = false,
    required this.ratingAvg,
    required this.ratingCount,
    required this.licenceNo,
    this.amenities = const [],
    this.workingHours = const [],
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

  /// Head office checked the licence document (the "Licensed ✓" badge).
  final bool licenceVerified;
  final double ratingAvg;
  final int ratingCount;
  final String licenceNo;

  /// Facilities the spa switched on in the partner desk (Steam, Parking…).
  final List<String> amenities;

  /// Weekly opening hours; empty when the spa hasn't set any.
  final List<SpaHours> workingHours;
  final double? distanceMeters;

  String? get firstPhoto => photos.isNotEmpty ? photos.first : null;

  double? get distanceKm =>
      distanceMeters == null ? null : (distanceMeters! / 1000);

  @override
  List<Object?> get props => [
    id,
    name,
    description,
    city,
    area,
    addressLine,
    photos,
    homeVisitAvailable,
    coupleFriendly,
    licenceVerified,
    ratingAvg,
    ratingCount,
    licenceNo,
    amenities,
    workingHours,
    distanceMeters,
  ];
}
