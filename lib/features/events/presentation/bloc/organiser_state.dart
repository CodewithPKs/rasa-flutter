part of 'organiser_bloc.dart';

enum OrganiserStatus { initial, loading, ready }

class OrganiserState extends Equatable {
  const OrganiserState({
    this.status = OrganiserStatus.initial,
    this.isOrganiser = false,
    this.becoming = false,
    this.creating = false,
    this.created = false,
    this.failure,
    this.tick = 0,
  });

  final OrganiserStatus status;
  final bool isOrganiser;
  final bool becoming;
  final bool creating;
  final bool created;
  final Failure? failure;
  final int tick;

  OrganiserState copyWith({
    OrganiserStatus? status,
    bool? isOrganiser,
    bool? becoming,
    bool? creating,
    bool? created,
    Failure? Function()? failure,
    int? tick,
  }) {
    return OrganiserState(
      status: status ?? this.status,
      isOrganiser: isOrganiser ?? this.isOrganiser,
      becoming: becoming ?? this.becoming,
      creating: creating ?? this.creating,
      created: created ?? this.created,
      failure: failure != null ? failure() : this.failure,
      tick: tick ?? this.tick,
    );
  }

  @override
  List<Object?> get props => [
    status,
    isOrganiser,
    becoming,
    creating,
    created,
    failure,
    tick,
  ];
}
