import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/app/failure.dart';

import '../../domain/entities/event_entities.dart';
import '../../domain/usecases/events_usecases.dart';

part 'events_list_event.dart';
part 'events_list_state.dart';

class EventsListBloc extends Bloc<EventsListEvent, EventsListState> {
  EventsListBloc({required BrowseEvents browseEvents})
    : _browse = browseEvents,
      super(const EventsListState()) {
    on<EventsRequested>(_onRequested);
    on<EventsCityFilterChanged>(_onCity);
  }

  final BrowseEvents _browse;

  Future<void> _load(
    String? city,
    double? lng,
    double? lat,
    Emitter<EventsListState> emit,
  ) async {
    emit(state.copyWith(status: EventsListStatus.loading));
    final res = await _browse(
      BrowseEventsParams(city: city, lng: lng, lat: lat),
    );
    res.match(
      (f) => emit(
        state.copyWith(status: EventsListStatus.failure, failure: () => f),
      ),
      (list) =>
          emit(state.copyWith(status: EventsListStatus.ready, events: list)),
    );
  }

  Future<void> _onRequested(EventsRequested e, Emitter<EventsListState> emit) {
    emit(state.copyWith(filter: e.city ?? allCitiesFilter));
    return _load(e.city, e.lng, e.lat, emit);
  }

  Future<void> _onCity(
    EventsCityFilterChanged e,
    Emitter<EventsListState> emit,
  ) {
    emit(state.copyWith(filter: e.filter));
    final all = e.filter == allCitiesFilter;
    return _load(
      all ? null : e.filter,
      all ? null : e.lng,
      all ? null : e.lat,
      emit,
    );
  }
}
