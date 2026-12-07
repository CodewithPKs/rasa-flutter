part of 'my_bookings_bloc.dart';

enum MyBookingsStatus { initial, loading, ready, failure }

/// What happened when the user cancelled a spa booking. The page turns it
/// into words.
enum MyBookingsNotice {
  /// Cancelled; [MyBookingsState.refundMinor] is on its way back (0 when
  /// nothing is refunded).
  cancelled,

  /// The cancel failed; [MyBookingsState.noticeFailure] says why.
  cancelFailed,
}

class MyBookingsState extends Equatable {
  const MyBookingsState({
    this.status = MyBookingsStatus.initial,
    this.spa = const [],
    this.tickets = const [],
    this.busyId,
    this.failure,
    this.notice,
    this.noticeFailure,
    this.refundMinor = 0,
    this.tick = 0,
  });

  final MyBookingsStatus status;
  final List<SpaBookingItem> spa;
  final List<TicketItem> tickets;
  final String? busyId;
  final Failure? failure;

  /// One-shot outcome of a cancel; [tick] changes every time.
  final MyBookingsNotice? notice;

  /// Why the cancel failed, with [MyBookingsNotice.cancelFailed].
  final Failure? noticeFailure;

  /// What the cancelled booking refunds, in paise.
  final int refundMinor;
  final int tick;

  MyBookingsState copyWith({
    MyBookingsStatus? status,
    List<SpaBookingItem>? spa,
    List<TicketItem>? tickets,
    String? Function()? busyId,
    Failure? Function()? failure,
    MyBookingsNotice? notice,
    Failure? Function()? noticeFailure,
    int? refundMinor,
    int? tick,
  }) => MyBookingsState(
    status: status ?? this.status,
    spa: spa ?? this.spa,
    tickets: tickets ?? this.tickets,
    busyId: busyId != null ? busyId() : this.busyId,
    failure: failure != null ? failure() : this.failure,
    notice: notice ?? this.notice,
    noticeFailure: noticeFailure != null ? noticeFailure() : this.noticeFailure,
    refundMinor: refundMinor ?? this.refundMinor,
    tick: tick ?? this.tick,
  );

  @override
  List<Object?> get props => [
    status,
    spa,
    tickets,
    busyId,
    failure,
    notice,
    noticeFailure,
    refundMinor,
    tick,
  ];
}
