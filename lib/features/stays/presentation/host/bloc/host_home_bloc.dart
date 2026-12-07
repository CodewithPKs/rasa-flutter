import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/services/external_actions.dart';
import 'package:rasa/core/usecases/usecase.dart';

import '../../../domain/entities/stay_entities.dart';
import '../../../domain/usecases/stays_usecases.dart';

part 'host_home_event.dart';
part 'host_home_state.dart';

/// "Host your home": verification steps, my listings, my guests, my earnings.
class HostHomeBloc extends Bloc<HostHomeEvent, HostHomeState> {
  HostHomeBloc({
    required GetHostStatus getStatus,
    required GetMyListings getListings,
    required GetHostBookings getBookings,
    required GetHostEarnings getEarnings,
    required SetListingPaused setPaused,
    required PublishListing publish,
    required AcceptBooking accept,
    required DeclineBooking decline,
    required CheckInGuest checkIn,
    required CancelAsHost cancelAsHost,
    required SetHostPayout setPayout,
    required ExternalActions actions,
  }) : _getStatus = getStatus,
       _getListings = getListings,
       _getBookings = getBookings,
       _getEarnings = getEarnings,
       _setPaused = setPaused,
       _publish = publish,
       _accept = accept,
       _decline = decline,
       _checkIn = checkIn,
       _cancel = cancelAsHost,
       _setPayout = setPayout,
       _actions = actions,
       super(const HostHomeState()) {
    on<HostCallGuestPressed>((e, emit) async {
      if (!await _actions.call('+${e.phone}')) {
        emit(
          state.copyWith(
            notice: HostHomeNotice.dialerFailed,
            noticeFailure: () => null,
            tick: state.tick + 1,
          ),
        );
      }
    });
    on<HostHomeOpened>(_onOpened);
    on<HostPayoutSaved>(_onPayout);
    on<HostListingPauseToggled>(
      (e, emit) => _listingAction(
        emit,
        e.stayId,
        () => _setPaused(PauseParams(e.stayId, paused: e.paused)),
        e.paused ? HostHomeNotice.paused : HostHomeNotice.resumed,
      ),
    );
    on<HostListingPublishPressed>(
      (e, emit) =>
          _listingAction(emit, e.stayId, () => _publish(e.stayId), null),
    );
    on<HostBookingAccepted>(
      (e, emit) => _bookingAction(
        emit,
        e.bookingId,
        () => _accept(e.bookingId),
        HostHomeNotice.accepted,
      ),
    );
    on<HostBookingDeclined>(
      (e, emit) => _bookingAction(
        emit,
        e.bookingId,
        () => _decline(ReasonParams(e.bookingId, e.reason)),
        HostHomeNotice.declined,
      ),
    );
    on<HostGuestCheckedIn>(
      (e, emit) => _bookingAction(
        emit,
        e.bookingId,
        () => _checkIn(CheckInParams(e.bookingId, e.code)),
        HostHomeNotice.checkedIn,
      ),
    );
    on<HostBookingCancelled>(
      (e, emit) => _bookingAction(
        emit,
        e.bookingId,
        () => _cancel(ReasonParams(e.bookingId, e.reason)),
        HostHomeNotice.cancelled,
      ),
    );
  }

  final GetHostStatus _getStatus;
  final GetMyListings _getListings;
  final GetHostBookings _getBookings;
  final GetHostEarnings _getEarnings;
  final SetListingPaused _setPaused;
  final PublishListing _publish;
  final AcceptBooking _accept;
  final DeclineBooking _decline;
  final CheckInGuest _checkIn;
  final CancelAsHost _cancel;
  final SetHostPayout _setPayout;
  final ExternalActions _actions;

  static const payoutBusyId = 'payout';

  Future<void> _onPayout(HostPayoutSaved e, Emitter<HostHomeState> emit) async {
    if (state.busyId != null) return;
    emit(state.copyWith(busyId: () => payoutBusyId));
    final res = await _setPayout(e.payout);
    res.match(
      (f) => emit(
        state.copyWith(
          busyId: () => null,
          notice: HostHomeNotice.failed,
          noticeFailure: () => f,
          tick: state.tick + 1,
        ),
      ),
      (st) => emit(
        state.copyWith(
          busyId: () => null,
          hostStatus: st,
          notice: HostHomeNotice.payoutSaved,
          noticeFailure: () => null,
          tick: state.tick + 1,
        ),
      ),
    );
  }

  Future<void> _onOpened(HostHomeOpened e, Emitter<HostHomeState> emit) async {
    if (state.status != HostHomeStatus.ready) {
      emit(state.copyWith(status: HostHomeStatus.loading));
    }
    // All four at once.
    final statusF = _getStatus(const NoParams());
    final listingsF = _getListings(const NoParams());
    final bookingsF = _getBookings(const NoParams());
    final earningsF = _getEarnings(const NoParams());
    final status = await statusF;
    final listings = await listingsF;
    final bookings = await bookingsF;
    final earnings = await earningsF;
    status.match(
      (f) => emit(
        state.copyWith(status: HostHomeStatus.failure, failure: () => f),
      ),
      (s) => emit(
        state.copyWith(
          status: HostHomeStatus.ready,
          hostStatus: s,
          listings: listings.getOrElse((_) => state.listings),
          bookings: bookings.getOrElse((_) => state.bookings),
          earnings: earnings.getOrElse((_) => state.earnings),
          failure: () => null,
        ),
      ),
    );
  }

  Future<void> _listingAction(
    Emitter<HostHomeState> emit,
    String id,
    Future<Either<Failure, HostListing>> Function() run,
    HostHomeNotice? okNotice,
  ) async {
    emit(state.copyWith(busyId: () => id));
    final res = await run();
    res.match(
      (f) {
        final verify =
            f is ServerFailure && f.errorCode == 'HOST_VERIFY_REQUIRED';
        emit(
          state.copyWith(
            busyId: () => null,
            notice: HostHomeNotice.failed,
            noticeFailure: () => f,
            tick: state.tick + 1,
            verifyTick: verify ? state.verifyTick + 1 : state.verifyTick,
          ),
        );
      },
      (l) {
        final notice =
            okNotice ??
            (l.status == StayListingStatus.live
                ? HostHomeNotice.live
                : HostHomeNotice.inReview);
        emit(
          state.copyWith(
            busyId: () => null,
            listings: [for (final x in state.listings) x.id == l.id ? l : x],
            notice: notice,
            noticeFailure: () => null,
            tick: state.tick + 1,
          ),
        );
      },
    );
  }

  Future<void> _bookingAction(
    Emitter<HostHomeState> emit,
    String id,
    Future<Either<Failure, HostBooking>> Function() run,
    HostHomeNotice okNotice,
  ) async {
    emit(state.copyWith(busyId: () => id));
    final res = await run();
    final Failure? failed = res.getLeft().toNullable();
    if (failed != null) {
      emit(
        state.copyWith(
          busyId: () => null,
          notice: HostHomeNotice.failed,
          noticeFailure: () => failed,
          tick: state.tick + 1,
        ),
      );
      return;
    }
    final b = res.getOrElse((_) => throw StateError('unreachable'));
    emit(
      state.copyWith(
        busyId: () => null,
        bookings: [for (final x in state.bookings) x.id == b.id ? b : x],
        notice: okNotice,
        noticeFailure: () => null,
        tick: state.tick + 1,
      ),
    );
    final earnings = await _getEarnings(const NoParams());
    earnings.match((_) {}, (en) => emit(state.copyWith(earnings: en)));
  }
}
