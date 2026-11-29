part of 'spa_list_bloc.dart';

sealed class SpaListEvent {
  const SpaListEvent();
}

/// Load spas for a city, nearest first when coordinates are known.
class SpaListRequested extends SpaListEvent {
  const SpaListRequested(this.city, {this.lng, this.lat});
  final String city;
  final double? lng;
  final double? lat;
}

class SpaListQueryChanged extends SpaListEvent {
  const SpaListQueryChanged({
    required this.city,
    required this.query,
    this.lng,
    this.lat,
  });
  final String city;
  final String query;
  final double? lng;
  final double? lat;
}
