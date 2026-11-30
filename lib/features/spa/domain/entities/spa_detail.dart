import 'package:equatable/equatable.dart';

import 'spa.dart';

class SpaService extends Equatable {
  const SpaService({
    required this.id,
    required this.name,
    required this.category,
    required this.durationMin,
    required this.priceMinor,
    required this.homeVisitAvailable,
    this.description = '',
  });

  final String id;
  final String name;
  final String category;
  final int durationMin;
  final int priceMinor;
  final bool homeVisitAvailable;
  final String description;

  @override
  List<Object?> get props => [id, name, priceMinor, durationMin];
}

class Therapist extends Equatable {
  const Therapist({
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

  /// What they're best at, as the spa listed it (Swedish, Facial…).
  final List<String> specialities;

  /// 0 when the spa didn't say.
  final int experienceYears;

  @override
  List<Object?> get props => [
    name,
    gender,
    photo,
    languages,
    specialities,
    experienceYears,
  ];
}

class SpaDetail extends Equatable {
  const SpaDetail({
    required this.spa,
    required this.services,
    required this.therapists,
  });

  final Spa spa;
  final List<SpaService> services;
  final List<Therapist> therapists;

  @override
  List<Object?> get props => [spa, services, therapists];
}
