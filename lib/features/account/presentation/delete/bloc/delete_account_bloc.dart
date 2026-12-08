import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/usecases/usecase.dart';

import '../../../domain/entities/deletion_check.dart';
import '../../../domain/failures/account_failures.dart';
import '../../../domain/usecases/account_usecases.dart';

part 'delete_account_event.dart';
part 'delete_account_state.dart';

/// "Delete account": checks what is unfinished, then deletes for good. The
/// page signs the user out when it ends in `deleted`.
class DeleteAccountBloc extends Bloc<DeleteAccountEvent, DeleteAccountState> {
  DeleteAccountBloc({
    required CheckDeletion checkDeletion,
    required DeleteAccount deleteAccount,
  }) : _check = checkDeletion,
       _delete = deleteAccount,
       super(const DeleteAccountState()) {
    on<DeleteAccountOpened>(_onOpened);
    on<DeleteAccountConfirmed>(_onConfirmed);
  }

  final CheckDeletion _check;
  final DeleteAccount _delete;

  Future<void> _onOpened(
    DeleteAccountOpened event,
    Emitter<DeleteAccountState> emit,
  ) async {
    emit(
      state.copyWith(status: DeleteAccountStatus.loading, failure: () => null),
    );
    final res = await _check(const NoParams());
    res.match(
      (f) => emit(
        state.copyWith(status: DeleteAccountStatus.failure, failure: () => f),
      ),
      (c) => emit(state.copyWith(status: DeleteAccountStatus.ready, check: c)),
    );
  }

  Future<void> _onConfirmed(
    DeleteAccountConfirmed event,
    Emitter<DeleteAccountState> emit,
  ) async {
    if (state.status != DeleteAccountStatus.ready || !state.check.canDelete) {
      return;
    }
    emit(state.copyWith(status: DeleteAccountStatus.deleting));
    final res = await _delete(const NoParams());
    res.match((f) {
      emit(
        state.copyWith(
          status: DeleteAccountStatus.ready,
          failure: () => f,
          noticeTick: state.noticeTick + 1,
        ),
      );
      // Show what has to be finished.
      if (f is DeletionBlockedFailure) add(const DeleteAccountOpened());
    }, (_) => emit(state.copyWith(status: DeleteAccountStatus.deleted)));
  }
}
