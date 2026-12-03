import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/usecases/usecase.dart';

import '../../domain/entities/dost_entities.dart';
import '../../domain/usecases/dost_usecases.dart';

part 'dost_status_event.dart';
part 'dost_status_state.dart';

/// Is Dost on, and who can you talk to? Drives the home card and the persona
/// picker, and remembers the one-time "what Dost is" consent.
class DostStatusBloc extends Bloc<DostStatusEvent, DostStatusState> {
  DostStatusBloc({
    required GetDostStatus getStatus,
    required GetDostConsent getConsent,
    required SetDostConsent setConsent,
  }) : _getStatus = getStatus,
       _getConsent = getConsent,
       _setConsent = setConsent,
       super(const DostStatusState()) {
    on<DostStatusRequested>(_onRequested);
    on<DostConsentAccepted>(_onConsentAccepted);
  }

  final GetDostStatus _getStatus;
  final GetDostConsent _getConsent;
  final SetDostConsent _setConsent;

  Future<void> _onRequested(
    DostStatusRequested e,
    Emitter<DostStatusState> emit,
  ) async {
    if (state.phase == DostStatusPhase.loading) return;
    emit(state.copyWith(phase: DostStatusPhase.loading, failure: () => null));
    final consented = (await _getConsent(
      const NoParams(),
    )).getOrElse((_) => false);
    final res = await _getStatus(const NoParams());
    res.match(
      (f) => emit(
        state.copyWith(
          phase: DostStatusPhase.failure,
          consented: consented,
          failure: () => f,
        ),
      ),
      (s) => emit(
        state.copyWith(
          phase: DostStatusPhase.ready,
          status: s,
          consented: consented,
        ),
      ),
    );
  }

  Future<void> _onConsentAccepted(
    DostConsentAccepted e,
    Emitter<DostStatusState> emit,
  ) async {
    emit(state.copyWith(consented: true));
    await _setConsent(const NoParams());
  }
}
