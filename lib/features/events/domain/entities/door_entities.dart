import 'package:equatable/equatable.dart';

/// An event the signed-in person hosts, with its numbers at the door.
class HostedEvent extends Equatable {
  const HostedEvent({
    required this.id,
    required this.title,
    required this.startAt,
    this.endAt,
    this.venue = '',
    this.city = '',
    this.sold = 0,
    this.checkedIn = 0,
  });

  final String id;
  final String title;
  final DateTime startAt;
  final DateTime? endAt;
  final String venue;
  final String city;

  /// People with a paid ticket, and how many of them are inside.
  final int sold;
  final int checkedIn;

  /// Without an end time an event counts as over half a day after its start.
  bool isOver(DateTime now) =>
      now.isAfter(endAt ?? startAt.add(const Duration(hours: 12)));

  @override
  List<Object?> get props => [
    id,
    title,
    startAt,
    endAt,
    venue,
    city,
    sold,
    checkedIn,
  ];
}

/// A ticket that was just let in.
class Admission extends Equatable {
  const Admission({
    required this.holderName,
    required this.quantity,
    required this.sold,
    required this.checkedIn,
  });

  final String holderName;

  /// How many people the ticket is for.
  final int quantity;
  final int sold;
  final int checkedIn;

  @override
  List<Object?> get props => [holderName, quantity, sold, checkedIn];
}
