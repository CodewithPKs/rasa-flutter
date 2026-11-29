part of 'plus_bloc.dart';

enum PlusStatus { initial, loading, ready, failure }

class PlusState extends Equatable {
  const PlusState({
    this.status = PlusStatus.initial,
    this.plans = const [],
    this.selected = 0,
    this.subscribing = false,
    this.active = false,
    this.failure,
    this.tick = 0,
  });

  final PlusStatus status;
  final List<PlusPlan> plans;
  final int selected;
  final bool subscribing;
  final bool active;
  final Failure? failure;
  final int tick;

  PlusState copyWith({
    PlusStatus? status,
    List<PlusPlan>? plans,
    int? selected,
    bool? subscribing,
    bool? active,
    Failure? Function()? failure,
    int? tick,
  }) {
    return PlusState(
      status: status ?? this.status,
      plans: plans ?? this.plans,
      selected: selected ?? this.selected,
      subscribing: subscribing ?? this.subscribing,
      active: active ?? this.active,
      failure: failure != null ? failure() : this.failure,
      tick: tick ?? this.tick,
    );
  }

  @override
  List<Object?> get props => [
    status,
    plans,
    selected,
    subscribing,
    active,
    failure,
    tick,
  ];
}
