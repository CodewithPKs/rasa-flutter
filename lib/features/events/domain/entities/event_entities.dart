import 'package:equatable/equatable.dart';

class Event extends Equatable {
  const Event({
    required this.id,
    required this.title,
    required this.description,
    required this.city,
    required this.venue,
    required this.lng,
    required this.lat,
    required this.startAt,
    required this.priceMinor,
    required this.capacity,
    required this.ticketsSold,
    required this.photos,
    required this.houseRules,
    required this.minAge,
    required this.maxAge,
    required this.nearbyEnabled,
  });

  final String id;
  final String title;
  final String description;
  final String city;
  final String venue;
  final double lng;
  final double lat;
  final DateTime startAt;
  final int priceMinor;
  final int capacity;
  final int ticketsSold;
  final List<String> photos;
  final List<String> houseRules;
  final int minAge;
  final int maxAge;
  final bool nearbyEnabled;

  String? get firstPhoto => photos.isEmpty ? null : photos.first;

  @override
  List<Object?> get props => [id, title, startAt, priceMinor];
}

class Ticket extends Equatable {
  const Ticket({
    required this.id,
    required this.code,
    required this.status,
    required this.totalMinor,
  });
  final String id;
  final String code;
  final String status;
  final int totalMinor;
  @override
  List<Object?> get props => [id, code, status];
}

class NearbyPerson extends Equatable {
  const NearbyPerson({
    required this.name,
    required this.distanceMeters,
    this.job = '',
    this.photo,
  });
  final String name;
  final int distanceMeters;
  final String job;
  final String? photo;
  @override
  List<Object?> get props => [name, distanceMeters];
}
