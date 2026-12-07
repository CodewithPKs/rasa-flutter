import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/features/location/domain/entities/user_location.dart';
import 'package:rasa/features/location/domain/repositories/location_repository.dart';
import 'package:rasa/features/payments/domain/entities/checkout_info.dart';
import 'package:rasa/features/payments/domain/repositories/payment_repository.dart';
import 'package:rasa/features/stays/domain/entities/stay_entities.dart';
import 'package:rasa/features/stays/domain/repositories/stays_repository.dart';

const kTestStay = StayCard(
  id: 's1',
  title: 'Sunny room near the lake',
  kind: StayKind.privateRoom,
  city: 'Bhopal',
  area: 'Arera Colony',
  photos: ['https://cdn.example.com/a.jpg'],
  pricePerNightMinor: 150000,
  cleaningFeeMinor: 20000,
  maxGuests: 2,
  coupleFriendly: true,
  distanceMeters: 1800,
);

const kTestDetail = StayDetail(
  card: kTestStay,
  description: 'Bright room with a balcony.',
  amenities: ['Wi-Fi', 'AC'],
  rules: StayRules(coupleFriendly: true),
  cancellationLine: 'Full refund up to 24 hours before check-in.',
  host: StayHost(
    firstName: 'Meera',
    selfieVerified: true,
    idVerified: true,
    memberSince: 2026,
  ),
);

const kTestPrice = StayPrice(
  nightlyMinor: 150000,
  nights: 2,
  subtotalMinor: 300000,
  cleaningFeeMinor: 20000,
  gstMinor: 16000,
  totalMinor: 336000,
);

Trip testTrip({TripStatus status = TripStatus.confirmed}) => Trip(
  id: 't1',
  code: 'ST-123456',
  status: status,
  checkIn: '2030-01-10',
  checkOut: '2030-01-12',
  guests: 2,
  price: kTestPrice,
  checkInCode: status == TripStatus.confirmed ? '4821' : '',
  stayId: 's1',
  stayTitle: 'Sunny room near the lake',
  stayPlace: 'Arera Colony, Bhopal',
  addressLine: status == TripStatus.confirmed ? 'House 12, E-4' : '',
  lat: status == TripStatus.confirmed ? 23.21 : null,
  lng: status == TripStatus.confirmed ? 77.43 : null,
  host: const StayHost(firstName: 'Meera', phone: '919876543210'),
  cancellationLine: 'Full refund up to 24 hours before check-in.',
);

/// In-memory [StaysRepository]; set the `*Failure` fields to steer a test.
class FakeStaysRepository implements StaysRepository {
  Failure? bookFailure;
  Failure? publishFailure;
  HostStatus status = const HostStatus(selfieVerified: true, idVerified: true);
  final List<String> booked = [];
  final List<StayDraft> saved = [];
  final List<String> accepted = [];
  List<HostListing> listings = [
    HostListing(
      id: 'l1',
      status: StayListingStatus.draft,
      draft: StayDraft(
        title: 'My flat',
        city: 'Bhopal',
        area: 'Kolar',
        addressLine: 'Flat 3',
        lat: 23.2,
        lng: 77.4,
        pricePerNightMinor: 120000,
      ),
    ),
  ];
  List<HostBooking> bookings = const [
    HostBooking(
      id: 'b1',
      code: 'ST-111111',
      status: TripStatus.requested,
      checkIn: '2030-01-10',
      checkOut: '2030-01-12',
      nights: 2,
      guests: 2,
      hostEarningMinor: 272000,
      stayTitle: 'My flat',
      guestFirstName: 'Aman',
      guestVerified: true,
    ),
  ];

  @override
  Future<Either<Failure, List<StayCard>>> browse(StaySearch search) async =>
      const Right([kTestStay]);

  @override
  Future<Either<Failure, StayDetail>> detail(String stayId) async =>
      const Right(kTestDetail);

  @override
  Future<Either<Failure, StayQuote>> quote(
    String stayId, {
    required String checkIn,
    required String checkOut,
    required int guests,
  }) async => const Right(StayQuote(available: true, price: kTestPrice));

  @override
  Future<Either<Failure, Trip>> book(
    String stayId, {
    required String checkIn,
    required String checkOut,
    required int guests,
    String note = '',
  }) async {
    if (bookFailure != null) return Left(bookFailure!);
    booked.add('$stayId:$checkIn:$checkOut:$guests');
    return Right(testTrip(status: TripStatus.pendingPayment));
  }

  @override
  Future<Either<Failure, List<Trip>>> trips() async => Right(
    tripsAnswer ?? [testTrip(), testTrip(status: TripStatus.cancelledByGuest)],
  );

  /// What the trips list returns (one upcoming, one cancelled when null).
  List<Trip>? tripsAnswer;

  @override
  Future<Either<Failure, Trip>> trip(String bookingId) async =>
      Right(tripAnswer ?? testTrip());

  /// What opening one trip returns (a confirmed trip when null).
  Trip? tripAnswer;

  @override
  Future<Either<Failure, Trip>> cancelTrip(
    String bookingId,
    String reason,
  ) async => Right(testTrip(status: TripStatus.cancelledByGuest));

  @override
  Future<Either<Failure, HostStatus>> hostStatus() async => Right(status);

  final List<HostPayout> payoutsSent = [];

  @override
  Future<Either<Failure, HostStatus>> setPayout(HostPayout payout) async {
    payoutsSent.add(payout);
    status = HostStatus(
      selfieVerified: status.selfieVerified,
      idVerified: status.idVerified,
      listings: status.listings,
      payout: HostPayout(
        upiId: payout.upiId.toLowerCase(),
        accountName: payout.accountName,
      ),
    );
    return Right(status);
  }

  @override
  Future<Either<Failure, List<HostListing>>> myListings() async =>
      Right(listings);

  @override
  Future<Either<Failure, HostListing>> saveListing(
    String? stayId,
    StayDraft draft,
  ) async {
    saved.add(draft);
    return Right(
      HostListing(
        id: stayId ?? 'new1',
        status: StayListingStatus.draft,
        draft: draft,
      ),
    );
  }

  @override
  Future<Either<Failure, HostListing>> publish(String stayId) async {
    if (publishFailure != null) return Left(publishFailure!);
    return Right(
      HostListing(
        id: stayId,
        status: StayListingStatus.live,
        draft: saved.isEmpty ? const StayDraft() : saved.last,
      ),
    );
  }

  @override
  Future<Either<Failure, HostListing>> setPaused(
    String stayId,
    bool paused,
  ) async => Right(
    HostListing(
      id: stayId,
      status: paused ? StayListingStatus.paused : StayListingStatus.live,
      draft: listings.first.draft,
    ),
  );

  @override
  Future<Either<Failure, HostListing>> setBlockedDates(
    String stayId,
    List<NightRange> ranges,
  ) async => Right(
    HostListing(
      id: stayId,
      status: StayListingStatus.live,
      draft: listings.first.draft,
      blockedDates: ranges,
    ),
  );

  @override
  Future<Either<Failure, List<HostBooking>>> hostBookings() async =>
      Right(bookings);

  HostBooking _with(String id, TripStatus status) {
    final b = bookings.firstWhere((x) => x.id == id);
    return HostBooking(
      id: b.id,
      code: b.code,
      status: status,
      checkIn: b.checkIn,
      checkOut: b.checkOut,
      nights: b.nights,
      guests: b.guests,
      hostEarningMinor: b.hostEarningMinor,
      stayTitle: b.stayTitle,
      guestFirstName: b.guestFirstName,
      guestVerified: b.guestVerified,
    );
  }

  @override
  Future<Either<Failure, HostBooking>> accept(String bookingId) async {
    accepted.add(bookingId);
    return Right(_with(bookingId, TripStatus.confirmed));
  }

  @override
  Future<Either<Failure, HostBooking>> decline(
    String bookingId,
    String reason,
  ) async => Right(_with(bookingId, TripStatus.declined));

  @override
  Future<Either<Failure, HostBooking>> cancelAsHost(
    String bookingId,
    String reason,
  ) async => Right(_with(bookingId, TripStatus.cancelledByHost));

  @override
  Future<Either<Failure, HostBooking>> checkIn(
    String bookingId,
    String code,
  ) async => Right(_with(bookingId, TripStatus.checkedIn));

  @override
  Future<Either<Failure, HostEarnings>> earnings() async =>
      const Right(HostEarnings(upcomingMinor: 272000));

  @override
  Future<Either<Failure, String>> uploadPhoto(
    List<int> bytes,
    String contentType,
  ) async => const Right('https://cdn.example.com/stays/u/p.jpg');

  @override
  Future<Either<Failure, ({double lat, double lng})?>>
  currentPosition() async => const Right((lat: 23.2105, lng: 77.4369));
}

/// A dev-mode server: checkout returns a stub order, verify succeeds.
class FakeDevPayments implements PaymentRepository {
  final List<String> paid = [];

  @override
  Future<Either<Failure, CheckoutInfo>> checkout({
    required PaymentPurpose purpose,
    String? referenceId,
    String? plan,
  }) async {
    paid.add('${purpose.api}:$referenceId');
    return const Right(
      CheckoutInfo(
        razorpayOrderId: 'order_dev_1',
        amountMinor: 336000,
        currency: 'INR',
        keyId: '',
        live: false,
        devPaymentId: 'pay_dev_1',
      ),
    );
  }

  @override
  Future<Either<Failure, Unit>> verify({
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  }) async => const Right(unit);
}

/// A device that's already in Bhopal.
class FakeLocationRepository implements LocationRepository {
  final UserLocation here = UserLocation.ofCity(cityNamed('Bhopal')!);

  @override
  Future<UserLocation?> saved() async => here;

  @override
  Future<Either<Failure, UserLocation>> detect() async => Right(here);

  @override
  Future<Either<Failure, UserLocation>> save(UserLocation location) async =>
      Right(location);
}
