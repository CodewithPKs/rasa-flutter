import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/usecases/usecase.dart';

import '../../domain/entities/saved_place.dart';
import '../../domain/usecases/saved_usecases.dart';

part 'saved_event.dart';
part 'saved_state.dart';

/// The places the user saved or opened. One app-wide instance, so every
/// heart shows the same thing.
class SavedBloc extends Bloc<SavedEvent, SavedState> {
  SavedBloc({
    required GetSavedPlaces getPlaces,
    required ToggleSavedPlace toggle,
    required RememberPlace remember,
  }) : _getPlaces = getPlaces,
       _toggle = toggle,
       _remember = remember,
       super(const SavedState()) {
    // One at a time, so two quick taps never write over each other.
    on<SavedEvent>(
      _onEvent,
      transformer: (events, mapper) => events.asyncExpand(mapper),
    );
  }

  final GetSavedPlaces _getPlaces;
  final ToggleSavedPlace _toggle;
  final RememberPlace _remember;

  Future<void> _onEvent(SavedEvent event, Emitter<SavedState> emit) async {
    final Either<Failure, PlaceShelf> result = switch (event) {
      SavedStarted() => await _getPlaces(const NoParams()),
      SavedToggled(:final place) => await _toggle(place),
      PlaceOpened(:final place) => await _remember(place),
    };
    result.match((_) {}, (shelf) => emit(state.copyWith(shelf: shelf)));
  }
}
