import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/usecases/usecase.dart';

import '../../../domain/entities/door_entities.dart';
import '../../../domain/usecases/door_usecases.dart';

part 'hosted_events_event.dart';
part 'hosted_events_state.dart';

/// "Your events": what the signed-in person hosts.
class HostedEventsBloc extends Bloc<HostedEventsEvent, HostedEventsState> {
  HostedEventsBloc({required GetHostedEvents getHostedEvents})
    : _get = getHostedEvents,
      super(const HostedEventsState()) {
    on<HostedEventsRequested>(_onRequested);
  }

  final GetHostedEvents _get;

  Future<void> _onRequested(
    HostedEventsRequested event,
    Emitter<HostedEventsState> emit,
  ) async {
    final res = await _get(const NoParams());
    res.match(
      // A list already on screen stays there.
      (f) => emit(
        state.status == HostedEventsStatus.ready
            ? state.copyWith(refreshes: state.refreshes + 1)
            : state.copyWith(
                status: HostedEventsStatus.failure,
                failure: () => f,
                refreshes: state.refreshes + 1,
              ),
      ),
      (list) => emit(
        state.copyWith(
          status: HostedEventsStatus.ready,
          events: list,
          failure: () => null,
          refreshes: state.refreshes + 1,
        ),
      ),
    );
  }
}
