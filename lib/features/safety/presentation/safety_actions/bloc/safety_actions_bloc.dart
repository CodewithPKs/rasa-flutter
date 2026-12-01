import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/app/failure.dart';

import '../../../domain/entities/safety_entities.dart';
import '../../../domain/usecases/safety_usecases.dart';

part 'safety_actions_event.dart';
part 'safety_actions_state.dart';

/// The report / block sheet opened from a chat, a profile card or Nearby.
class SafetyActionsBloc extends Bloc<SafetyActionsEvent, SafetyActionsState> {
  SafetyActionsBloc({
    required ReportUser reportUser,
    required BlockUser blockUser,
  }) : _report = reportUser,
       _block = blockUser,
       super(const SafetyActionsState()) {
    on<SafetyStepChosen>(
      (e, emit) => emit(state.copyWith(step: e.step, failure: () => null)),
    );
    on<ReportReasonPicked>(
      (e, emit) => emit(state.copyWith(reason: () => e.reason)),
    );
    on<ReportDetailsChanged>(
      (e, emit) => emit(state.copyWith(details: e.details)),
    );
    on<ReportAlsoBlockToggled>(
      (e, emit) => emit(state.copyWith(alsoBlock: e.value)),
    );
    on<ReportSubmitted>(_onReport);
    on<BlockConfirmed>(_onBlock);
  }

  final ReportUser _report;
  final BlockUser _block;

  Future<void> _onReport(
    ReportSubmitted e,
    Emitter<SafetyActionsState> emit,
  ) async {
    final reason = state.reason;
    if (reason == null || state.busy) return;
    emit(state.copyWith(busy: true, failure: () => null));
    final res = await _report(
      ReportParams(
        targetUserId: e.targetUserId,
        reason: reason,
        context: e.context,
        contextId: e.contextId,
        details: state.details,
        alsoBlock: state.alsoBlock,
      ),
    );
    res.match(
      (f) => emit(state.copyWith(busy: false, failure: () => f)),
      (_) => emit(
        state.copyWith(
          busy: false,
          outcome: () =>
              SafetyOutcome(reported: true, blocked: state.alsoBlock),
        ),
      ),
    );
  }

  Future<void> _onBlock(
    BlockConfirmed e,
    Emitter<SafetyActionsState> emit,
  ) async {
    if (state.busy) return;
    emit(state.copyWith(busy: true, failure: () => null));
    final res = await _block(e.targetUserId);
    res.match(
      (f) => emit(state.copyWith(busy: false, failure: () => f)),
      (_) => emit(
        state.copyWith(
          busy: false,
          outcome: () => const SafetyOutcome(reported: false, blocked: true),
        ),
      ),
    );
  }
}
