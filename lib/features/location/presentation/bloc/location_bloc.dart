import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/usecases/usecase.dart';

import '../../domain/entities/user_location.dart';
import '../../domain/usecases/location_usecases.dart';

part 'location_event.dart';
part 'location_state.dart';

/// App-wide browsing location. Restored at launch; set at signup (GPS or a
/// city pick); changed any time from the location switcher. Every feed reads it.
class LocationBloc extends Bloc<LocationEvent, LocationState> {
  LocationBloc({
    required GetSavedLocation getSaved,
    required DetectLocation detect,
    required SaveLocation save,
  }) : _getSaved = getSaved,
       _detect = detect,
       _save = save,
       super(const LocationState()) {
    on<LocationStarted>(_onStarted);
    on<LocationDetectRequested>(_onDetect);
    on<LocationCityChosen>(_onCity);
  }

  final GetSavedLocation _getSaved;
  final DetectLocation _detect;
  final SaveLocation _save;

  Future<void> _onStarted(
    LocationStarted e,
    Emitter<LocationState> emit,
  ) async {
    final res = await _getSaved(const NoParams());
    final saved = res.getOrElse((_) => null);
    emit(
      state.copyWith(
        status: saved == null ? LocationStatus.none : LocationStatus.ready,
        location: () => saved,
      ),
    );
  }

  Future<void> _onDetect(
    LocationDetectRequested e,
    Emitter<LocationState> emit,
  ) async {
    emit(state.copyWith(detecting: true));
    final res = await _detect(const NoParams());
    await res.match(
      (f) async => emit(
        state.copyWith(
          detecting: false,
          failure: () => f,
          tick: state.tick + 1,
        ),
      ),
      (loc) async {
        await _save(loc);
        emit(
          state.copyWith(
            detecting: false,
            status: LocationStatus.ready,
            location: () => loc,
            failure: () => null,
            tick: state.tick + 1,
          ),
        );
      },
    );
  }

  Future<void> _onCity(
    LocationCityChosen e,
    Emitter<LocationState> emit,
  ) async {
    final loc = UserLocation.ofCity(e.city);
    await _save(loc);
    emit(
      state.copyWith(
        status: LocationStatus.ready,
        location: () => loc,
        failure: () => null,
        tick: state.tick + 1,
      ),
    );
  }
}
