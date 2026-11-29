part of 'nearby_bloc.dart';

class NearbyState extends Equatable {
  const NearbyState({
    this.on = false,
    this.loading = false,
    this.people = const [],
    this.failure,
    this.tick = 0,
  });

  final bool on;
  final bool loading;
  final List<NearbyPerson> people;
  final Failure? failure;
  final int tick;

  NearbyState copyWith({
    bool? on,
    bool? loading,
    List<NearbyPerson>? people,
    Failure? Function()? failure,
    int? tick,
  }) {
    return NearbyState(
      on: on ?? this.on,
      loading: loading ?? this.loading,
      people: people ?? this.people,
      failure: failure != null ? failure() : this.failure,
      tick: tick ?? this.tick,
    );
  }

  @override
  List<Object?> get props => [on, loading, people, failure, tick];
}
