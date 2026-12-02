import 'package:rasa/features/reviews/data/models/review_models.dart';

import '../../domain/entities/stay_entities.dart';

Map<String, dynamic> _m(Object? v) => v is Map<String, dynamic> ? v : const {};
List<dynamic> _l(Object? v) => v is List<dynamic> ? v : const [];
String _s(Object? v) => v?.toString() ?? '';
int _i(Object? v, [int d = 0]) => (v as num?)?.toInt() ?? d;
double _d(Object? v) => (v as num?)?.toDouble() ?? 0;
DateTime? _dt(Object? v) => v == null ? null : DateTime.tryParse(v.toString());

class NightRangeModel {
  const NightRangeModel({required this.from, required this.to});
  final String from;
  final String to;
  factory NightRangeModel.fromJson(Map<String, dynamic> j) =>
      NightRangeModel(from: _s(j['from']), to: _s(j['to']));
  Map<String, dynamic> toJson() => {'from': from, 'to': to};
  factory NightRangeModel.fromEntity(NightRange e) =>
      NightRangeModel(from: e.from, to: e.to);
  NightRange toEntity() => NightRange(from: from, to: to);

  static List<NightRange> listOf(Object? v) => _l(v)
      .whereType<Map<String, dynamic>>()
      .map((j) => NightRangeModel.fromJson(j).toEntity())
      .toList();
}

class StayRulesModel {
  const StayRulesModel(this.rules);
  final StayRules rules;
  factory StayRulesModel.fromJson(Map<String, dynamic> j) => StayRulesModel(
    StayRules(
      coupleFriendly: j['coupleFriendly'] == true,
      localIdsAccepted: j['localIdsAccepted'] != false,
      smokingAllowed: j['smokingAllowed'] == true,
      petsAllowed: j['petsAllowed'] == true,
      checkInFrom: _s(j['checkInFrom']).isEmpty
          ? '12:00'
          : _s(j['checkInFrom']),
      checkOutBy: _s(j['checkOutBy']).isEmpty ? '11:00' : _s(j['checkOutBy']),
      extra: _s(j['extra']),
    ),
  );
  Map<String, dynamic> toJson() => {
    'coupleFriendly': rules.coupleFriendly,
    'localIdsAccepted': rules.localIdsAccepted,
    'smokingAllowed': rules.smokingAllowed,
    'petsAllowed': rules.petsAllowed,
    'checkInFrom': rules.checkInFrom,
    'checkOutBy': rules.checkOutBy,
    'extra': rules.extra,
  };
  factory StayRulesModel.fromEntity(StayRules e) => StayRulesModel(e);
  StayRules toEntity() => rules;
}

class StayCardModel {
  const StayCardModel(this.card);
  final StayCard card;

  factory StayCardModel.fromJson(Map<String, dynamic> j) => StayCardModel(
    StayCard(
      id: _s(j['id'] ?? j['_id']),
      title: _s(j['title']),
      kind: StayKind.parse(j['kind']),
      city: _s(j['city']),
      area: _s(j['area']),
      photos: _l(j['photos']).map(_s).where((u) => u.isNotEmpty).toList(),
      pricePerNightMinor: _i(j['pricePerNightMinor']),
      cleaningFeeMinor: _i(j['cleaningFeeMinor']),
      maxGuests: _i(j['maxGuests'], 2),
      bedrooms: _i(j['bedrooms'], 1),
      beds: _i(j['beds'], 1),
      bathrooms: _i(j['bathrooms'], 1),
      ratingAvg: _d(j['ratingAvg']),
      ratingCount: _i(j['ratingCount']),
      coupleFriendly: j['coupleFriendly'] == true,
      instantBook: j['instantBook'] != false,
      distanceMeters: (j['distanceMeters'] as num?)?.toInt(),
    ),
  );

  Map<String, dynamic> toJson() => {
    'id': card.id,
    'title': card.title,
    'kind': card.kind.apiValue,
    'city': card.city,
    'area': card.area,
    'photos': card.photos,
    'pricePerNightMinor': card.pricePerNightMinor,
    'cleaningFeeMinor': card.cleaningFeeMinor,
    'maxGuests': card.maxGuests,
    'bedrooms': card.bedrooms,
    'beds': card.beds,
    'bathrooms': card.bathrooms,
    'ratingAvg': card.ratingAvg,
    'ratingCount': card.ratingCount,
    'coupleFriendly': card.coupleFriendly,
    'instantBook': card.instantBook,
    'distanceMeters': card.distanceMeters,
  };

  factory StayCardModel.fromEntity(StayCard e) => StayCardModel(e);
  StayCard toEntity() => card;
}

class StayHostModel {
  const StayHostModel(this.host);
  final StayHost host;
  factory StayHostModel.fromJson(Map<String, dynamic> j) => StayHostModel(
    StayHost(
      firstName: _s(j['firstName']).isEmpty ? 'Host' : _s(j['firstName']),
      photo: _s(j['photo']),
      selfieVerified: j['selfieVerified'] == true,
      idVerified: j['idVerified'] == true,
      memberSince: (j['memberSince'] as num?)?.toInt(),
      liveListings: _i(j['liveListings']),
      phone: _s(j['phone']),
    ),
  );
  Map<String, dynamic> toJson() => {
    'firstName': host.firstName,
    'photo': host.photo,
    'selfieVerified': host.selfieVerified,
    'idVerified': host.idVerified,
    'memberSince': host.memberSince,
    'liveListings': host.liveListings,
    'phone': host.phone,
  };
  factory StayHostModel.fromEntity(StayHost e) => StayHostModel(e);
  StayHost toEntity() => host;
}

class StayDetailModel {
  const StayDetailModel(this.detail);
  final StayDetail detail;
  factory StayDetailModel.fromJson(Map<String, dynamic> j) => StayDetailModel(
    StayDetail(
      card: StayCardModel.fromJson(j).toEntity(),
      description: _s(j['description']),
      amenities: _l(j['amenities']).map(_s).toList(),
      rules: StayRulesModel.fromJson(_m(j['rules'])).toEntity(),
      minNights: _i(j['minNights'], 1),
      maxNights: _i(j['maxNights'], 30),
      cancellationLine: _s(j['cancellationLine']),
      host: StayHostModel.fromJson(_m(j['host'])).toEntity(),
      unavailable: NightRangeModel.listOf(j['unavailable']),
      isMine: j['isMine'] == true,
    ),
  );
  Map<String, dynamic> toJson() => {
    ...StayCardModel(detail.card).toJson(),
    'description': detail.description,
    'amenities': detail.amenities,
    'rules': StayRulesModel(detail.rules).toJson(),
    'minNights': detail.minNights,
    'maxNights': detail.maxNights,
    'cancellationLine': detail.cancellationLine,
    'host': StayHostModel(detail.host).toJson(),
    'unavailable': detail.unavailable
        .map((r) => NightRangeModel.fromEntity(r).toJson())
        .toList(),
    'isMine': detail.isMine,
  };
  factory StayDetailModel.fromEntity(StayDetail e) => StayDetailModel(e);
  StayDetail toEntity() => detail;
}

class StayPriceModel {
  const StayPriceModel(this.price);
  final StayPrice price;
  factory StayPriceModel.fromJson(Map<String, dynamic> j) => StayPriceModel(
    StayPrice(
      nightlyMinor: _i(j['nightlyMinor']),
      nights: _i(j['nights'], 1),
      subtotalMinor: _i(j['subtotalMinor']),
      cleaningFeeMinor: _i(j['cleaningFeeMinor']),
      gstMinor: _i(j['gstMinor']),
      totalMinor: _i(j['totalMinor']),
    ),
  );
  Map<String, dynamic> toJson() => {
    'nightlyMinor': price.nightlyMinor,
    'nights': price.nights,
    'subtotalMinor': price.subtotalMinor,
    'cleaningFeeMinor': price.cleaningFeeMinor,
    'gstMinor': price.gstMinor,
    'totalMinor': price.totalMinor,
  };
  factory StayPriceModel.fromEntity(StayPrice e) => StayPriceModel(e);
  StayPrice toEntity() => price;
}

class StayQuoteModel {
  const StayQuoteModel(this.quote);
  final StayQuote quote;
  factory StayQuoteModel.fromJson(Map<String, dynamic> j) => StayQuoteModel(
    StayQuote(
      available: j['available'] == true,
      price: StayPriceModel.fromJson(_m(j['price'])).toEntity(),
      instantBook: j['instantBook'] != false,
      cancellationLine: _s(j['cancellationLine']),
    ),
  );
  Map<String, dynamic> toJson() => {
    'available': quote.available,
    'price': StayPriceModel(quote.price).toJson(),
    'instantBook': quote.instantBook,
    'cancellationLine': quote.cancellationLine,
  };
  factory StayQuoteModel.fromEntity(StayQuote e) => StayQuoteModel(e);
  StayQuote toEntity() => quote;
}

class TripModel {
  const TripModel(this.trip);
  final Trip trip;

  factory TripModel.fromJson(Map<String, dynamic> j) {
    final stay = _m(j['stay']);
    final loc = _m(stay['location']);
    final host = j['host'];
    return TripModel(
      Trip(
        id: _s(j['id'] ?? j['_id']),
        code: _s(j['code']),
        status: TripStatus.parse(j['status']),
        checkIn: _s(j['checkIn']),
        checkOut: _s(j['checkOut']),
        guests: _i(j['guests'], 1),
        note: _s(j['note']),
        price: StayPriceModel.fromJson(_m(j['price'])).toEntity(),
        refundMinor: _i(j['refundMinor']),
        cancelReason: _s(j['cancelReason']),
        cancellationLine: _s(j['cancellationLine']),
        hostRespondBy: _dt(j['hostRespondBy']),
        checkInCode: _s(j['checkInCode']),
        stayId: _s(stay['id']),
        stayTitle: _s(stay['title']),
        stayPlace: [
          _s(stay['area']),
          _s(stay['city']),
        ].where((s) => s.isNotEmpty).join(', '),
        stayPhoto: _s(stay['photo']),
        checkInFrom: _s(stay['checkInFrom']).isEmpty
            ? '12:00'
            : _s(stay['checkInFrom']),
        checkOutBy: _s(stay['checkOutBy']).isEmpty
            ? '11:00'
            : _s(stay['checkOutBy']),
        addressLine: _s(stay['addressLine']),
        landmark: _s(stay['landmark']),
        lat: (loc['lat'] as num?)?.toDouble(),
        lng: (loc['lng'] as num?)?.toDouble(),
        host: host is Map<String, dynamic>
            ? StayHostModel.fromJson(host).toEntity()
            : null,
        review: StayReviewStateModel.fromJson(_m(j['review'])).toEntity(),
      ),
    );
  }

  Map<String, dynamic> toJson() {
    final parts = trip.stayPlace.split(', ');
    return {
      'id': trip.id,
      'code': trip.code,
      'status': trip.status.apiValue,
      'checkIn': trip.checkIn,
      'checkOut': trip.checkOut,
      'guests': trip.guests,
      'note': trip.note,
      'price': StayPriceModel(trip.price).toJson(),
      'refundMinor': trip.refundMinor,
      'cancelReason': trip.cancelReason,
      'cancellationLine': trip.cancellationLine,
      'hostRespondBy': trip.hostRespondBy?.toUtc().toIso8601String(),
      'checkInCode': trip.checkInCode,
      'stay': {
        'id': trip.stayId,
        'title': trip.stayTitle,
        'area': parts.length > 1 ? parts.first : '',
        'city': parts.last,
        'photo': trip.stayPhoto,
        'checkInFrom': trip.checkInFrom,
        'checkOutBy': trip.checkOutBy,
        'addressLine': trip.addressLine,
        'landmark': trip.landmark,
        if (trip.lat != null && trip.lng != null)
          'location': {'lat': trip.lat, 'lng': trip.lng},
      },
      'host': trip.host == null ? null : StayHostModel(trip.host!).toJson(),
      'review': StayReviewStateModel(trip.review).toJson(),
    };
  }

  factory TripModel.fromEntity(Trip e) => TripModel(e);
  Trip toEntity() => trip;
}

/// The request body for create/update, and the parsed host listing.
class StayDraftModel {
  const StayDraftModel(this.draft);
  final StayDraft draft;

  factory StayDraftModel.fromJson(Map<String, dynamic> j) {
    final coords = _l(_m(j['location'])['coordinates']);
    return StayDraftModel(
      StayDraft(
        title: _s(j['title']),
        description: _s(j['description']),
        kind: StayKind.parse(j['kind']),
        city: _s(j['city']),
        area: _s(j['area']),
        addressLine: _s(j['addressLine']),
        landmark: _s(j['landmark']),
        lng: coords.length == 2
            ? _d(coords[0])
            : (j['lng'] as num?)?.toDouble(),
        lat: coords.length == 2
            ? _d(coords[1])
            : (j['lat'] as num?)?.toDouble(),
        photos: _l(j['photos']).map(_s).toList(),
        pricePerNightMinor: _i(j['pricePerNightMinor']),
        cleaningFeeMinor: _i(j['cleaningFeeMinor']),
        maxGuests: _i(j['maxGuests'], 2),
        bedrooms: _i(j['bedrooms'], 1),
        beds: _i(j['beds'], 1),
        bathrooms: _i(j['bathrooms'], 1),
        amenities: _l(j['amenities']).map(_s).toList(),
        rules: StayRulesModel.fromJson(_m(j['rules'])).toEntity(),
        minNights: _i(j['minNights'], 1),
        maxNights: _i(j['maxNights'], 30),
        instantBook: j['instantBook'] != false,
        cancellationPolicy: CancellationPolicyKind.parse(
          j['cancellationPolicy'],
        ),
        registrationNo: _s(j['registrationNo']),
      ),
    );
  }

  /// The API body (lat/lng flat, as the server's DTO expects).
  Map<String, dynamic> toJson() => {
    'title': draft.title.trim(),
    'description': draft.description.trim(),
    'kind': draft.kind.apiValue,
    'city': draft.city,
    'area': draft.area.trim(),
    'addressLine': draft.addressLine.trim(),
    'landmark': draft.landmark.trim(),
    'lat': draft.lat,
    'lng': draft.lng,
    'photos': draft.photos,
    'pricePerNightMinor': draft.pricePerNightMinor,
    'cleaningFeeMinor': draft.cleaningFeeMinor,
    'maxGuests': draft.maxGuests,
    'bedrooms': draft.bedrooms,
    'beds': draft.beds,
    'bathrooms': draft.bathrooms,
    'amenities': draft.amenities,
    'rules': StayRulesModel(draft.rules).toJson(),
    'minNights': draft.minNights,
    'maxNights': draft.maxNights,
    'instantBook': draft.instantBook,
    'cancellationPolicy': draft.cancellationPolicy.apiValue,
    'registrationNo': draft.registrationNo.trim(),
  };

  factory StayDraftModel.fromEntity(StayDraft e) => StayDraftModel(e);
  StayDraft toEntity() => draft;
}

class HostListingModel {
  const HostListingModel(this.listing);
  final HostListing listing;
  factory HostListingModel.fromJson(Map<String, dynamic> j) => HostListingModel(
    HostListing(
      id: _s(j['_id'] ?? j['id']),
      status: StayListingStatus.parse(j['status']),
      moderationNote: _s(j['moderationNote']),
      bookingCount: _i(j['bookingCount']),
      draft: StayDraftModel.fromJson(j).toEntity(),
      blockedDates: NightRangeModel.listOf(j['blockedDates']),
    ),
  );
  Map<String, dynamic> toJson() => {
    ...StayDraftModel(listing.draft).toJson(),
    '_id': listing.id,
    'status': listing.status.apiValue,
    'moderationNote': listing.moderationNote,
    'bookingCount': listing.bookingCount,
    'blockedDates': listing.blockedDates
        .map((r) => NightRangeModel.fromEntity(r).toJson())
        .toList(),
  };
  factory HostListingModel.fromEntity(HostListing e) => HostListingModel(e);
  HostListing toEntity() => listing;
}

class HostStatusModel {
  const HostStatusModel(this.status);
  final HostStatus status;
  factory HostStatusModel.fromJson(Map<String, dynamic> j) => HostStatusModel(
    HostStatus(
      selfieVerified: j['selfieVerified'] == true,
      idVerified: j['idVerified'] == true,
      listings: _i(j['listings']),
      payout: HostPayout(
        upiId: _s(_m(j['payout'])['upiId']),
        accountName: _s(_m(j['payout'])['accountName']),
      ),
    ),
  );
  Map<String, dynamic> toJson() => {
    'selfieVerified': status.selfieVerified,
    'idVerified': status.idVerified,
    'canPublish': status.canPublish,
    'listings': status.listings,
    'payout': {
      'upiId': status.payout.upiId,
      'accountName': status.payout.accountName,
    },
  };
  factory HostStatusModel.fromEntity(HostStatus e) => HostStatusModel(e);
  HostStatus toEntity() => status;
}

class HostBookingModel {
  const HostBookingModel(this.booking);
  final HostBooking booking;
  factory HostBookingModel.fromJson(Map<String, dynamic> j) {
    final stay = _m(j['stay']);
    final guest = _m(j['guest']);
    return HostBookingModel(
      HostBooking(
        id: _s(j['id'] ?? j['_id']),
        code: _s(j['code']),
        status: TripStatus.parse(j['status']),
        checkIn: _s(j['checkIn']),
        checkOut: _s(j['checkOut']),
        nights: _i(j['nights'], 1),
        guests: _i(j['guests'], 1),
        note: _s(j['note']),
        hostEarningMinor: _i(j['hostEarningMinor']),
        hostRespondBy: _dt(j['hostRespondBy']),
        stayTitle: _s(stay['title']),
        stayPhoto: _s(stay['photo']),
        guestFirstName: _s(guest['firstName']),
        guestPhoto: _s(guest['photo']),
        guestVerified: guest['selfieVerified'] == true,
        guestPhone: _s(guest['phone']),
        paidOut: j['hostPaidAt'] != null,
        guestRatingAvg: (guest['ratingAvg'] as num?)?.toDouble() ?? 0,
        guestRatingCount: _i(guest['ratingCount']),
        review: StayReviewStateModel.fromJson(_m(j['review'])).toEntity(),
      ),
    );
  }
  Map<String, dynamic> toJson() => {
    'id': booking.id,
    'code': booking.code,
    'status': booking.status.apiValue,
    'checkIn': booking.checkIn,
    'checkOut': booking.checkOut,
    'nights': booking.nights,
    'guests': booking.guests,
    'note': booking.note,
    'hostEarningMinor': booking.hostEarningMinor,
    'hostRespondBy': booking.hostRespondBy?.toUtc().toIso8601String(),
    'stay': {'title': booking.stayTitle, 'photo': booking.stayPhoto},
    'guest': {
      'firstName': booking.guestFirstName,
      'photo': booking.guestPhoto,
      'selfieVerified': booking.guestVerified,
      'phone': booking.guestPhone,
      'ratingAvg': booking.guestRatingAvg,
      'ratingCount': booking.guestRatingCount,
    },
    'hostPaidAt': booking.paidOut ? 'paid' : null,
    'review': StayReviewStateModel(booking.review).toJson(),
  };
  factory HostBookingModel.fromEntity(HostBooking e) => HostBookingModel(e);
  HostBooking toEntity() => booking;
}

class HostEarningsModel {
  const HostEarningsModel(this.earnings);
  final HostEarnings earnings;
  factory HostEarningsModel.fromJson(Map<String, dynamic> j) =>
      HostEarningsModel(
        HostEarnings(
          upcomingMinor: _i(_m(j['upcoming'])['totalMinor']),
          dueMinor: _i(_m(j['due'])['totalMinor']),
          paidMinor: _i(_m(j['paid'])['totalMinor']),
          commissionPercent: _i(j['commissionPercent'], 15),
        ),
      );
  Map<String, dynamic> toJson() => {
    'upcoming': {'totalMinor': earnings.upcomingMinor},
    'due': {'totalMinor': earnings.dueMinor},
    'paid': {'totalMinor': earnings.paidMinor},
    'commissionPercent': earnings.commissionPercent,
  };
  factory HostEarningsModel.fromEntity(HostEarnings e) => HostEarningsModel(e);
  HostEarnings toEntity() => earnings;
}
