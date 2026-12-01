import '../../domain/entities/spa.dart';
import 'spa_hours_model.dart';

class SpaModel {
  const SpaModel({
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
  final bool licenceVerified;
  final double ratingAvg;
  final int ratingCount;
  final String licenceNo;
  final List<String> amenities;
  final List<SpaHoursModel> workingHours;
  final double? distanceMeters;

  factory SpaModel.fromJson(Map<String, dynamic> json) {
    return SpaModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      city: (json['city'] ?? '').toString(),
      area: (json['area'] ?? '').toString(),
      addressLine: (json['addressLine'] ?? '').toString(),
      photos: (json['photos'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
      homeVisitAvailable: json['homeVisitAvailable'] == true,
      coupleFriendly: json['coupleFriendly'] == true,
      licenceVerified: json['licenceVerified'] == true,
      ratingAvg: (json['ratingAvg'] as num? ?? 0).toDouble(),
      ratingCount: (json['ratingCount'] as num? ?? 0).toInt(),
      licenceNo: (json['licenceNo'] ?? '').toString(),
      amenities: (json['amenities'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
      workingHours: (json['workingHours'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(SpaHoursModel.fromJson)
          .toList(),
      distanceMeters: (json['distanceMeters'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
    '_id': id,
    'name': name,
    'description': description,
    'city': city,
    'area': area,
    'addressLine': addressLine,
    'photos': photos,
    'homeVisitAvailable': homeVisitAvailable,
    'coupleFriendly': coupleFriendly,
    'licenceVerified': licenceVerified,
    'ratingAvg': ratingAvg,
    'ratingCount': ratingCount,
    'licenceNo': licenceNo,
    'amenities': amenities,
    'workingHours': workingHours.map((h) => h.toJson()).toList(),
    if (distanceMeters != null) 'distanceMeters': distanceMeters,
  };

  factory SpaModel.fromEntity(Spa e) => SpaModel(
    id: e.id,
    name: e.name,
    description: e.description,
    city: e.city,
    area: e.area,
    addressLine: e.addressLine,
    photos: e.photos,
    homeVisitAvailable: e.homeVisitAvailable,
    coupleFriendly: e.coupleFriendly,
    licenceVerified: e.licenceVerified,
    ratingAvg: e.ratingAvg,
    ratingCount: e.ratingCount,
    licenceNo: e.licenceNo,
    amenities: e.amenities,
    workingHours: e.workingHours.map(SpaHoursModel.fromEntity).toList(),
    distanceMeters: e.distanceMeters,
  );

  Spa toEntity() => Spa(
    id: id,
    name: name,
    description: description,
    city: city,
    area: area,
    addressLine: addressLine,
    photos: photos,
    homeVisitAvailable: homeVisitAvailable,
    coupleFriendly: coupleFriendly,
    licenceVerified: licenceVerified,
    ratingAvg: ratingAvg,
    ratingCount: ratingCount,
    licenceNo: licenceNo,
    amenities: amenities,
    workingHours: workingHours.map((h) => h.toEntity()).toList(),
    distanceMeters: distanceMeters,
  );
}
