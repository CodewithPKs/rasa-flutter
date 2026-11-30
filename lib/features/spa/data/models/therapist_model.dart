import '../../domain/entities/spa_detail.dart';

/// A therapist as `GET /spas/:id` lists them (public fields only).
class TherapistModel {
  const TherapistModel({
    required this.name,
    required this.gender,
    this.photo = '',
    this.languages = const [],
    this.specialities = const [],
    this.experienceYears = 0,
  });

  final String name;
  final String gender;
  final String photo;
  final List<String> languages;
  final List<String> specialities;
  final int experienceYears;

  static List<String> _strings(Object? v) =>
      (v as List<dynamic>? ?? const []).map((e) => e.toString()).toList();

  factory TherapistModel.fromJson(Map<String, dynamic> json) => TherapistModel(
    name: (json['name'] ?? '').toString(),
    gender: (json['gender'] ?? '').toString(),
    photo: (json['photo'] ?? '').toString(),
    languages: _strings(json['languages']),
    specialities: _strings(json['specialities']),
    experienceYears: (json['experienceYears'] as num? ?? 0).toInt(),
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    'gender': gender,
    'photo': photo,
    'languages': languages,
    'specialities': specialities,
    'experienceYears': experienceYears,
  };

  factory TherapistModel.fromEntity(Therapist e) => TherapistModel(
    name: e.name,
    gender: e.gender,
    photo: e.photo,
    languages: e.languages,
    specialities: e.specialities,
    experienceYears: e.experienceYears,
  );

  Therapist toEntity() => Therapist(
    name: name,
    gender: gender,
    photo: photo,
    languages: languages,
    specialities: specialities,
    experienceYears: experienceYears,
  );
}
