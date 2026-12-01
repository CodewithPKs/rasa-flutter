import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/usecases/usecase.dart';

import '../../../domain/entities/verification_entities.dart';
import '../../../domain/usecases/verification_usecases.dart';

part 'id_verify_event.dart';
part 'id_verify_state.dart';

/// Government ID check (needed to host a stay). A person at Rasa reviews it;
/// the photo is deleted after review and only the outcome is kept.
class IdVerifyBloc extends Bloc<IdVerifyEvent, IdVerifyState> {
  IdVerifyBloc({
    required GetVerification getVerification,
    required SubmitIdDocument submitId,
  }) : _get = getVerification,
       _submit = submitId,
       super(const IdVerifyState()) {
    on<IdVerifyOpened>(_onOpened);
    on<IdDocTypePicked>(
      (e, emit) =>
          emit(state.copyWith(docType: () => e.type, failure: () => null)),
    );
    on<IdLast4Changed>(
      (e, emit) =>
          emit(state.copyWith(last4: e.value.trim(), failure: () => null)),
    );
    on<IdPhotoPicked>(
      (e, emit) =>
          emit(state.copyWith(photoPath: () => e.path, failure: () => null)),
    );
    on<IdSubmitted>(_onSubmitted);
  }

  final GetVerification _get;
  final SubmitIdDocument _submit;

  Future<void> _onOpened(IdVerifyOpened e, Emitter<IdVerifyState> emit) async {
    emit(state.copyWith(status: IdVerifyStatus.loading));
    final res = await _get(const NoParams());
    res.match(
      (f) => emit(
        state.copyWith(status: IdVerifyStatus.failure, failure: () => f),
      ),
      (v) => emit(
        state.copyWith(
          status: IdVerifyStatus.ready,
          verification: v,
          failure: () => null,
        ),
      ),
    );
  }

  Future<void> _onSubmitted(IdSubmitted e, Emitter<IdVerifyState> emit) async {
    final type = state.docType;
    final path = state.photoPath;
    if (!state.canSubmit || type == null || path == null) return;
    emit(state.copyWith(busy: true, failure: () => null));
    final res = await _submit(
      IdParams(docType: type, last4: state.last4, filePath: path),
    );
    res.match(
      (f) => emit(state.copyWith(busy: false, failure: () => f)),
      (v) => emit(
        state.copyWith(busy: false, verification: v, photoPath: () => null),
      ),
    );
  }
}
