import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/services/external_actions.dart';
import 'package:rasa/core/usecases/usecase.dart';

import '../../../domain/entities/stay_entities.dart';
import '../../../domain/usecases/stays_usecases.dart';

part 'trips_event.dart';
part 'trips_state.dart';

/// My trips (list) and one trip (detail): cancel, call the host, directions.
class TripsBloc extends Bloc<TripsEvent, TripsState> {
  TripsBloc({
    required GetTrips getTrips,
    required GetTrip getTrip,
    required CancelTrip cancelTrip,
    required ExternalActions actions,
  }) : _getTrips = getTrips,
       _getTrip = getTrip,
       _cancel = cancelTrip,
       _actions = actions,
       super(const TripsState()) {
    on<TripsOpened>(_onList);
    on<TripOpened>(_onOne);
    on<TripCancelPressed>(_onCancel);
    on<TripCallHostPressed>((e, emit) async {
      final phone = state.trip?.host?.phone ?? '';
      if (phone.isEmpty || !await _actions.call('+$phone')) {
        emit(
          state.copyWith(
            notice: TripsNotice.dialerFailed,
            noticeFailure: () => null,
            tick: state.tick + 1,
          ),
        );
      }
    });
    on<TripDirectionsPressed>((e, emit) async {
      final t = state.trip;
      if (t?.lat == null || t?.lng == null) return;
      final ok = await _actions.openUrl(
        'https://www.google.com/maps/dir/?api=1&destination=${t!.lat},${t.lng}',
      );
      if (!ok) {
        emit(
          state.copyWith(
            notice: TripsNotice.mapsFailed,
            noticeFailure: () => null,
            tick: state.tick + 1,
          ),
        );
      }
    });
  }

  final GetTrips _getTrips;
  final GetTrip _getTrip;
  final CancelTrip _cancel;
  final ExternalActions _actions;

  Future<void> _onList(TripsOpened e, Emitter<TripsState> emit) async {
    emit(state.copyWith(status: TripsStatus.loading));
    final res = await _getTrips(const NoParams());
    res.match(
      (f) =>
          emit(state.copyWith(status: TripsStatus.failure, failure: () => f)),
      (list) => emit(
        state.copyWith(
          status: TripsStatus.ready,
          trips: list,
          failure: () => null,
        ),
      ),
    );
  }

  Future<void> _onOne(TripOpened e, Emitter<TripsState> emit) async {
    if (e.initial != null) {
      emit(state.copyWith(status: TripsStatus.ready, trip: () => e.initial));
    } else {
      emit(state.copyWith(status: TripsStatus.loading));
    }
    final res = await _getTrip(e.tripId);
    res.match(
      (f) => emit(
        e.initial == null
            ? state.copyWith(status: TripsStatus.failure, failure: () => f)
            : state,
      ),
      (t) => emit(state.copyWith(status: TripsStatus.ready, trip: () => t)),
    );
  }

  Future<void> _onCancel(TripCancelPressed e, Emitter<TripsState> emit) async {
    final t = state.trip;
    if (t == null || state.busy) return;
    emit(state.copyWith(busy: true));
    final res = await _cancel(ReasonParams(t.id, e.reason));
    res.match(
      (f) => emit(
        state.copyWith(
          busy: false,
          notice: TripsNotice.cancelFailed,
          noticeFailure: () => f,
          tick: state.tick + 1,
        ),
      ),
      (updated) => emit(
        state.copyWith(
          busy: false,
          trip: () => updated,
          notice: TripsNotice.cancelled,
          noticeFailure: () => null,
          tick: state.tick + 1,
        ),
      ),
    );
  }
}
