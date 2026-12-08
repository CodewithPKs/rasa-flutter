part of 'door_bloc.dart';

class DoorState extends Equatable {
  const DoorState({
    this.eventId = '',
    this.sold = 0,
    this.checkedIn = 0,
    this.checking = false,
    this.admission,
    this.failure,
    this.tick = 0,
  });

  final String eventId;
  final int sold;
  final int checkedIn;
  final bool checking;

  /// The last code's answer: let in, or why not.
  final Admission? admission;
  final Failure? failure;

  /// Changes with every answer.
  final int tick;

  DoorState copyWith({
    int? sold,
    int? checkedIn,
    bool? checking,
    Admission? Function()? admission,
    Failure? Function()? failure,
    int? tick,
  }) => DoorState(
    eventId: eventId,
    sold: sold ?? this.sold,
    checkedIn: checkedIn ?? this.checkedIn,
    checking: checking ?? this.checking,
    admission: admission != null ? admission() : this.admission,
    failure: failure != null ? failure() : this.failure,
    tick: tick ?? this.tick,
  );

  @override
  List<Object?> get props => [
    eventId,
    sold,
    checkedIn,
    checking,
    admission,
    failure,
    tick,
  ];
}
