import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/usecases/usecase.dart';

import '../../../domain/entities/verification_entities.dart';
import '../../../domain/usecases/verification_usecases.dart';

part 'verify_event.dart';
part 'verify_state.dart';

/// Selfie verification: get a random pose, take a selfie copying it, send it
/// for a person at Rasa to compare with the profile photos.
class VerifyBloc extends Bloc<VerifyEvent, VerifyState> {
  VerifyBloc({
    required GetVerification getVerification,
    required GetSelfieChallenge getChallenge,
    required SubmitSelfie submitSelfie,
  }) : _get = getVerification,
       _challenge = getChallenge,
       _submit = submitSelfie,
       super(const VerifyState()) {
    on<VerifyOpened>(_onOpened);
    on<VerifyStarted>(_onStarted);
    on<SelfieTaken>(
      (e, emit) =>
          emit(state.copyWith(photoPath: () => e.path, failure: () => null)),
    );
    on<SelfieRetaken>((e, emit) => emit(state.copyWith(photoPath: () => null)));
    on<SelfieSent>(_onSent);
  }

  final GetVerification _get;
  final GetSelfieChallenge _challenge;
  final SubmitSelfie _submit;

  Future<void> _onOpened(VerifyOpened e, Emitter<VerifyState> emit) async {
    emit(state.copyWith(status: VerifyPageStatus.loading));
    final res = await _get(const NoParams());
    res.match(
      (f) => emit(
        state.copyWith(status: VerifyPageStatus.failure, failure: () => f),
      ),
      (v) => emit(
        state.copyWith(
          status: VerifyPageStatus.ready,
          verification: v,
          failure: () => null,
        ),
      ),
    );
  }

  Future<void> _onStarted(VerifyStarted e, Emitter<VerifyState> emit) async {
    emit(state.copyWith(busy: true, failure: () => null));
    final res = await _challenge(const NoParams());
    res.match(
      (f) => emit(state.copyWith(busy: false, failure: () => f)),
      (c) => emit(
        state.copyWith(busy: false, challenge: () => c, photoPath: () => null),
      ),
    );
  }

  Future<void> _onSent(SelfieSent e, Emitter<VerifyState> emit) async {
    final c = state.challenge;
    final path = state.photoPath;
    if (c == null || path == null || state.busy) return;
    emit(state.copyWith(busy: true, failure: () => null));
    final res = await _submit(SelfieParams(challengeId: c.id, filePath: path));
    res.match(
      (f) => emit(state.copyWith(busy: false, failure: () => f)),
      (v) => emit(
        state.copyWith(
          busy: false,
          verification: v,
          challenge: () => null,
          photoPath: () => null,
        ),
      ),
    );
  }
}
