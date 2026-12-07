part of 'events_list_bloc.dart';

enum EventsListStatus { initial, loading, ready, failure }

/// The filter value meaning "every city". It is a code, never shown: the
/// page labels its chip in the app language.
const allCitiesFilter = 'All';

class EventsListState extends Equatable {
  const EventsListState({
    this.status = EventsListStatus.initial,
    this.events = const [],
    this.filter = allCitiesFilter,
    this.failure,
  });

  final EventsListStatus status;
  final List<Event> events;
  final String filter;
  final Failure? failure;

  EventsListState copyWith({
    EventsListStatus? status,
    List<Event>? events,
    String? filter,
    Failure? Function()? failure,
  }) {
    return EventsListState(
      status: status ?? this.status,
      events: events ?? this.events,
      filter: filter ?? this.filter,
      failure: failure != null ? failure() : this.failure,
    );
  }

  @override
  List<Object?> get props => [status, events, filter, failure];
}
