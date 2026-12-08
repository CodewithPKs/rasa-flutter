import 'package:equatable/equatable.dart';
import 'package:rasa/features/reviews/domain/entities/review_entities.dart';

// The enums below carry only API values. What the user reads for each value
// is an entry in `StaysStrings` (lib/core/l10n), in the language they picked.

enum StayKind {
  entireHome('entire_home'),
  privateRoom('private_room');

  const StayKind(this.apiValue);
  final String apiValue;

  static StayKind parse(Object? v) => StayKind.values.firstWhere(
    (k) => k.apiValue == v,
    orElse: () => StayKind.entireHome,
  );
}

enum StayListingStatus {
  draft('draft'),
  live('live'),
  flagged('flagged'),
  paused('paused'),
  suspended('suspended');

  const StayListingStatus(this.apiValue);
  final String apiValue;

  static StayListingStatus parse(Object? v) =>
      StayListingStatus.values.firstWhere(
        (s) => s.apiValue == v,
        orElse: () => StayListingStatus.draft,
      );
}

enum TripStatus {
  pendingPayment('pending_payment'),
  requested('requested'),
  confirmed('confirmed'),
  checkedIn('checked_in'),
  completed('completed'),
  declined('declined'),
  expired('expired'),
  cancelledByGuest('cancelled_by_guest'),
  cancelledByHost('cancelled_by_host'),
  abandoned('abandoned');

  const TripStatus(this.apiValue);
  final String apiValue;

  static TripStatus parse(Object? v) => TripStatus.values.firstWhere(
    (s) => s.apiValue == v,
    orElse: () => TripStatus.pendingPayment,
  );

  bool get upcoming =>
      this == requested || this == confirmed || this == checkedIn;
}

enum CancellationPolicyKind {
  flexible('flexible'),
  moderate('moderate'),
  strict('strict');

  const CancellationPolicyKind(this.apiValue);
  final String apiValue;

  static CancellationPolicyKind parse(Object? v) => CancellationPolicyKind
      .values
      .firstWhere((p) => p.apiValue == v, orElse: () => flexible);
}

/// The amenities a host can tick. A listing saves each one's [apiValue],
/// the same in every language, so what hosts tick and guests see match.
enum StayAmenity {
  wifi('Wi-Fi'),
  ac('AC'),
  kitchen('Kitchen'),
  parking('Parking'),
  tv('TV'),
  washingMachine('Washing machine'),
  hotWater('Hot water'),
  powerBackup('Power backup'),
  workspace('Workspace'),
  balcony('Balcony'),
  fridge('Fridge'),
  lift('Lift');

  const StayAmenity(this.apiValue);
  final String apiValue;

  /// The amenity saved as [value]; null for one this app doesn't know.
  static StayAmenity? parse(String value) {
    for (final a in StayAmenity.values) {
      if (a.apiValue == value) return a;
    }
    return null;
  }
}

/// Something a draft still needs before it can be saved.
enum StayDraftGap { title, city, area, address, location, price }

/// A night range: the first night and the morning the guest leaves.
class NightRange extends Equatable {
  const NightRange({required this.from, required this.to});
  final String from; // YYYY-MM-DD
  final String to;
  @override
  List<Object?> get props => [from, to];
}

class StayRules extends Equatable {
  const StayRules({
    this.coupleFriendly = false,
    this.localIdsAccepted = true,
    this.smokingAllowed = false,
    this.petsAllowed = false,
    this.checkInFrom = '12:00',
    this.checkOutBy = '11:00',
    this.extra = '',
  });
  final bool coupleFriendly;
  final bool localIdsAccepted;
  final bool smokingAllowed;
  final bool petsAllowed;
  final String checkInFrom;
  final String checkOutBy;
  final String extra;

  StayRules copyWith({
    bool? coupleFriendly,
    bool? localIdsAccepted,
    bool? smokingAllowed,
    bool? petsAllowed,
    String? checkInFrom,
    String? checkOutBy,
    String? extra,
  }) => StayRules(
    coupleFriendly: coupleFriendly ?? this.coupleFriendly,
    localIdsAccepted: localIdsAccepted ?? this.localIdsAccepted,
    smokingAllowed: smokingAllowed ?? this.smokingAllowed,
    petsAllowed: petsAllowed ?? this.petsAllowed,
    checkInFrom: checkInFrom ?? this.checkInFrom,
    checkOutBy: checkOutBy ?? this.checkOutBy,
    extra: extra ?? this.extra,
  );

  @override
  List<Object?> get props => [
    coupleFriendly,
    localIdsAccepted,
    smokingAllowed,
    petsAllowed,
    checkInFrom,
    checkOutBy,
    extra,
  ];
}

/// A home in the browse list. Never carries the address.
class StayCard extends Equatable {
  const StayCard({
    required this.id,
    required this.title,
    this.kind = StayKind.entireHome,
    this.city = '',
    this.area = '',
    this.photos = const [],
    required this.pricePerNightMinor,
    this.cleaningFeeMinor = 0,
    this.maxGuests = 2,
    this.bedrooms = 1,
    this.beds = 1,
    this.bathrooms = 1,
    this.ratingAvg = 0,
    this.ratingCount = 0,
    this.coupleFriendly = false,
    this.instantBook = true,
    this.distanceMeters,
  });

  final String id;
  final String title;
  final StayKind kind;
  final String city;
  final String area;
  final List<String> photos;
  final int pricePerNightMinor;
  final int cleaningFeeMinor;
  final int maxGuests;
  final int bedrooms;
  final int beds;
  final int bathrooms;
  final double ratingAvg;
  final int ratingCount;
  final bool coupleFriendly;
  final bool instantBook;
  final int? distanceMeters;

  String get place => [area, city].where((s) => s.isNotEmpty).join(', ');

  @override
  List<Object?> get props => [
    id,
    title,
    kind,
    city,
    area,
    photos,
    pricePerNightMinor,
    cleaningFeeMinor,
    maxGuests,
    bedrooms,
    beds,
    bathrooms,
    ratingAvg,
    ratingCount,
    coupleFriendly,
    instantBook,
    distanceMeters,
  ];
}

class StayHost extends Equatable {
  const StayHost({
    required this.firstName,
    this.photo = '',
    this.selfieVerified = false,
    this.idVerified = false,
    this.memberSince,
    this.liveListings = 0,
    this.phone = '',
  });
  final String firstName;
  final String photo;
  final bool selfieVerified;
  final bool idVerified;
  final int? memberSince;
  final int liveListings;

  /// Only after a booking is confirmed.
  final String phone;

  @override
  List<Object?> get props => [
    firstName,
    photo,
    selfieVerified,
    idVerified,
    memberSince,
    liveListings,
    phone,
  ];
}

class StayDetail extends Equatable {
  const StayDetail({
    required this.card,
    this.description = '',
    this.amenities = const [],
    this.rules = const StayRules(),
    this.minNights = 1,
    this.maxNights = 30,
    this.cancellationLine = '',
    required this.host,
    this.unavailable = const [],
    this.isMine = false,
  });
  final StayCard card;
  final String description;
  final List<String> amenities;
  final StayRules rules;
  final int minNights;
  final int maxNights;
  final String cancellationLine;
  final StayHost host;
  final List<NightRange> unavailable;
  final bool isMine;

  @override
  List<Object?> get props => [
    card,
    description,
    amenities,
    rules,
    minNights,
    maxNights,
    cancellationLine,
    host,
    unavailable,
    isMine,
  ];
}

class StayPrice extends Equatable {
  const StayPrice({
    required this.nightlyMinor,
    required this.nights,
    required this.subtotalMinor,
    this.cleaningFeeMinor = 0,
    this.gstMinor = 0,
    required this.totalMinor,
  });
  final int nightlyMinor;
  final int nights;
  final int subtotalMinor;
  final int cleaningFeeMinor;
  final int gstMinor;
  final int totalMinor;
  @override
  List<Object?> get props => [
    nightlyMinor,
    nights,
    subtotalMinor,
    cleaningFeeMinor,
    gstMinor,
    totalMinor,
  ];
}

class StayQuote extends Equatable {
  const StayQuote({
    required this.available,
    required this.price,
    this.instantBook = true,
    this.cancellationLine = '',
  });
  final bool available;
  final StayPrice price;
  final bool instantBook;
  final String cancellationLine;
  @override
  List<Object?> get props => [available, price, instantBook, cancellationLine];
}

/// A guest's booking. Address, exact spot and the check-in code arrive only
/// once it's confirmed.
class Trip extends Equatable {
  const Trip({
    required this.id,
    required this.code,
    required this.status,
    required this.checkIn,
    required this.checkOut,
    this.guests = 1,
    this.note = '',
    required this.price,
    this.refundMinor = 0,
    this.cancelReason = '',
    this.cancellationLine = '',
    this.hostRespondBy,
    this.checkInCode = '',
    this.stayId = '',
    this.stayTitle = '',
    this.stayPlace = '',
    this.stayPhoto = '',
    this.checkInFrom = '12:00',
    this.checkOutBy = '11:00',
    this.addressLine = '',
    this.landmark = '',
    this.lat,
    this.lng,
    this.host,
    this.review = const StayReviewState(),
  });

  final String id;
  final String code;
  final TripStatus status;
  final String checkIn;
  final String checkOut;
  final int guests;
  final String note;
  final StayPrice price;
  final int refundMinor;
  final String cancelReason;
  final String cancellationLine;
  final DateTime? hostRespondBy;
  final String checkInCode;
  final String stayId;
  final String stayTitle;
  final String stayPlace;
  final String stayPhoto;
  final String checkInFrom;
  final String checkOutBy;
  final String addressLine;
  final String landmark;
  final double? lat;
  final double? lng;
  final StayHost? host;

  /// Reviews for a finished stay: mine, the host's about me, can I review.
  final StayReviewState review;

  bool get canCancel =>
      status == TripStatus.pendingPayment ||
      status == TripStatus.requested ||
      status == TripStatus.confirmed;

  @override
  List<Object?> get props => [
    id,
    code,
    status,
    checkIn,
    checkOut,
    guests,
    note,
    price,
    refundMinor,
    cancelReason,
    cancellationLine,
    hostRespondBy,
    checkInCode,
    stayId,
    stayTitle,
    stayPlace,
    stayPhoto,
    checkInFrom,
    checkOutBy,
    addressLine,
    landmark,
    lat,
    lng,
    host,
    review,
  ];
}

/// Everything a host types about their place.
class StayDraft extends Equatable {
  const StayDraft({
    this.title = '',
    this.description = '',
    this.kind = StayKind.entireHome,
    this.city = '',
    this.area = '',
    this.addressLine = '',
    this.landmark = '',
    this.lat,
    this.lng,
    this.photos = const [],
    this.pricePerNightMinor = 0,
    this.cleaningFeeMinor = 0,
    this.maxGuests = 2,
    this.bedrooms = 1,
    this.beds = 1,
    this.bathrooms = 1,
    this.amenities = const [],
    this.rules = const StayRules(),
    this.minNights = 1,
    this.maxNights = 30,
    this.instantBook = true,
    this.cancellationPolicy = CancellationPolicyKind.flexible,
    this.registrationNo = '',
  });

  final String title;
  final String description;
  final StayKind kind;
  final String city;
  final String area;
  final String addressLine;
  final String landmark;
  final double? lat;
  final double? lng;
  final List<String> photos;
  final int pricePerNightMinor;
  final int cleaningFeeMinor;
  final int maxGuests;
  final int bedrooms;
  final int beds;
  final int bathrooms;
  final List<String> amenities;
  final StayRules rules;
  final int minNights;
  final int maxNights;
  final bool instantBook;
  final CancellationPolicyKind cancellationPolicy;
  final String registrationNo;

  /// The least a night can cost: ₹100.
  static const int minPriceMinor = 10000;

  /// What's still missing before it can be saved, in this order.
  List<StayDraftGap> get missing => [
    if (title.trim().length < 3) StayDraftGap.title,
    if (city.isEmpty) StayDraftGap.city,
    if (area.trim().isEmpty) StayDraftGap.area,
    if (addressLine.trim().isEmpty) StayDraftGap.address,
    if (lat == null || lng == null) StayDraftGap.location,
    if (pricePerNightMinor < minPriceMinor) StayDraftGap.price,
  ];

  StayDraft copyWith({
    String? title,
    String? description,
    StayKind? kind,
    String? city,
    String? area,
    String? addressLine,
    String? landmark,
    double? lat,
    double? lng,
    List<String>? photos,
    int? pricePerNightMinor,
    int? cleaningFeeMinor,
    int? maxGuests,
    int? bedrooms,
    int? beds,
    int? bathrooms,
    List<String>? amenities,
    StayRules? rules,
    int? minNights,
    int? maxNights,
    bool? instantBook,
    CancellationPolicyKind? cancellationPolicy,
    String? registrationNo,
  }) => StayDraft(
    title: title ?? this.title,
    description: description ?? this.description,
    kind: kind ?? this.kind,
    city: city ?? this.city,
    area: area ?? this.area,
    addressLine: addressLine ?? this.addressLine,
    landmark: landmark ?? this.landmark,
    lat: lat ?? this.lat,
    lng: lng ?? this.lng,
    photos: photos ?? this.photos,
    pricePerNightMinor: pricePerNightMinor ?? this.pricePerNightMinor,
    cleaningFeeMinor: cleaningFeeMinor ?? this.cleaningFeeMinor,
    maxGuests: maxGuests ?? this.maxGuests,
    bedrooms: bedrooms ?? this.bedrooms,
    beds: beds ?? this.beds,
    bathrooms: bathrooms ?? this.bathrooms,
    amenities: amenities ?? this.amenities,
    rules: rules ?? this.rules,
    minNights: minNights ?? this.minNights,
    maxNights: maxNights ?? this.maxNights,
    instantBook: instantBook ?? this.instantBook,
    cancellationPolicy: cancellationPolicy ?? this.cancellationPolicy,
    registrationNo: registrationNo ?? this.registrationNo,
  );

  @override
  List<Object?> get props => [
    title,
    description,
    kind,
    city,
    area,
    addressLine,
    landmark,
    lat,
    lng,
    photos,
    pricePerNightMinor,
    cleaningFeeMinor,
    maxGuests,
    bedrooms,
    beds,
    bathrooms,
    amenities,
    rules,
    minNights,
    maxNights,
    instantBook,
    cancellationPolicy,
    registrationNo,
  ];
}

/// One of the host's own listings.
class HostListing extends Equatable {
  const HostListing({
    required this.id,
    required this.status,
    this.moderationNote = '',
    this.bookingCount = 0,
    required this.draft,
    this.blockedDates = const [],
  });
  final String id;
  final StayListingStatus status;
  final String moderationNote;
  final int bookingCount;
  final StayDraft draft;
  final List<NightRange> blockedDates;
  @override
  List<Object?> get props => [
    id,
    status,
    moderationNote,
    bookingCount,
    draft,
    blockedDates,
  ];
}

class HostStatus extends Equatable {
  const HostStatus({
    this.selfieVerified = false,
    this.idVerified = false,
    this.listings = 0,
    this.payout = const HostPayout(),
  });
  final bool selfieVerified;
  final bool idVerified;
  final int listings;

  /// Where head office sends the host's share.
  final HostPayout payout;
  bool get canPublish => selfieVerified && idVerified;
  @override
  List<Object?> get props => [selfieVerified, idVerified, listings, payout];
}

/// The host's UPI ID and the name on that account.
class HostPayout extends Equatable {
  const HostPayout({this.upiId = '', this.accountName = ''});
  final String upiId;
  final String accountName;
  bool get isSet => upiId.isNotEmpty;

  /// Same rule as the server: name@bank.
  static bool validUpi(String v) =>
      RegExp(r'^[\w.\-]{2,256}@[a-zA-Z]{2,64}$').hasMatch(v.trim());

  @override
  List<Object?> get props => [upiId, accountName];
}

/// A booking of one of my homes, as the host sees it.
class HostBooking extends Equatable {
  const HostBooking({
    required this.id,
    required this.code,
    required this.status,
    required this.checkIn,
    required this.checkOut,
    this.nights = 1,
    this.guests = 1,
    this.note = '',
    this.hostEarningMinor = 0,
    this.hostRespondBy,
    this.stayTitle = '',
    this.stayPhoto = '',
    this.guestFirstName = '',
    this.guestPhoto = '',
    this.guestVerified = false,
    this.guestPhone = '',
    this.paidOut = false,
    this.guestRatingAvg = 0,
    this.guestRatingCount = 0,
    this.review = const StayReviewState(),
  });
  final String id;
  final String code;
  final TripStatus status;
  final String checkIn;
  final String checkOut;
  final int nights;
  final int guests;
  final String note;
  final int hostEarningMinor;
  final DateTime? hostRespondBy;
  final String stayTitle;
  final String stayPhoto;
  final String guestFirstName;
  final String guestPhoto;
  final bool guestVerified;
  final String guestPhone;
  final bool paidOut;

  /// What other hosts said about this guest (public reviews only).
  final double guestRatingAvg;
  final int guestRatingCount;

  /// Reviews for a finished stay, from the host's side.
  final StayReviewState review;
  @override
  List<Object?> get props => [
    id,
    code,
    status,
    checkIn,
    checkOut,
    nights,
    guests,
    note,
    hostEarningMinor,
    hostRespondBy,
    stayTitle,
    stayPhoto,
    guestFirstName,
    guestPhoto,
    guestVerified,
    guestPhone,
    paidOut,
    guestRatingAvg,
    guestRatingCount,
    review,
  ];
}

class HostEarnings extends Equatable {
  const HostEarnings({
    this.upcomingMinor = 0,
    this.dueMinor = 0,
    this.paidMinor = 0,
    this.commissionPercent = 15,
  });
  final int upcomingMinor;
  final int dueMinor;
  final int paidMinor;
  final int commissionPercent;
  @override
  List<Object?> get props => [
    upcomingMinor,
    dueMinor,
    paidMinor,
    commissionPercent,
  ];
}

/// Search the guest is making.
class StaySearch extends Equatable {
  const StaySearch({
    this.lat,
    this.lng,
    this.city,
    this.checkIn,
    this.checkOut,
    this.guests = 2,
    this.coupleFriendly = false,
    this.kind,
  });
  final double? lat;
  final double? lng;
  final String? city;
  final String? checkIn;
  final String? checkOut;
  final int guests;
  final bool coupleFriendly;
  final StayKind? kind;

  @override
  List<Object?> get props => [
    lat,
    lng,
    city,
    checkIn,
    checkOut,
    guests,
    coupleFriendly,
    kind,
  ];
}
