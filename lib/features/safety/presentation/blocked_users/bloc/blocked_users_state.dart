part of 'blocked_users_bloc.dart';

enum BlockedUsersStatus { initial, loading, ready, failure }

class BlockedUsersState extends Equatable {
  const BlockedUsersState({
    this.status = BlockedUsersStatus.initial,
    this.people = const [],
    this.busyId,
    this.failure,
    this.failureTick = 0,
  });

  final BlockedUsersStatus status;
  final List<BlockedUser> people;
  final String? busyId;
  final Failure? failure;

  /// One-shot: an unblock failed (the list stays as it was).
  final int failureTick;

  BlockedUsersState copyWith({
    BlockedUsersStatus? status,
    List<BlockedUser>? people,
    String? Function()? busyId,
    Failure? Function()? failure,
    int? failureTick,
  }) {
    return BlockedUsersState(
      status: status ?? this.status,
      people: people ?? this.people,
      busyId: busyId != null ? busyId() : this.busyId,
      failure: failure != null ? failure() : this.failure,
      failureTick: failureTick ?? this.failureTick,
    );
  }

  @override
  List<Object?> get props => [status, people, busyId, failure, failureTick];
}
