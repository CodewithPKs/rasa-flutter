part of 'events_list_bloc.dart';

sealed class EventsListEvent {
  const EventsListEvent();
}

/// Load events for a city (nearest first when coordinates are known).
class EventsRequested extends EventsListEvent {
  const EventsRequested(this.city, {this.lng, this.lat});
  final String? city;
  final double? lng;
  final double? lat;
}

/// A city chip was tapped ([allCitiesFilter] or a city name).
class EventsCityFilterChanged extends EventsListEvent {
  const EventsCityFilterChanged(this.filter, {this.lng, this.lat});
  final String filter;
  final double? lng;
  final double? lat;
}
