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
    Emitter<SpaListState> emit,
  ) async {
    emit(state.copyWith(status: SpaListStatus.loading, failure: () => null));
    final result = await _browseSpas(
      BrowseSpasParams(city: city, query: query),
    );
    result.match(
      (failure) => emit(
        state.copyWith(status: SpaListStatus.failure, failure: () => failure),
      ),
      (spas) => emit(state.copyWith(status: SpaListStatus.success, spas: spas)),
    );
  }

  Future<void> _onRequested(
    SpaListRequested event,
    Emitter<SpaListState> emit,
  ) {
    return _load(event.city, state.query, emit);
  }

  Future<void> _onQueryChanged(
    SpaListQueryChanged event,
    Emitter<SpaListState> emit,
  ) {
    emit(state.copyWith(query: event.query));
    return _load(event.city, event.query, emit);
  }
}
