import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/app/failure.dart';

import '../../domain/entities/event_entities.dart';
import '../../domain/usecases/events_usecases.dart';

part 'nearby_event.dart';
part 'nearby_state.dart';

class NearbyBloc extends Bloc<NearbyEvent, NearbyState> {
  NearbyBloc({
    required EnableNearby enable,
    required DisableNearby disable,
    required GetNearby getNearby,
  }) : _enable = enable,
       _disable = disable,
       _getNearby = getNearby,
       super(const NearbyState()) {
    on<NearbyToggled>(_onToggled);
  }

  final EnableNearby _enable;
  final DisableNearby _disable;
  final GetNearby _getNearby;

  Future<void> _onToggled(NearbyToggled e, Emitter<NearbyState> emit) async {
    if (state.on) {
      await _disable(e.eventId);
      emit(state.copyWith(on: false, people: const []));
      return;
    }
    emit(state.copyWith(loading: true));
    final res = await _enable(
      EnableNearbyParams(eventId: e.eventId, lng: e.lng, lat: e.lat),
    );
    await res.match(
      (f) async => emit(
        state.copyWith(loading: false, failure: () => f, tick: state.tick + 1),
      ),
      (_) async {
        final people = await _getNearby(e.eventId);
        emit(
          state.copyWith(
            loading: false,
            on: true,
            people: people.getOrElse((_) => const []),
          ),
        );
      },
    );
  }
}
