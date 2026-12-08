import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/app/failure.dart';

import '../../domain/entities/spa.dart';
import '../../domain/usecases/browse_spas.dart';

part 'spa_list_event.dart';
part 'spa_list_state.dart';

class SpaListBloc extends Bloc<SpaListEvent, SpaListState> {
  SpaListBloc({required BrowseSpas browseSpas})
    : _browseSpas = browseSpas,
      super(const SpaListState()) {
    on<SpaListRequested>(_onRequested);
    on<SpaListQueryChanged>(_onQueryChanged);
  }

  final BrowseSpas _browseSpas;

  Future<void> _load(
    String city,
    String query,
    double? lng,
    double? lat,
    Emitter<SpaListState> emit,
  ) async {
    emit(state.copyWith(status: SpaListStatus.loading, failure: () => null));
    final result = await _browseSpas(
      BrowseSpasParams(city: city, query: query, lng: lng, lat: lat),
    );
    // A newer search has taken over.
    if (state.query != query) return;
    result.match(
      (failure) => emit(
        state.copyWith(status: SpaListStatus.failure, failure: () => failure),
      ),
      (spas) => emit(state.copyWith(status: SpaListStatus.success, spas: spas)),
    );
  }

  Future<void> _onRequested(SpaListRequested e, Emitter<SpaListState> emit) {
    return _load(e.city, state.query, e.lng, e.lat, emit);
  }

  Future<void> _onQueryChanged(
    SpaListQueryChanged e,
    Emitter<SpaListState> emit,
  ) {
    emit(state.copyWith(query: e.query));
    return _load(e.city, e.query, e.lng, e.lat, emit);
  }
}
