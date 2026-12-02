import '../../domain/entities/my_bookings.dart';

Map<String, dynamic> _m(Object? v) => v is Map<String, dynamic> ? v : const {};
String _s(Object? v) => v?.toString() ?? '';
DateTime? _dt(Object? v) =>
    v == null ? null : DateTime.tryParse(v.toString())?.toLocal();

class SpaBookingItemModel {
  const SpaBookingItemModel(this.item);
  final SpaBookingItem item;

  factory SpaBookingItemModel.fromJson(Map<String, dynamic> j) {
    final spa = _m(j['spa']);
    return SpaBookingItemModel(
      SpaBookingItem(
        id: _s(j['_id'] ?? j['id']),
        code: _s(j['code']),
        status: _s(j['status']),
        serviceName: _s(j['serviceName']),
        scheduledAt: _dt(j['scheduledAt']) ?? DateTime.now(),
        durationMin: (j['durationMin'] as num?)?.toInt() ?? 60,
        atHome: j['mode'] == 'at_home',
        totalMinor: (_m(j['price'])['total'] as num?)?.toInt() ?? 0,
        refundMinor: (j['refundMinor'] as num?)?.toInt() ?? 0,
        spaName: _s(spa['name']),
        spaPlace: [
          _s(spa['area']),
          _s(spa['city']),
        ].where((s) => s.isNotEmpty).join(', '),
        spaPhoto: _s(spa['photo']),
        freeCancelUntil: _dt(j['freeCancelUntil']),
        canReview: j['canReview'] == true,
        reviewed: j['reviewed'] == true,
      ),
    );
  }

  Map<String, dynamic> toJson() {
    final place = item.spaPlace.split(', ');
    return {
      '_id': item.id,
      'code': item.code,
      'status': item.status,
      'serviceName': item.serviceName,
      'scheduledAt': item.scheduledAt.toUtc().toIso8601String(),
      'durationMin': item.durationMin,
      'mode': item.atHome ? 'at_home' : 'at_spa',
      'price': {'total': item.totalMinor},
      'refundMinor': item.refundMinor,
      'spa': {
        'name': item.spaName,
        'area': place.length > 1 ? place.first : '',
        'city': place.last,
        'photo': item.spaPhoto,
      },
      'freeCancelUntil': item.freeCancelUntil?.toUtc().toIso8601String(),
      'canReview': item.canReview,
      'reviewed': item.reviewed,
    };
  }

  factory SpaBookingItemModel.fromEntity(SpaBookingItem e) =>
      SpaBookingItemModel(e);
  SpaBookingItem toEntity() => item;
}

class TicketItemModel {
  const TicketItemModel(this.item);
  final TicketItem item;

  factory TicketItemModel.fromJson(Map<String, dynamic> j) {
    final e = _m(j['event']);
    return TicketItemModel(
      TicketItem(
        id: _s(j['_id'] ?? j['id']),
        code: _s(j['code']),
        status: _s(j['status']),
        quantity: (j['quantity'] as num?)?.toInt() ?? 1,
        totalMinor: (j['totalMinor'] as num?)?.toInt() ?? 0,
        eventId: _s(e['id'] ?? j['eventId']),
        eventTitle: _s(e['title']),
        startAt: _dt(e['startAt']),
        venue: _s(e['venue']),
        city: _s(e['city']),
        photo: _s(e['photo']),
      ),
    );
  }

  Map<String, dynamic> toJson() => {
    '_id': item.id,
    'code': item.code,
    'status': item.status,
    'quantity': item.quantity,
    'totalMinor': item.totalMinor,
    'event': {
      'id': item.eventId,
      'title': item.eventTitle,
      'startAt': item.startAt?.toUtc().toIso8601String(),
      'venue': item.venue,
      'city': item.city,
      'photo': item.photo,
    },
  };

  factory TicketItemModel.fromEntity(TicketItem e) => TicketItemModel(e);
  TicketItem toEntity() => item;
}
