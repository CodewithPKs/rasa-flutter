part of 'my_bookings_bloc.dart';

enum MyBookingsStatus { initial, loading, ready, failure }

class MyBookingsState extends Equatable {
  const MyBookingsState({
    this.status = MyBookingsStatus.initial,
    this.spa = const [],
    this.tickets = const [],
    this.busyId,
    this.failure,
    this.notice = '',
    this.tick = 0,
  });

  final MyBookingsStatus status;
  final List<SpaBookingItem> spa;
  final List<TicketItem> tickets;
  final String? busyId;
  final Failure? failure;

  /// One-shot message; [tick] changes every time.
  final String notice;
  final int tick;

  MyBookingsState copyWith({
    MyBookingsStatus? status,
    List<SpaBookingItem>? spa,
    List<TicketItem>? tickets,
    String? Function()? busyId,
    Failure? Function()? failure,
    String? notice,
    int? tick,
  }) => MyBookingsState(
    status: status ?? this.status,
    spa: spa ?? this.spa,
    tickets: tickets ?? this.tickets,
    busyId: busyId != null ? busyId() : this.busyId,
    failure: failure != null ? failure() : this.failure,
    notice: notice ?? this.notice,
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
    tick,
  ];
}
