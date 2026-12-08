import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/features/payments/domain/entities/checkout_info.dart';
import 'package:rasa/features/payments/domain/services/payment_flow.dart';

import '../../domain/entities/booking.dart';
import '../../domain/entities/spa_detail.dart';
import '../../domain/usecases/spa_booking_usecases.dart';

part 'spa_detail_event.dart';
part 'spa_detail_state.dart';

class SpaDetailBloc extends Bloc<SpaDetailEvent, SpaDetailState> {
  SpaDetailBloc({
    required GetSpaDetail getDetail,
    required GetAvailability getAvailability,
    required QuoteBooking quoteBooking,
    required CreateBooking createBooking,
    required PaymentFlow paymentFlow,
  }) : _getDetail = getDetail,
       _getAvailability = getAvailability,
       _quoteBooking = quoteBooking,
       _createBooking = createBooking,
       _paymentFlow = paymentFlow,
       super(SpaDetailState(days: _nextDays())) {
    on<SpaDetailRequested>(_onRequested);
    on<SpaServiceSelected>(_onService);
    on<SpaModeSelected>(_onMode);
    on<SpaPrefSelected>(_onPref);
    on<SpaDaySelected>(_onDay);
    on<SpaSlotSelected>(_onSlot);
    on<SpaBookPressed>(_onBook);
  }

  final GetSpaDetail _getDetail;
  final GetAvailability _getAvailability;
  final QuoteBooking _quoteBooking;
  final CreateBooking _createBooking;
  final PaymentFlow _paymentFlow;

  static List<DateTime> _nextDays() {
    final base = DateTime.now();
    return List.generate(
      5,
      (i) => DateTime(base.year, base.month, base.day + i),
    );
  }

  SpaService? get _service => state.service;

  Future<void> _onRequested(
    SpaDetailRequested e,
    Emitter<SpaDetailState> emit,
  ) async {
    emit(state.copyWith(status: SpaDetailStatus.loading));
    final res = await _getDetail(e.spaId);
    await res.match(
      (f) async => emit(
        state.copyWith(status: SpaDetailStatus.failure, failure: () => f),
      ),
      (detail) async {
        emit(
          state.copyWith(
            status: SpaDetailStatus.ready,
            detail: () => detail,
            serviceIndex: 0,
          ),
        );
        await _refresh(emit);
      },
    );
  }

  Future<void> _onService(
    SpaServiceSelected e,
    Emitter<SpaDetailState> emit,
  ) async {
    if (e.index == state.serviceIndex) return;
    final atHome = state.detail?.services[e.index].homeVisitAvailable ?? false;
    emit(
      state.copyWith(
        serviceIndex: e.index,
        // Not every service can be done at home.
        mode: atHome ? state.mode : 'at_spa',
        slot: () => null,
        quoteLoading: true,
      ),
    );
    await _refresh(emit);
  }

  Future<void> _onMode(SpaModeSelected e, Emitter<SpaDetailState> emit) async {
    emit(state.copyWith(mode: e.mode));
    await _refreshQuote(emit);
  }

  void _onPref(SpaPrefSelected e, Emitter<SpaDetailState> emit) =>
      emit(state.copyWith(pref: e.pref));

  Future<void> _onDay(SpaDaySelected e, Emitter<SpaDetailState> emit) async {
    emit(state.copyWith(dayIndex: e.index, slot: () => null));
    await _refreshSlots(emit);
  }

  void _onSlot(SpaSlotSelected e, Emitter<SpaDetailState> emit) =>
      emit(state.copyWith(slot: () => e.time));

  Future<void> _refresh(Emitter<SpaDetailState> emit) async {
    await _refreshSlots(emit);
    await _refreshQuote(emit);
  }

  Future<void> _refreshSlots(Emitter<SpaDetailState> emit) async {
    final svc = _service, d = state.detail;
    if (svc == null || d == null) return;
    emit(state.copyWith(slotsLoading: true));
    final day = state.dayIndex;
    final iso = state.days[day].toUtc().toIso8601String();
    final res = await _getAvailability(
      AvailabilityParams(spaId: d.spa.id, dateIso: iso, serviceId: svc.id),
    );
    // The service or day changed meanwhile; its own answer is on the way.
    if (_service != svc || state.dayIndex != day) return;
    res.match(
      (f) => emit(state.copyWith(slotsLoading: false, slots: const [])),
      (slots) => emit(state.copyWith(slotsLoading: false, slots: slots)),
    );
  }

  Future<void> _refreshQuote(Emitter<SpaDetailState> emit) async {
    final svc = _service, d = state.detail;
    if (svc == null || d == null) return;
    final mode = state.mode;
    emit(state.copyWith(quoteLoading: true));
    final res = await _quoteBooking(
      QuoteParams(spaId: d.spa.id, serviceId: svc.id, mode: mode),
    );
    if (_service != svc || state.mode != mode) return;
    res.match(
      // Never leave another choice's price on screen.
      (f) => emit(state.copyWith(quoteLoading: false, quote: () => null)),
      (q) => emit(state.copyWith(quoteLoading: false, quote: () => q)),
    );
  }

  Future<void> _onBook(SpaBookPressed e, Emitter<SpaDetailState> emit) async {
    final svc = _service, d = state.detail;
    if (svc == null || d == null || state.slot == null) return;
    emit(state.copyWith(booking: BookingStage.processing, failure: () => null));

    final parts = state.slot!.split(':');
    final day = state.days[state.dayIndex];
    final at = DateTime(
      day.year,
      day.month,
      day.day,
      int.parse(parts[0]),
      int.parse(parts[1]),
    );

    final created = await _createBooking(
      CreateBookingParams(
        spaId: d.spa.id,
        serviceId: svc.id,
        mode: state.mode,
        therapistPref: state.pref,
        scheduledAtIso: at.toUtc().toIso8601String(),
        addressLine: state.mode == 'at_home' ? e.addressLine : null,
      ),
    );

    await created.match(
      (f) async => emit(
        state.copyWith(
          booking: BookingStage.failed,
          failure: () => f,
          notificationId: state.notificationId + 1,
        ),
      ),
      (booking) async {
        final paid = await _paymentFlow.pay(
          purpose: PaymentPurpose.spaBooking,
          referenceId: booking.id,
          description: e.describePayment(booking.code),
          contact: e.contact,
        );
        paid.match(
          (f) => emit(
            state.copyWith(
              booking: BookingStage.failed,
              failure: () => f,
              notificationId: state.notificationId + 1,
            ),
          ),
          (_) => emit(
            state.copyWith(
              booking: BookingStage.confirmed,
              confirmed: () => booking,
            ),
          ),
        );
      },
    );
  }
}
