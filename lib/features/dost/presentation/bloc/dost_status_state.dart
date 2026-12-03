part of 'dost_status_bloc.dart';

enum DostStatusPhase { initial, loading, ready, failure }

class DostStatusState extends Equatable {
  const DostStatusState({
    this.phase = DostStatusPhase.initial,
    this.status = const DostStatus(),
    this.consented = false,
    this.failure,
  });

  final DostStatusPhase phase;
  final DostStatus status;

  /// The consent sheet was accepted on this phone.
  final bool consented;

  /// Why the status could not load (the home card then stays hidden).
  final Failure? failure;

  /// The home card shows only when the server says Dost is on.
  bool get showCard =>
      phase == DostStatusPhase.ready &&
      status.enabled &&
      status.personas.isNotEmpty;

  DostStatusState copyWith({
    DostStatusPhase? phase,
    DostStatus? status,
    bool? consented,
    Failure? Function()? failure,
  }) {
    return DostStatusState(
      phase: phase ?? this.phase,
      status: status ?? this.status,
      consented: consented ?? this.consented,
      failure: failure != null ? failure() : this.failure,
    );
  }

  @override
  List<Object?> get props => [phase, status, consented, failure];
}
