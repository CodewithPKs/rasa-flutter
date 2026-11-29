part of 'events_list_bloc.dart';

sealed class EventsListEvent {
  const EventsListEvent();
}

class EventsRequested extends EventsListEvent {
  const EventsRequested(this.city);
  final String? city;
}

class EventsCityFilterChanged extends EventsListEvent {
  const EventsCityFilterChanged(this.filter); // 'All' | 'Indore' | 'Bhopal'
  final String filter;
}
