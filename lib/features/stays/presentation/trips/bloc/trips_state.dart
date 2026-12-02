part of 'trips_bloc.dart';

enum TripsStatus { initial, loading, ready, failure }

class TripsState extends Equatable {
  const TripsState({
    this.status = TripsStatus.initial,
    this.trips = const [],
    this.trip,
    this.busy = false,
    this.failure,
    this.notice = '',
    this.tick = 0,
  });

  final TripsStatus status;
  final List<Trip> trips;

  /// The trip open in the detail screen.
  final Trip? trip;
  final bool busy;
  final Failure? failure;

  /// One-shot message; [tick] changes every time.
  final String notice;
  final int tick;

  List<Trip> get upcoming => trips.where((t) => t.status.upcoming).toList();
  List<Trip> get past => trips.where((t) => !t.status.upcoming).toList();

  TripsState copyWith({
    TripsStatus? status,
    List<Trip>? trips,
    Trip? Function()? trip,
    bool? busy,
    Failure? Function()? failure,
    String? notice,
    int? tick,
  }) => TripsState(
    status: status ?? this.status,
    trips: trips ?? this.trips,
    trip: trip != null ? trip() : this.trip,
    busy: busy ?? this.busy,
    failure: failure != null ? failure() : this.failure,
    notice: notice ?? this.notice,
    tick: tick ?? this.tick,
  );

  @override
  List<Object?> get props => [status, trips, trip, busy, failure, notice, tick];
}
