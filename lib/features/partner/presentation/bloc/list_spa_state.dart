part of 'list_spa_bloc.dart';

enum ListSpaStatus { idle, submitting, success, failure }

class ListSpaState extends Equatable {
  const ListSpaState({
    this.status = ListSpaStatus.idle,
    this.failure,
    this.tick = 0,
  });

  final ListSpaStatus status;
  final Failure? failure;
  final int tick;

  ListSpaState copyWith({
    ListSpaStatus? status,
    Failure? Function()? failure,
    int? tick,
  }) {
    return ListSpaState(
      status: status ?? this.status,
      failure: failure != null ? failure() : this.failure,
      tick: tick ?? this.tick,
    );
  }

  @override
  List<Object?> get props => [status, failure, tick];
}
