part of 'host_home_bloc.dart';

enum HostHomeStatus { initial, loading, ready, failure }

/// A one-shot message for the snackbar; the page words it.
enum HostHomeNotice {
  /// An action was refused; [HostHomeState.noticeFailure] says why.
  failed,

  /// The phone couldn't open the dialer.
  dialerFailed,
  payoutSaved,

  /// A listing was paused / is live again.
  paused,
  resumed,

  /// A published listing is live / waits for a person at Rasa to check it.
  live,
  inReview,

  /// What the host did to a booking.
  accepted,
  declined,
  checkedIn,
  cancelled,
}

class HostHomeState extends Equatable {
  const HostHomeState({
    this.status = HostHomeStatus.initial,
    this.hostStatus = const HostStatus(),
    this.listings = const [],
    this.bookings = const [],
    this.earnings = const HostEarnings(),
    this.busyId,
    this.failure,
    this.notice,
    this.noticeFailure,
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
  final HostHomeNotice? notice;

  /// The failure behind [notice], when it has one.
  final Failure? noticeFailure;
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
    HostHomeNotice? notice,
    Failure? Function()? noticeFailure,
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
    noticeFailure: noticeFailure != null ? noticeFailure() : this.noticeFailure,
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
    noticeFailure,
    tick,
    verifyTick,
  ];
}
