import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/features/payments/domain/entities/checkout_info.dart';
import 'package:rasa/features/payments/domain/services/payment_flow.dart';

import '../../domain/entities/event_entities.dart';
import '../../domain/usecases/events_usecases.dart';

part 'event_detail_event.dart';
part 'event_detail_state.dart';

class EventDetailBloc extends Bloc<EventDetailEvent, EventDetailState> {
  EventDetailBloc({
    required GetEvent getEvent,
    required BuyTicket buyTicket,
    required PaymentFlow paymentFlow,
  }) : _getEvent = getEvent,
       _buyTicket = buyTicket,
       _paymentFlow = paymentFlow,
       super(const EventDetailState()) {
    on<EventDetailRequested>(_onRequested);
    on<EventQtyChanged>(_onQty);
    on<EventBookPressed>(_onBook);
  }

  final GetEvent _getEvent;
  final BuyTicket _buyTicket;
  final PaymentFlow _paymentFlow;

  Future<void> _onRequested(
    EventDetailRequested e,
    Emitter<EventDetailState> emit,
  ) async {
    emit(state.copyWith(status: EventDetailStatus.loading));
    final res = await _getEvent(e.eventId);
    res.match(
      (f) => emit(
        state.copyWith(status: EventDetailStatus.failure, failure: () => f),
      ),
      (ev) => emit(
        state.copyWith(status: EventDetailStatus.ready, event: () => ev),
      ),
    );
  }

  void _onQty(EventQtyChanged e, Emitter<EventDetailState> emit) {
    final q = (state.quantity + e.delta).clamp(1, 4);
    emit(state.copyWith(quantity: q));
  }

  Future<void> _onBook(
    EventBookPressed e,
    Emitter<EventDetailState> emit,
  ) async {
    final ev = state.event;
    if (ev == null) return;
    emit(state.copyWith(stage: TicketStage.processing, failure: () => null));
    final created = await _buyTicket(
      BuyTicketParams(eventId: ev.id, quantity: state.quantity),
    );
    await created.match(
      (f) async => emit(
        state.copyWith(
          stage: TicketStage.failed,
          failure: () => f,
          tick: state.tick + 1,
        ),
      ),
      (ticket) async {
        final paid = await _paymentFlow.pay(
          purpose: PaymentPurpose.eventTicket,
          referenceId: ticket.id,
          description: 'Rasa event ticket ${ticket.code}',
          contact: e.contact,
        );
        paid.match(
          (f) => emit(
            state.copyWith(
              stage: TicketStage.failed,
              failure: () => f,
              tick: state.tick + 1,
            ),
          ),
          (_) => emit(
            state.copyWith(stage: TicketStage.done, tick: state.tick + 1),
          ),
        );
      },
    );
  }
}
