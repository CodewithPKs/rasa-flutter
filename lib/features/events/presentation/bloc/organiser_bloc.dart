import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/usecases/usecase.dart';
import 'package:rasa/features/payments/domain/entities/checkout_info.dart';
import 'package:rasa/features/payments/domain/services/payment_flow.dart';

import '../../domain/usecases/events_usecases.dart';

part 'organiser_event.dart';
part 'organiser_state.dart';

class OrganiserBloc extends Bloc<OrganiserEvent, OrganiserState> {
  OrganiserBloc({
    required GetOrganiserStatus getStatus,
    required CreateUserEvent createEvent,
    required PaymentFlow paymentFlow,
  }) : _getStatus = getStatus,
       _createEvent = createEvent,
       _paymentFlow = paymentFlow,
       super(const OrganiserState()) {
    on<OrganiserStatusRequested>(_onStatus);
    on<OrganiserBecomePressed>(_onBecome);
    on<OrganiserEventSubmitted>(_onSubmit);
  }

  final GetOrganiserStatus _getStatus;
  final CreateUserEvent _createEvent;
  final PaymentFlow _paymentFlow;

  Future<void> _onStatus(
    OrganiserStatusRequested e,
    Emitter<OrganiserState> emit,
  ) async {
    emit(state.copyWith(status: OrganiserStatus.loading));
    final res = await _getStatus(const NoParams());
    res.match(
      (f) => emit(
        state.copyWith(status: OrganiserStatus.ready, isOrganiser: false),
      ),
      (active) => emit(
        state.copyWith(status: OrganiserStatus.ready, isOrganiser: active),
      ),
    );
  }

  Future<void> _onBecome(
    OrganiserBecomePressed e,
    Emitter<OrganiserState> emit,
  ) async {
    emit(state.copyWith(becoming: true, failure: () => null));
    final paid = await _paymentFlow.pay(
      purpose: PaymentPurpose.eventOrganiser,
      description: 'Rasa event organiser pass',
      contact: e.contact,
    );
    paid.match(
      (f) => emit(
        state.copyWith(becoming: false, failure: () => f, tick: state.tick + 1),
      ),
      (_) => emit(
        state.copyWith(
          becoming: false,
          isOrganiser: true,
          tick: state.tick + 1,
        ),
      ),
    );
  }

  Future<void> _onSubmit(
    OrganiserEventSubmitted e,
    Emitter<OrganiserState> emit,
  ) async {
    emit(state.copyWith(creating: true, failure: () => null));
    final res = await _createEvent(e.params);
    res.match(
      (f) => emit(
        state.copyWith(creating: false, failure: () => f, tick: state.tick + 1),
      ),
      (_) => emit(
        state.copyWith(creating: false, created: true, tick: state.tick + 1),
      ),
    );
  }
}
