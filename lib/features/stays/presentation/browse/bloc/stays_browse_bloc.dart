import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/app/failure.dart';

import '../../../domain/entities/stay_entities.dart';
import '../../../domain/usecases/stays_usecases.dart';

part 'stays_browse_event.dart';
part 'stays_browse_state.dart';

/// Homes near where the user is browsing, nearest first; dates and guests
/// narrow it to places free for that stay.
class StaysBrowseBloc extends Bloc<StaysBrowseEvent, StaysBrowseState> {
  StaysBrowseBloc({required BrowseStays browseStays})
    : _browse = browseStays,
      super(const StaysBrowseState()) {
    on<StaysBrowseOpened>(
      (e, emit) => _load(
        emit,
        StaySearch(
          lat: e.lat,
          lng: e.lng,
          city: e.city,
          guests: state.search.guests,
        ),
      ),
    );
    on<StaysDatesChanged>(
      (e, emit) => _load(
        emit,
        StaySearch(
          lat: state.search.lat,
          lng: state.search.lng,
          city: state.search.city,
          checkIn: e.checkIn,
          checkOut: e.checkOut,
          guests: state.search.guests,
          coupleFriendly: state.search.coupleFriendly,
          kind: state.search.kind,
        ),
      ),
    );
    on<StaysGuestsChanged>(
      (e, emit) => _load(
        emit,
        StaySearch(
          lat: state.search.lat,
          lng: state.search.lng,
          city: state.search.city,
          checkIn: state.search.checkIn,
          checkOut: state.search.checkOut,
          guests: e.guests.clamp(1, 16),
          coupleFriendly: state.search.coupleFriendly,
          kind: state.search.kind,
        ),
      ),
    );
    on<StaysFilterChanged>(
      (e, emit) => _load(
        emit,
        StaySearch(
          lat: state.search.lat,
          lng: state.search.lng,
          city: state.search.city,
          checkIn: state.search.checkIn,
          checkOut: state.search.checkOut,
          guests: state.search.guests,
          coupleFriendly: e.coupleFriendly,
          kind: e.kind,
        ),
      ),
    );
    on<StaysRefreshed>((e, emit) => _load(emit, state.search));
  }

  final BrowseStays _browse;

  Future<void> _load(Emitter<StaysBrowseState> emit, StaySearch search) async {
    emit(state.copyWith(status: StaysBrowseStatus.loading, search: search));
    final res = await _browse(search);
    res.match(
      (f) => emit(
        state.copyWith(status: StaysBrowseStatus.failure, failure: () => f),
      ),
      (list) => emit(
        state.copyWith(
          status: StaysBrowseStatus.ready,
          stays: list,
          failure: () => null,
        ),
      ),
    );
  }
}
