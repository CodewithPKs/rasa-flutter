import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart' hide State;
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/services/external_actions.dart';
import 'package:rasa/core/services/payments/payment_gateway.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/widgets/page_header.dart';
import 'package:rasa/features/location/domain/usecases/location_usecases.dart';
import 'package:rasa/features/location/presentation/bloc/location_bloc.dart';
import 'package:rasa/features/location/presentation/widgets/location_chip.dart';
import 'package:rasa/features/payments/domain/repositories/payment_repository.dart';
import 'package:rasa/features/payments/domain/services/payment_flow.dart';
import 'package:rasa/features/reviews/domain/repositories/reviews_repository.dart';
import 'package:rasa/features/saved/domain/entities/saved_place.dart';
import 'package:rasa/features/saved/domain/repositories/saved_repository.dart';
import 'package:rasa/features/saved/domain/usecases/saved_usecases.dart';
import 'package:rasa/features/saved/presentation/bloc/saved_bloc.dart';
import 'package:rasa/features/stays/domain/entities/stay_entities.dart';
import 'package:rasa/features/stays/domain/repositories/stays_repository.dart';
import 'package:rasa/features/stays/presentation/browse/bloc/stays_browse_bloc.dart';
import 'package:rasa/features/stays/presentation/browse/pages/stays_page.dart';
import 'package:rasa/features/stays/presentation/detail/pages/stay_detail_page.dart';
import 'package:rasa/features/stays/presentation/host/pages/host_home_page.dart';
import 'package:rasa/features/stays/presentation/host_editor/pages/listing_editor_page.dart';
import 'package:rasa/features/stays/presentation/trips/pages/trip_detail_page.dart';
import 'package:rasa/features/stays/presentation/trips/pages/trips_page.dart';
import 'package:rasa/features/stays/presentation/widgets/stay_card.dart';
import 'package:rasa/features/stays/presentation/widgets/stay_format.dart';

import '../../helpers/fake_payment_gateway.dart';
import '../../helpers/fake_reviews.dart';
import '../../helpers/fake_safety.dart';
import '../../helpers/fake_stays.dart';
import '../../helpers/preview.dart';

const _lakeHouse = StayCard(
  id: 's2',
  title: 'The long verandah house with a garden by the upper lake',
  city: 'Bhopal',
  area: 'Shyamla Hills',
  photos: ['https://x/verandah.jpg', 'https://x/garden.jpg'],
  pricePerNightMinor: 1250000,
  maxGuests: 6,
  bedrooms: 3,
  beds: 4,
  bathrooms: 2,
  ratingAvg: 4.8,
  ratingCount: 12,
  instantBook: false,
  distanceMeters: 5200,
);

class _Stays extends FakeStaysRepository {
  Failure? detailFailure;
  bool empty = false;
  HostEarnings money = const HostEarnings(
    dueMinor: 1845000,
    upcomingMinor: 680000,
    paidMinor: 9240000,
  );

  @override
  Future<Either<Failure, HostEarnings>> earnings() async => Right(money);

  @override
  Future<Either<Failure, List<StayCard>>> browse(StaySearch search) async =>
      Right(empty ? const [] : const [kTestStay, _lakeHouse]);

  @override
  Future<Either<Failure, StayDetail>> detail(String stayId) async =>
      detailFailure != null
      ? Left(detailFailure!)
      : Right(
          StayDetail(
            card: stayId == 's2' ? _lakeHouse : kTestStay,
            description: kTestDetail.description,
            amenities: [for (final a in StayAmenity.values) a.apiValue],
            rules: const StayRules(extra: 'Quiet after 10 pm'),
            cancellationLine: kTestDetail.cancellationLine,
            host: kTestDetail.host,
          ),
        );
}

class _Shelf implements SavedRepository {
  final List<SavedPlace> opened = [];
  final List<SavedPlace> toggled = [];

  @override
  Future<Either<Failure, PlaceShelf>> places() async =>
      const Right(PlaceShelf());
  @override
  Future<Either<Failure, PlaceShelf>> toggle(SavedPlace place) async {
    toggled.add(place);
    return Right(PlaceShelf(saved: [place]));
  }

  @override
  Future<Either<Failure, PlaceShelf>> remember(SavedPlace place) async {
    opened.add(place);
    return const Right(PlaceShelf());
  }
}

const _confirmedGuest = HostBooking(
  id: 'b2',
  code: 'ST-222222',
  status: TripStatus.confirmed,
  checkIn: '2030-01-20',
  checkOut: '2030-01-23',
  nights: 3,
  guests: 2,
  hostEarningMinor: 408000,
  stayTitle: 'My flat',
  guestFirstName: 'Ritika',
  guestPhone: '919800000000',
  guestRatingAvg: 4.5,
  guestRatingCount: 2,
);

const _listing = HostListing(
  id: 'l2',
  status: StayListingStatus.live,
  bookingCount: 7,
  draft: StayDraft(
    title: 'Sunny room near the lake',
    description: 'Bright room with a balcony.',
    city: 'Bhopal',
    area: 'Arera Colony',
    addressLine: 'House 12, E-4',
    lat: 23.2,
    lng: 77.4,
    photos: ['https://x/1.jpg', 'https://x/2.jpg', 'https://x/3.jpg'],
    pricePerNightMinor: 150000,
    amenities: ['Wi-Fi', 'AC'],
  ),
  blockedDates: [NightRange(from: '2030-02-01', to: '2030-02-04')],
);

Trip _trip(String id, TripStatus status) => Trip(
  id: id,
  code: 'ST-123456',
  status: status,
  checkIn: '2030-01-10',
  checkOut: '2030-01-12',
  guests: 2,
  price: kTestPrice,
  stayTitle: 'Sunny room near the lake',
  stayPlace: 'Arera Colony, Bhopal',
  stayPhoto: 'https://x/$id.jpg',
);

void main() {
  late _Stays stays;
  late _Shelf shelf;
  late FakeExternalActions actions;
  late LocationBloc location;
  late SavedBloc saved;

  setUp(() {
    stays = _Stays();
    stays
      ..bookings = [...stays.bookings, _confirmedGuest]
      ..listings = [...stays.listings, _listing];
    stays.tripsAnswer = [
      _trip('t1', TripStatus.confirmed),
      _trip('t2', TripStatus.requested),
      _trip('t3', TripStatus.expired),
    ];
    shelf = _Shelf();
    actions = FakeExternalActions();
    final places = FakeLocationRepository();
    location = LocationBloc(
      getSaved: GetSavedLocation(places),
      detect: DetectLocation(places),
      save: SaveLocation(places),
    );
    saved = SavedBloc(
      getPlaces: GetSavedPlaces(shelf),
      toggle: ToggleSavedPlace(shelf),
      remember: RememberPlace(shelf),
    );
    sl
      ..registerSingleton<StaysRepository>(stays)
      ..registerSingleton<PaymentRepository>(FakeDevPayments())
      ..registerSingleton<PaymentGateway>(FakePaymentGateway())
      ..registerSingleton<ExternalActions>(actions)
      ..registerSingleton<ReviewsRepository>(FakeReviewsRepository())
      ..registerLazySingleton(
        () => PaymentFlow(repository: sl(), gateway: sl()),
      );
    registerStaysFeature();
    registerReviewsFeature();
  });
  tearDown(() async {
    await location.close();
    await saved.close();
    await sl.reset();
  });

  Future<void> pump(
    WidgetTester tester,
    Widget page, {
    bool dark = false,
    double scale = 1.3,
    double width = 360,
    double height = 800,
    AppStrings? strings,
  }) async {
    usePhone(tester, width: width, height: height);
    await preparePreview(tester);
    await tester.pumpWidget(
      MultiBlocProvider(
        key: UniqueKey(),
        providers: [
          BlocProvider.value(value: location),
          BlocProvider.value(value: saved),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: dark ? AppTheme.dark : AppTheme.light,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(scale),
              padding: const EdgeInsets.only(top: 24),
            ),
            child: AppStringsScope(
              strings: strings ?? AppStrings.english,
              child: child!,
            ),
          ),
          home: page,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 50));
  }

  /// Scrolls to the end, so every part is laid out, then checks for errors.
  Future<void> walk(WidgetTester tester) async {
    expect(tester.takeException(), isNull);
    for (var i = 0; i < 14; i++) {
      // Near the edge, where no slider or sideways list is in the way.
      await tester.dragFrom(const Offset(4, 640), const Offset(0, -500));
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull);
    }
  }

  Widget dated(String id) =>
      StayDetailPage(stayId: id, checkIn: '2030-01-10', checkOut: '2030-01-12');
  final pages = <String, Widget Function()>{
    'browse': () => const StaysPage(),
    'detail': () => dated('s2'),
    'trips': () => const TripsPage(),
    'trip': () => TripDetailPage(tripId: 't1', initial: testTrip()),
    'host': () => const HostHomePage(),
    'editor': () => const ListingEditorPage(listing: _listing),
  };

  for (final dark in [false, true]) {
    final theme = dark ? 'dark' : 'light';
    for (final MapEntry(key: name, value: page) in pages.entries) {
      testWidgets('$name fits 360 px at 1.3 text in $theme', (tester) async {
        await pump(tester, page(), dark: dark, strings: AppStrings.hinglish);
        await walk(tester);
        await pump(tester, page(), dark: dark);
        await tester.pump(const Duration(milliseconds: 1400));
        await shoot(tester, 'stays_${name}_360_$theme');
        await walk(tester);
      });

      testWidgets('picture of $name in $theme', (tester) async {
        await pump(
          tester,
          page(),
          dark: dark,
          scale: 1,
          width: 390,
          height: name == 'trips' ? 900 : 2900,
        );
        // Once every block has arrived.
        await tester.pump(const Duration(milliseconds: 1400));
        expect(tester.takeException(), isNull);
        await shoot(tester, 'stays_${name}_$theme');
      });
    }
  }

  testWidgets('pictures of the quieter states', (tester) async {
    Future<void> picture(String name, Widget page) async {
      await pump(tester, page, scale: 1, width: 390, height: 844);
      await tester.pump(const Duration(milliseconds: 1400));
      expect(tester.takeException(), isNull);
      await shoot(tester, 'stays_$name');
    }

    stays
      ..empty = true
      ..tripsAnswer = const []
      ..listings = const []
      ..bookings = const []
      ..status = const HostStatus(selfieVerified: true);
    await picture('empty', const StaysPage());
    await picture('trips_empty', const TripsPage());
    await picture('host_new', const HostHomePage());
    await picture('editor_new', const ListingEditorPage());
  });

  testWidgets('picked dates fit the search at 360 px and can be cleared', (
    tester,
  ) async {
    for (final strings in [AppStrings.hinglish, AppStrings.english]) {
      await pump(tester, const StaysPage(), strings: strings);
      tester
          .element(find.byKey(const Key('stays_dates')))
          .read<StaysBrowseBloc>()
          .add(const StaysDatesChanged('2030-09-28', '2030-10-12'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1400));
      expect(tester.takeException(), isNull);
      expect(find.text('28 Sep'), findsOneWidget);
    }
    await shoot(tester, 'stays_browse_dated');
    await tester.tap(find.byKey(const Key('stays_clearDates')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1400));
    expect(find.text(AppStrings.english.stays.anyDates), findsOneWidget);
  });

  testWidgets('large earnings count up once and fit 360 px', (tester) async {
    stays.money = const HostEarnings(
      dueMinor: 123456700,
      upcomingMinor: 98765400,
      paidMinor: 1234567800,
    );
    await pump(tester, const HostHomePage());
    await tester.pump(const Duration(milliseconds: 1400));
    expect(tester.takeException(), isNull);
    expect(find.text(inr(123456700)), findsOneWidget);
    await shoot(tester, 'stays_host_large');
    await tester.tap(find.byKey(const Key('host_payoutEdit')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(tester.takeException(), isNull);
    await shoot(tester, 'stays_host_payout');
  });

  testWidgets('inside Explore there is no header and no place', (tester) async {
    await pump(tester, const Scaffold(body: StaysPage(embedded: true)));
    expect(find.byType(PageHeader), findsNothing);
    expect(find.byType(LocationChip), findsNothing);
    expect(find.byType(Scaffold), findsOneWidget);
    expect(find.byKey(const Key('stays_dates')), findsOneWidget);
    expect(find.byKey(const Key('stayCard_s1')), findsOneWidget);
  });

  testWidgets('a home fits a sideways rail of fixed width', (tester) async {
    await pump(
      tester,
      Scaffold(
        body: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final s in const [kTestStay, _lakeHouse])
                SizedBox(
                  width: 260,
                  child: StayCardTile(stay: s, onTap: () {}),
                ),
            ],
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('opening a home remembers it; heart and share work', (
    tester,
  ) async {
    await pump(tester, dated('s1'));
    expect(shelf.opened.single.kind, PlaceKind.stay);
    expect(shelf.opened.single.id, 's1');

    await tester.tap(find.byKey(const Key('save_stay_s1')));
    // The bloc was made outside the test's clock.
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    expect(shelf.toggled.single.id, 's1');

    await tester.tap(find.byKey(const Key('place_share')));
    await tester.pump();
    expect(actions.shares.single, contains('Sunny room near the lake'));
    expect(actions.shares.single, contains('Arera Colony, Bhopal'));
  });

  testWidgets('editing a listing starts with what it already says', (
    tester,
  ) async {
    await pump(
      tester,
      const ListingEditorPage(listing: _listing),
      height: 2000,
    );
    Finder typed(String key, String text) =>
        find.descendant(of: find.byKey(Key(key)), matching: find.text(text));
    expect(typed('editor_title', 'Sunny room near the lake'), findsOneWidget);
    expect(typed('editor_area', 'Arera Colony'), findsOneWidget);
    expect(typed('editor_address', 'House 12, E-4'), findsOneWidget);
  });

  testWidgets('with no dates the bar asks for them', (tester) async {
    // Room for Flutter's own picker in the wide test font.
    await pump(
      tester,
      const StayDetailPage(stayId: 's1'),
      scale: 1,
      width: 600,
    );
    await tester.tap(find.byKey(const Key('stay_reserve')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(DateRangePickerDialog), findsOneWidget);
    expect(stays.booked, isEmpty);
  });

  testWidgets('a home that fails to load can be retried', (tester) async {
    stays.detailFailure = NetworkFailure();
    await pump(tester, const StayDetailPage(stayId: 's1'));
    stays.detailFailure = null;
    await tester.tap(find.byKey(const Key('reload_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.byKey(const Key('stay_reserve')), findsOneWidget);
  });

  testWidgets('a host must say why before cancelling a confirmed stay', (
    tester,
  ) async {
    await pump(tester, const HostHomePage());
    final cancel = find.byKey(const Key('host_cancel_b2'));
    await tester.ensureVisible(cancel);
    await tester.tap(cancel);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    final words = AppStrings.english.stays;
    expect(find.text(words.hostCancelQuestion), findsOneWidget);

    await tester.tap(find.byKey(const Key('host_reasonConfirm')));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text(words.hostCancelQuestion), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'A pipe burst');
    await tester.pump();
    await tester.tap(find.byKey(const Key('host_reasonConfirm')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text(words.bookingCancelledByHost), findsOneWidget);
  });
}
