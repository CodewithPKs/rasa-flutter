import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/usecases/usecase.dart';

import '../../domain/entities/my_bookings.dart';
import '../../domain/usecases/my_bookings_usecases.dart';

part 'my_bookings_event.dart';
part 'my_bookings_state.dart';

/// My spa bookings and event tickets (stays live in My trips).
class MyBookingsBloc extends Bloc<MyBookingsEvent, MyBookingsState> {
  MyBookingsBloc({
    required GetSpaBookings getSpaBookings,
    required GetMyTickets getTickets,
    required CancelSpaBooking cancelSpaBooking,
  }) : _spa = getSpaBookings,
       _tickets = getTickets,
       _cancel = cancelSpaBooking,
       super(const MyBookingsState()) {
    on<MyBookingsOpened>(_onOpened);
    on<SpaBookingCancelPressed>(_onCancel);
  }

  final GetSpaBookings _spa;
  final GetMyTickets _tickets;
  final CancelSpaBooking _cancel;

  Future<void> _onOpened(
    MyBookingsOpened e,
    Emitter<MyBookingsState> emit,
  ) async {
    if (state.status != MyBookingsStatus.ready) {
      emit(state.copyWith(status: MyBookingsStatus.loading));
    }
    final spaF = _spa(const NoParams());
    final ticketsF = _tickets(const NoParams());
    final spa = await spaF;
    final tickets = await ticketsF;
    if (spa.isLeft() && tickets.isLeft()) {
      emit(
        state.copyWith(
          status: MyBookingsStatus.failure,
          failure: () => spa.getLeft().toNullable(),
        ),
      );
      return;
    }
    emit(
      state.copyWith(
        status: MyBookingsStatus.ready,
        spa: spa.getOrElse((_) => const []),
        tickets: tickets.getOrElse((_) => const []),
        failure: () => null,
      ),
    );
  }

  Future<void> _onCancel(
    SpaBookingCancelPressed e,
    Emitter<MyBookingsState> emit,
  ) async {
    emit(state.copyWith(busyId: () => e.id));
    final res = await _cancel(CancelSpaParams(e.id, 'Cancelled in the app'));
    res.match(
      (f) => emit(
        state.copyWith(
          busyId: () => null,
          notice: MyBookingsNotice.cancelFailed,
          noticeFailure: () => f,
          tick: state.tick + 1,
        ),
      ),
      (b) => emit(
        state.copyWith(
          busyId: () => null,
          spa: [for (final x in state.spa) x.id == b.id ? b : x],
          notice: MyBookingsNotice.cancelled,
          noticeFailure: () => null,
          refundMinor: b.refundMinor,
          tick: state.tick + 1,
        ),
      ),
    );
  }
}
