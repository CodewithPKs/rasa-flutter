import 'package:equatable/equatable.dart';

/// One of my spa bookings, with the spa's name and photo.
class SpaBookingItem extends Equatable {
  const SpaBookingItem({
    required this.id,
    required this.code,
    required this.status,
    required this.serviceName,
    required this.scheduledAt,
    this.durationMin = 60,
    this.atHome = false,
    this.totalMinor = 0,
    this.refundMinor = 0,
    this.spaName = '',
    this.spaPlace = '',
    this.spaPhoto = '',
    this.freeCancelUntil,
    this.canReview = false,
    this.reviewed = false,
  });
  final String id;
  final String code;

  /// pending_payment, confirmed, in_progress, completed, cancelled, no_show, refunded.
  final String status;
  final String serviceName;
  final DateTime scheduledAt;
  final int durationMin;
  final bool atHome;
  final int totalMinor;
  final int refundMinor;
  final String spaName;
  final String spaPlace;
  final String spaPhoto;

  /// Cancelling before this gets a full refund.
  final DateTime? freeCancelUntil;

  /// The visit is over and not rated yet (open for 30 days).
  final bool canReview;
  final bool reviewed;

  bool get upcoming =>
      (status == 'confirmed' || status == 'pending_payment') &&
      scheduledAt.isAfter(DateTime.now().subtract(const Duration(hours: 1)));

  bool get canCancel => status == 'confirmed' || status == 'pending_payment';

  @override
  List<Object?> get props => [
    id,
    code,
    status,
    serviceName,
    scheduledAt,
    durationMin,
    atHome,
    totalMinor,
    refundMinor,
    spaName,
    spaPlace,
    spaPhoto,
    freeCancelUntil,
    canReview,
    reviewed,
  ];
}

/// One of my event tickets.
class TicketItem extends Equatable {
  const TicketItem({
    required this.id,
    required this.code,
    required this.status,
    this.quantity = 1,
    this.totalMinor = 0,
    this.eventId = '',
    this.eventTitle = '',
    this.startAt,
    this.venue = '',
    this.city = '',
    this.photo = '',
  });
  final String id;
  final String code;

  /// pending_payment, confirmed, checked_in, cancelled, refunded.
  final String status;
  final int quantity;
  final int totalMinor;
  final String eventId;
  final String eventTitle;
  final DateTime? startAt;
  final String venue;
  final String city;
  final String photo;

  bool get upcoming =>
      status == 'confirmed' &&
      (startAt == null ||
          startAt!.isAfter(DateTime.now().subtract(const Duration(hours: 6))));

  @override
  List<Object?> get props => [
    id,
    code,
    status,
    quantity,
    totalMinor,
    eventId,
    eventTitle,
    startAt,
    venue,
    city,
    photo,
  ];
}
