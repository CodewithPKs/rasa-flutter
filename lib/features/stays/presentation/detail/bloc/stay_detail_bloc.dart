import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/features/payments/domain/entities/checkout_info.dart';
import 'package:rasa/features/payments/domain/failures/payment_failures.dart';
import 'package:rasa/features/payments/domain/services/payment_flow.dart';

import '../../../domain/entities/stay_entities.dart';
import '../../../domain/usecases/stays_usecases.dart';

part 'stay_detail_event.dart';
part 'stay_detail_state.dart';

/// One home: details, a live price for the chosen dates, and reserve → pay.
/// A failed or cancelled payment keeps the booking (dates held 15 minutes),
/// so trying again pays the same booking instead of making a second one.
class StayDetailBloc extends Bloc<StayDetailEvent, StayDetailState> {
  StayDetailBloc({
    required GetStayDetail getDetail,
    required QuoteStay quoteStay,
    required BookStay bookStay,
    required GetTrip getTrip,
    required PaymentFlow paymentFlow,
  }) : _getDetail = getDetail,
       _quote = quoteStay,
       _book = bookStay,
       _getTrip = getTrip,
       _pay = paymentFlow,
       super(const StayDetailState()) {
    on<StayDetailOpened>(_onOpened);
    on<StayDatesPicked>((e, emit) async {
      emit(
        state.copyWith(
          checkIn: () => e.checkIn,
          checkOut: () => e.checkOut,
          pendingTripId: () => null,
        ),
      );
      await _requote(emit);
    });
    on<StayGuestsPicked>((e, emit) async {
      emit(state.copyWith(guests: e.guests, pendingTripId: () => null));
      await _requote(emit);
    });
    on<StayReservePressed>(_onReserve);
  }

  final GetStayDetail _getDetail;
  final QuoteStay _quote;
  final BookStay _book;
  final GetTrip _getTrip;
  final PaymentFlow _pay;

  Future<void> _onOpened(
    StayDetailOpened e,
    Emitter<StayDetailState> emit,
  ) async {
    emit(state.copyWith(status: StayDetailStatus.loading, stayId: e.stayId));
    final res = await _getDetail(e.stayId);
    res.match(
      (f) => emit(
        state.copyWith(status: StayDetailStatus.failure, failure: () => f),
      ),
      (d) => emit(
        state.copyWith(
          status: StayDetailStatus.ready,
          detail: () => d,
          guests: state.guests.clamp(1, d.card.maxGuests),
          failure: () => null,
        ),
      ),
    );
  }

  Future<void> _requote(Emitter<StayDetailState> emit) async {
    final checkIn = state.checkIn;
    final checkOut = state.checkOut;
    if (checkIn == null || checkOut == null) {
      emit(state.copyWith(quote: () => null, quoteError: () => null));
      return;
    }
    emit(state.copyWith(quoting: true, quoteError: () => null));
    final res = await _quote(
      StayDatesParams(
        stayId: state.stayId,
        checkIn: checkIn,
        checkOut: checkOut,
        guests: state.guests,
      ),
    );
    res.match(
      (f) => emit(
        state.copyWith(
          quoting: false,
          quote: () => null,
          quoteError: () => f.message,
        ),
      ),
      (q) => emit(
        state.copyWith(
          quoting: false,
          quote: () => q,
          quoteError: () =>
              q.available ? null : 'Those dates are taken — try other dates',
        ),
      ),
    );
  }

  StayDetailState _notice(String msg) =>
      state.copyWith(reserving: false, notice: msg, tick: state.tick + 1);

  Future<void> _onReserve(
    StayReservePressed e,
    Emitter<StayDetailState> emit,
  ) async {
    if (!state.canReserve) return;
    emit(state.copyWith(reserving: true));

    var tripId = state.pendingTripId;
    if (tripId == null) {
      final booked = await _book(
        StayDatesParams(
          stayId: state.stayId,
          checkIn: state.checkIn!,
          checkOut: state.checkOut!,
          guests: state.guests,
          note: e.note,
        ),
      );
      final Failure? f = booked.getLeft().toNullable();
      if (f != null) {
        if (f is ServerFailure && f.errorCode == 'VERIFY_REQUIRED') {
          emit(
            state.copyWith(reserving: false, verifyTick: state.verifyTick + 1),
          );
        } else {
          emit(_notice(f.message));
        }
        return;
      }
      tripId = booked.getOrElse((_) => throw StateError('unreachable')).id;
      emit(state.copyWith(pendingTripId: () => tripId));
    }

    final paid = await _pay.pay(
      purpose: PaymentPurpose.stayBooking,
      referenceId: tripId,
      description: 'Stay · ${state.detail?.card.title ?? 'Rasa home'}',
      contact: e.contact,
    );
    final Failure? payFailure = paid.getLeft().toNullable();
    if (payFailure != null) {
      if (payFailure is PaymentCancelledFailure) {
        emit(
          _notice(
            'Payment cancelled — your dates are held for 15 minutes. Tap Reserve to try again.',
          ),
        );
      } else if (payFailure is ServerFailure) {
        // The hold ran out: next tap makes a fresh booking.
        emit(_notice(payFailure.message).copyWith(pendingTripId: () => null));
      } else {
        emit(
          _notice(
            'Payment didn’t go through. Your dates are held for 15 minutes — try again.',
          ),
        );
      }
      return;
    }

    final trip = await _getTrip(tripId);
    trip.match(
      (_) => emit(_notice('Paid ✅ Find it in My trips.')),
      (t) => emit(
        state.copyWith(
          reserving: false,
          pendingTripId: () => null,
          bookedTrip: () => t,
          tick: state.tick + 1,
        ),
      ),
    );
  }
}
