part of 'stay_detail_bloc.dart';

enum StayDetailStatus { initial, loading, ready, failure }

/// A one-shot message for the snackbar; the page words it.
enum StayDetailNotice {
  /// The booking was refused; [StayDetailState.noticeFailure] says why.
  bookingFailed,

  /// The guest closed the payment sheet; the dates stay held.
  paymentCancelled,

  /// The server refused the payment (the hold ran out);
  /// [StayDetailState.noticeFailure] says why.
  paymentRefused,

  /// The payment didn't go through; the dates stay held.
  paymentFailed,

  /// Paid, but the trip didn't load: it's in My trips.
  paidCheckTrips,
}

class StayDetailState extends Equatable {
  const StayDetailState({
    this.status = StayDetailStatus.initial,
    this.stayId = '',
    this.detail,
    this.checkIn,
    this.checkOut,
    this.guests = 2,
    this.quote,
    this.quoting = false,
    this.quoteFailure,
    this.reserving = false,
    this.pendingTripId,
    this.failure,
    this.bookedTrip,
    this.notice,
    this.noticeFailure,
    this.tick = 0,
    this.verifyTick = 0,
  });

  final StayDetailStatus status;
  final String stayId;
  final StayDetail? detail;
  final String? checkIn;
  final String? checkOut;
  final int guests;
  final StayQuote? quote;
  final bool quoting;

  /// Why no price came back for these dates/guests (shown under the price).
  final Failure? quoteFailure;
  final bool reserving;

  /// A booking already made for these dates, waiting for payment.
  final String? pendingTripId;
  final Failure? failure;

  /// One-shot: paid — open this trip.
  final Trip? bookedTrip;

  /// One-shot message; [tick] changes every time.
  final StayDetailNotice? notice;

  /// The failure behind [notice], when it has one.
  final Failure? noticeFailure;
  final int tick;

  /// One-shot: the guest must verify their selfie first.
  final int verifyTick;

  /// The price came back, but these dates can't be booked.
  bool get datesTaken => !quoting && quote != null && !quote!.available;

  bool get canReserve =>
      !reserving &&
      !quoting &&
      checkIn != null &&
      checkOut != null &&
      quote != null &&
      quote!.available &&
      detail != null &&
      !detail!.isMine;

  StayDetailState copyWith({
    StayDetailStatus? status,
    String? stayId,
    StayDetail? Function()? detail,
    String? Function()? checkIn,
    String? Function()? checkOut,
    int? guests,
    StayQuote? Function()? quote,
    bool? quoting,
    Failure? Function()? quoteFailure,
    bool? reserving,
    String? Function()? pendingTripId,
    Failure? Function()? failure,
    Trip? Function()? bookedTrip,
    StayDetailNotice? notice,
    Failure? Function()? noticeFailure,
    int? tick,
    int? verifyTick,
  }) => StayDetailState(
    status: status ?? this.status,
    stayId: stayId ?? this.stayId,
    detail: detail != null ? detail() : this.detail,
    checkIn: checkIn != null ? checkIn() : this.checkIn,
    checkOut: checkOut != null ? checkOut() : this.checkOut,
    guests: guests ?? this.guests,
    quote: quote != null ? quote() : this.quote,
    quoting: quoting ?? this.quoting,
    quoteFailure: quoteFailure != null ? quoteFailure() : this.quoteFailure,
    reserving: reserving ?? this.reserving,
    pendingTripId: pendingTripId != null ? pendingTripId() : this.pendingTripId,
    failure: failure != null ? failure() : this.failure,
    bookedTrip: bookedTrip != null ? bookedTrip() : this.bookedTrip,
    notice: notice ?? this.notice,
    noticeFailure: noticeFailure != null ? noticeFailure() : this.noticeFailure,
    tick: tick ?? this.tick,
    verifyTick: verifyTick ?? this.verifyTick,
  );

  @override
  List<Object?> get props => [
    status,
    stayId,
    detail,
    checkIn,
    checkOut,
    guests,
    quote,
    quoting,
    quoteFailure,
    reserving,
    pendingTripId,
    failure,
    bookedTrip,
    notice,
    noticeFailure,
    tick,
    verifyTick,
  ];
}
