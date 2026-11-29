import '../../domain/entities/spa.dart';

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
  final List<String> amenities;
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
      ratingAvg: (json['ratingAvg'] as num? ?? 0).toDouble(),
      ratingCount: (json['ratingCount'] as num? ?? 0).toInt(),
      licenceNo: (json['licenceNo'] ?? '').toString(),
      amenities: (json['amenities'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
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
    'ratingAvg': ratingAvg,
    'ratingCount': ratingCount,
    'licenceNo': licenceNo,
    'amenities': amenities,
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
    ratingAvg: e.ratingAvg,
    ratingCount: e.ratingCount,
    licenceNo: e.licenceNo,
    amenities: e.amenities,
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
    ratingAvg: ratingAvg,
    ratingCount: ratingCount,
    licenceNo: licenceNo,
    amenities: amenities,
    distanceMeters: distanceMeters,
  );
}
