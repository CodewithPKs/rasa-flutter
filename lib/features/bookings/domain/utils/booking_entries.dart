import '../entities/my_bookings.dart';

/// A spa booking or an event ticket, so both fit in one list by date.
sealed class BookingEntry {
  const BookingEntry();

  DateTime? get when;

  /// Still ahead or going on, rather than over or called off.
  bool get isAhead;
}

class SpaEntry extends BookingEntry {
  const SpaEntry(this.item);
  final SpaBookingItem item;

  @override
  DateTime get when => item.scheduledAt;

  @override
  bool get isAhead => item.upcoming || item.status == 'in_progress';
}

class TicketEntry extends BookingEntry {
  const TicketEntry(this.item);
  final TicketItem item;

  static const _open = {'pending_payment', 'checked_in'};

  @override
  DateTime? get when => item.startAt;

  @override
  bool get isAhead =>
      item.upcoming ||
      (_open.contains(item.status) && (when?.isAfter(DateTime.now()) ?? false));
}

/// Everything booked, split in two: what is ahead with the soonest first,
/// and the rest with the latest first. A ticket with no date comes last.
({List<BookingEntry> ahead, List<BookingEntry> past}) splitBookings(
  List<SpaBookingItem> spa,
  List<TicketItem> tickets,
) {
  final all = <BookingEntry>[
    for (final b in spa) SpaEntry(b),
    for (final t in tickets) TicketEntry(t),
  ];
  int byDate(BookingEntry a, BookingEntry b, {required bool soonest}) {
    final x = a.when, y = b.when;
    if (x == null || y == null) {
      return x == y
          ? 0
          : x == null
          ? 1
          : -1;
    }
    return soonest ? x.compareTo(y) : y.compareTo(x);
  }

  return (
    ahead: all.where((e) => e.isAhead).toList()
      ..sort((a, b) => byDate(a, b, soonest: true)),
    past: all.where((e) => !e.isAhead).toList()
      ..sort((a, b) => byDate(a, b, soonest: false)),
  );
}
