part of 'delete_account_bloc.dart';

enum DeleteAccountStatus { loading, ready, failure, deleting, deleted }

class DeleteAccountState extends Equatable {
  const DeleteAccountState({
    this.status = DeleteAccountStatus.loading,
    this.check = const DeletionCheck(),
    this.failure,
    this.noticeTick = 0,
  });

  final DeleteAccountStatus status;
  final DeletionCheck check;

  /// Why the page could not load, or why deleting did not work.
  final Failure? failure;

  /// Changes every time deleting fails.
  final int noticeTick;

  DeleteAccountState copyWith({
    DeleteAccountStatus? status,
    DeletionCheck? check,
    Failure? Function()? failure,
    int? noticeTick,
  }) => DeleteAccountState(
    status: status ?? this.status,
    check: check ?? this.check,
    failure: failure != null ? failure() : this.failure,
    noticeTick: noticeTick ?? this.noticeTick,
  );

  @override
  List<Object?> get props => [status, check, failure, noticeTick];
}
