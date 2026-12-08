import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/app/failure.dart';

import '../../../domain/entities/door_entities.dart';
import '../../../domain/usecases/door_usecases.dart';

part 'door_event.dart';
part 'door_state.dart';

/// The door of one event: one typed code at a time.
class DoorBloc extends Bloc<DoorEvent, DoorState> {
  DoorBloc({required CheckInTicket checkIn})
    : _checkIn = checkIn,
      super(const DoorState()) {
    on<DoorOpened>(
      (e, emit) => emit(
        DoorState(
          eventId: e.event.id,
          sold: e.event.sold,
          checkedIn: e.event.checkedIn,
        ),
      ),
    );
    on<DoorCodeSubmitted>(_onSubmitted);
  }

  final CheckInTicket _checkIn;

  Future<void> _onSubmitted(
    DoorCodeSubmitted event,
    Emitter<DoorState> emit,
  ) async {
    if (state.checking) return;
    emit(state.copyWith(checking: true));
    final res = await _checkIn(
      CheckInParams(eventId: state.eventId, code: event.code),
    );
    res.match(
      (f) => emit(
        state.copyWith(
          checking: false,
          admission: () => null,
          failure: () => f,
          tick: state.tick + 1,
        ),
      ),
      (a) => emit(
        state.copyWith(
          checking: false,
          sold: a.sold,
          checkedIn: a.checkedIn,
          admission: () => a,
          failure: () => null,
          tick: state.tick + 1,
        ),
      ),
    );
  }
}
