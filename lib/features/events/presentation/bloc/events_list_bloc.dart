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

  Future<void> _load(String? city, Emitter<EventsListState> emit) async {
    emit(state.copyWith(status: EventsListStatus.loading));
    final res = await _browse(city);
    res.match(
      (f) => emit(
        state.copyWith(status: EventsListStatus.failure, failure: () => f),
      ),
      (list) =>
          emit(state.copyWith(status: EventsListStatus.ready, events: list)),
    );
  }

  Future<void> _onRequested(EventsRequested e, Emitter<EventsListState> emit) =>
      _load(e.city, emit);

  Future<void> _onCity(
    EventsCityFilterChanged e,
    Emitter<EventsListState> emit,
  ) {
    emit(state.copyWith(filter: e.filter));
    return _load(e.filter == 'All' ? null : e.filter, emit);
  }
}
