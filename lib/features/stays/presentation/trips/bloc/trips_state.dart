part of 'trips_bloc.dart';

enum TripsStatus { initial, loading, ready, failure }

/// A one-shot message for the snackbar; the page words it.
enum TripsNotice {
  /// The phone couldn't open the dialer.
  dialerFailed,

  /// The phone couldn't open maps.
  mapsFailed,

  /// The cancel was refused; [TripsState.noticeFailure] says why.
  cancelFailed,

  /// Cancelled; [TripsState.trip] has the refund, if any.
  cancelled,
}

class TripsState extends Equatable {
  const TripsState({
    this.status = TripsStatus.initial,
    this.trips = const [],
    this.trip,
    this.busy = false,
    this.failure,
    this.notice,
    this.noticeFailure,
    this.tick = 0,
  });

  final TripsStatus status;
  final List<Trip> trips;

  /// The trip open in the detail screen.
  final Trip? trip;
  final bool busy;
  final Failure? failure;

  /// One-shot message; [tick] changes every time.
  final TripsNotice? notice;

  /// The failure behind [notice], when it has one.
  final Failure? noticeFailure;
  final int tick;

  List<Trip> get upcoming => trips.where((t) => t.status.upcoming).toList();
  List<Trip> get past => trips.where((t) => !t.status.upcoming).toList();

  TripsState copyWith({
    TripsStatus? status,
    List<Trip>? trips,
    Trip? Function()? trip,
    bool? busy,
    Failure? Function()? failure,
    TripsNotice? notice,
    Failure? Function()? noticeFailure,
    int? tick,
  }) => TripsState(
    status: status ?? this.status,
    trips: trips ?? this.trips,
    trip: trip != null ? trip() : this.trip,
    busy: busy ?? this.busy,
    failure: failure != null ? failure() : this.failure,
    notice: notice ?? this.notice,
    noticeFailure: noticeFailure != null ? noticeFailure() : this.noticeFailure,
    tick: tick ?? this.tick,
  );

  @override
  List<Object?> get props => [
    status,
    trips,
    trip,
    busy,
    failure,
    notice,
    noticeFailure,
    tick,
  ];
}
