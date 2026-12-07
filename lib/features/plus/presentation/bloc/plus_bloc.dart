import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/usecases/usecase.dart';
import 'package:rasa/features/payments/domain/entities/checkout_info.dart';
import 'package:rasa/features/payments/domain/services/payment_flow.dart';

import '../../domain/entities/plus_entities.dart';
import '../../domain/usecases/get_plus_plans.dart';

part 'plus_event.dart';
part 'plus_state.dart';

class PlusBloc extends Bloc<PlusEvent, PlusState> {
  PlusBloc({required GetPlusPlans getPlans, required PaymentFlow paymentFlow})
    : _getPlans = getPlans,
      _paymentFlow = paymentFlow,
      super(const PlusState()) {
    on<PlusRequested>(_onRequested);
    on<PlusPlanSelected>(_onSelected);
    on<PlusSubscribePressed>(_onSubscribe);
  }

  final GetPlusPlans _getPlans;
  final PaymentFlow _paymentFlow;

  Future<void> _onRequested(PlusRequested e, Emitter<PlusState> emit) async {
    emit(state.copyWith(status: PlusStatus.loading));
    final res = await _getPlans(const NoParams());
    res.match(
      (f) => emit(state.copyWith(status: PlusStatus.failure, failure: () => f)),
      (plans) => emit(
        state.copyWith(status: PlusStatus.ready, plans: plans, selected: 0),
      ),
    );
  }

  void _onSelected(PlusPlanSelected e, Emitter<PlusState> emit) =>
      emit(state.copyWith(selected: e.index));

  Future<void> _onSubscribe(
    PlusSubscribePressed e,
    Emitter<PlusState> emit,
  ) async {
    if (state.plans.isEmpty) return;
    final plan = state.plans[state.selected.clamp(0, state.plans.length - 1)];
    emit(state.copyWith(subscribing: true, failure: () => null));
    final paid = await _paymentFlow.pay(
      purpose: PaymentPurpose.subscription,
      plan: plan.plan,
      description: e.describePayment(plan.plan),
      contact: e.contact,
    );
    paid.match(
      (f) => emit(
        state.copyWith(
          subscribing: false,
          failure: () => f,
          tick: state.tick + 1,
        ),
      ),
      (_) => emit(
        state.copyWith(subscribing: false, active: true, tick: state.tick + 1),
      ),
    );
  }
}
