part of 'stay_detail_bloc.dart';

enum StayDetailStatus { initial, loading, ready, failure }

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
    this.quoteError,
    this.reserving = false,
    this.pendingTripId,
    this.failure,
    this.bookedTrip,
    this.notice = '',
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

  /// Why these dates/guests can't be booked (shown under the price).
  final String? quoteError;
  final bool reserving;

  /// A booking already made for these dates, waiting for payment.
  final String? pendingTripId;
  final Failure? failure;

  /// One-shot: paid — open this trip.
  final Trip? bookedTrip;

  /// One-shot message; [tick] changes every time.
  final String notice;
  final int tick;

  /// One-shot: the guest must verify their selfie first.
  final int verifyTick;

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
    String? Function()? quoteError,
    bool? reserving,
    String? Function()? pendingTripId,
    Failure? Function()? failure,
    Trip? Function()? bookedTrip,
    String? notice,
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
    quoteError: quoteError != null ? quoteError() : this.quoteError,
    reserving: reserving ?? this.reserving,
    pendingTripId: pendingTripId != null ? pendingTripId() : this.pendingTripId,
    failure: failure != null ? failure() : this.failure,
    bookedTrip: bookedTrip != null ? bookedTrip() : this.bookedTrip,
    notice: notice ?? this.notice,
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
    quoteError,
    reserving,
    pendingTripId,
    failure,
    bookedTrip,
    notice,
    tick,
    verifyTick,
  ];
}
