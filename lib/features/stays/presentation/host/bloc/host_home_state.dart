part of 'host_home_bloc.dart';

enum HostHomeStatus { initial, loading, ready, failure }

class HostHomeState extends Equatable {
  const HostHomeState({
    this.status = HostHomeStatus.initial,
    this.hostStatus = const HostStatus(),
    this.listings = const [],
    this.bookings = const [],
    this.earnings = const HostEarnings(),
    this.busyId,
    this.failure,
    this.notice = '',
    this.tick = 0,
    this.verifyTick = 0,
  });

  final HostHomeStatus status;
  final HostStatus hostStatus;
  final List<HostListing> listings;
  final List<HostBooking> bookings;
  final HostEarnings earnings;

  /// The listing or booking an action is running on.
  final String? busyId;
  final Failure? failure;

  /// One-shot message; [tick] changes every time.
  final String notice;
  final int tick;

  /// One-shot: publishing needs the host's verification first.
  final int verifyTick;

  List<HostBooking> get requests =>
      bookings.where((b) => b.status == TripStatus.requested).toList();
  List<HostBooking> get upcoming => bookings
      .where(
        (b) =>
            b.status == TripStatus.confirmed ||
            b.status == TripStatus.checkedIn,
      )
      .toList();

  /// Finished stays with something to do or see about reviews.
  List<HostBooking> get pastWithReviews => bookings
      .where(
        (b) =>
            b.status == TripStatus.completed &&
            (b.review.canReview ||
                b.review.mine != null ||
                b.review.theirs != null),
      )
      .toList();

  HostHomeState copyWith({
    HostHomeStatus? status,
    HostStatus? hostStatus,
    List<HostListing>? listings,
    List<HostBooking>? bookings,
    HostEarnings? earnings,
    String? Function()? busyId,
    Failure? Function()? failure,
    String? notice,
    int? tick,
    int? verifyTick,
  }) => HostHomeState(
    status: status ?? this.status,
    hostStatus: hostStatus ?? this.hostStatus,
    listings: listings ?? this.listings,
    bookings: bookings ?? this.bookings,
    earnings: earnings ?? this.earnings,
    busyId: busyId != null ? busyId() : this.busyId,
    failure: failure != null ? failure() : this.failure,
    notice: notice ?? this.notice,
    tick: tick ?? this.tick,
    verifyTick: verifyTick ?? this.verifyTick,
  );

  @override
  List<Object?> get props => [
    status,
    hostStatus,
    listings,
    bookings,
    earnings,
    busyId,
    failure,
    notice,
    tick,
    verifyTick,
  ];
}
