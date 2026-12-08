import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/services/external_actions.dart';
import 'package:rasa/core/services/payments/payment_gateway.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/widgets/buttons/primary_button.dart';
import 'package:rasa/features/auth/domain/usecases/request_otp.dart';
import 'package:rasa/features/auth/domain/usecases/restore_session.dart';
import 'package:rasa/features/auth/domain/usecases/sign_out.dart';
import 'package:rasa/features/auth/domain/usecases/verify_otp.dart';
import 'package:rasa/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rasa/features/events/domain/entities/event_entities.dart';
import 'package:rasa/features/events/domain/repositories/events_repository.dart';
import 'package:rasa/features/events/presentation/pages/event_detail_page.dart';
import 'package:rasa/features/events/presentation/pages/events_page.dart';
import 'package:rasa/features/events/presentation/pages/nearby_page.dart';
import 'package:rasa/features/events/presentation/pages/organise_page.dart';
import 'package:rasa/features/events/presentation/widgets/event_mini_card.dart';
import 'package:rasa/features/location/domain/usecases/location_usecases.dart';
import 'package:rasa/features/location/presentation/bloc/location_bloc.dart';
import 'package:rasa/features/payments/domain/repositories/payment_repository.dart';
import 'package:rasa/features/payments/domain/services/payment_flow.dart';
import 'package:rasa/features/saved/domain/entities/saved_place.dart';
import 'package:rasa/features/saved/domain/repositories/saved_repository.dart';
import 'package:rasa/features/saved/domain/usecases/saved_usecases.dart';
import 'package:rasa/features/saved/presentation/bloc/saved_bloc.dart';

import '../../helpers/fake_auth_repository.dart';
import '../../helpers/fake_payment_gateway.dart';
import '../../helpers/fake_safety.dart';
import '../../helpers/fake_stays.dart';
import '../../helpers/preview.dart';

Event _event(
  String id,
  String title, {
  int day = 12,
  int price = 49900,
  int sold = 36,
  int capacity = 80,
  List<String> photos = const [],
  bool nearby = false,
}) => Event(
  id: id,
  title: title,
  description:
      'Six poets, two guitars and one long table on the terrace. Come alone '
      'or bring someone.',
  city: 'Indore',
  venue: 'The Terrace, Old Palasia',
  lng: 75.88,
  lat: 22.72,
  startAt: DateTime(2030, 1, day, 19, 30),
  priceMinor: price,
  capacity: capacity,
  ticketsSold: sold,
  photos: photos,
  houseRules: const [
    'Photo ID at the door, no exceptions',
    'No outside food or drinks',
  ],
  minAge: 21,
  maxAge: 35,
  nearbyEnabled: nearby,
);

class _Events implements EventsRepository {
  List<Event> events = [
    _event(
      'e1',
      'Slow jazz on the rooftop',
      photos: const ['https://x/b.jpg', 'https://x/c.jpg'],
      nearby: true,
    ),
    _event('e2', 'Open mic for shy people', day: 14, price: 0, sold: 12),
    _event(
      'e3',
      'Supper club: Malwa kitchens, retold over seven small courses',
      day: 20,
      price: 129900,
      sold: 76,
    ),
    _event('e4', 'Sunday salsa, beginners welcome', day: 27),
  ];
  Event? one;
  Failure? failure;
  bool organiser = false;

  @override
  Future<Either<Failure, List<Event>>> browse({
    String? city,
    double? lng,
    double? lat,
  }) async => failure == null ? Right(events) : Left(failure!);
  @override
  Future<Either<Failure, Event>> getById(String id) async =>
      failure == null ? Right(one ?? events.first) : Left(failure!);
  @override
  Future<Either<Failure, Unit>> enableNearby({
    required String eventId,
    required double lng,
    required double lat,
  }) async => failure == null ? const Right(unit) : Left(failure!);
  @override
  Future<Either<Failure, List<NearbyPerson>>> nearby(String eventId) async =>
      const Right([
        NearbyPerson(name: 'Aditi', distanceMeters: 50, job: 'Architect'),
        NearbyPerson(name: 'Kabir', distanceMeters: 100),
        NearbyPerson(name: '', distanceMeters: 150),
      ]);
  @override
  Future<Either<Failure, bool>> organiserStatus() async => Right(organiser);
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Shelf implements SavedRepository {
  PlaceShelf shelf = const PlaceShelf();
  final List<SavedPlace> opened = [];

  @override
  Future<Either<Failure, PlaceShelf>> places() async => Right(shelf);
  @override
  Future<Either<Failure, PlaceShelf>> toggle(SavedPlace place) async {
    shelf = PlaceShelf(saved: [place]);
    return Right(shelf);
  }

  @override
  Future<Either<Failure, PlaceShelf>> remember(SavedPlace place) async {
    opened.add(place);
    return Right(shelf);
  }
}

void main() {
  late _Events events;
  late _Shelf shelf;
  late FakeExternalActions actions;
  late LocationBloc location;
  late AuthBloc auth;
  late SavedBloc saved;

  setUp(() {
    events = _Events();
    shelf = _Shelf();
    actions = FakeExternalActions();
    sl
      ..registerSingleton<EventsRepository>(events)
      ..registerSingleton<PaymentRepository>(FakeDevPayments())
      ..registerSingleton<PaymentGateway>(FakePaymentGateway())
      ..registerSingleton<ExternalActions>(actions)
      ..registerLazySingleton(
        () => PaymentFlow(repository: sl(), gateway: sl()),
      );
    registerEventsFeature();
    final places = FakeLocationRepository();
    location = LocationBloc(
      getSaved: GetSavedLocation(places),
      detect: DetectLocation(places),
      save: SaveLocation(places),
    );
    final repo = FakeAuthRepository();
    auth = AuthBloc(
      requestOtp: RequestOtp(repo),
      verifyOtp: VerifyOtp(repo),
      restoreSession: RestoreSession(repo),
      signOut: SignOut(repo),
    );
    saved = SavedBloc(
      getPlaces: GetSavedPlaces(shelf),
      toggle: ToggleSavedPlace(shelf),
      remember: RememberPlace(shelf),
    );
  });
  tearDown(() async {
    await location.close();
    await auth.close();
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
          BlocProvider.value(value: auth),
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
  }

  Widget list({bool showHeader = true}) => Scaffold(
    body: SafeArea(child: EventsPage(showHeader: showHeader)),
  );
  const detail = EventDetailPage(eventId: 'e1');
  const near = NearbyPage(
    eventId: 'e1',
    lng: 75.88,
    lat: 22.72,
    eventTitle: 'Slow jazz on the rooftop',
  );

  /// Scrolls to the end, so every part is laid out, then checks for errors.
  Future<void> walk(WidgetTester tester) async {
    expect(tester.takeException(), isNull);
    final pane = find.byType(Scrollable);
    for (var i = 0; i < 6; i++) {
      await tester.drag(pane.first, const Offset(0, -400));
      await tester.pump(const Duration(milliseconds: 200));
      expect(tester.takeException(), isNull);
    }
  }

  for (final dark in [false, true]) {
    final name = dark ? 'dark' : 'light';
    for (final strings in [AppStrings.english, AppStrings.hinglish]) {
      final tongue = strings == AppStrings.english ? 'English' : 'Hinglish';

      testWidgets('pages fit 360 px at 1.3 text in $name, $tongue', (
        tester,
      ) async {
        await pump(tester, list(), dark: dark, strings: strings);
        await walk(tester);
        await pump(tester, detail, dark: dark, strings: strings);
        await tester.pump(const Duration(milliseconds: 1400));
        await shoot(tester, 'events_detail_360_${name}_$tongue');
        await walk(tester);
        await shoot(tester, 'events_detail_360_end_${name}_$tongue');
        events.organiser = false;
        await pump(tester, const OrganisePage(), dark: dark, strings: strings);
        await walk(tester);
        events.organiser = true;
        await pump(tester, const OrganisePage(), dark: dark, strings: strings);
        await shoot(tester, 'events_organise_360_${name}_$tongue');
        await walk(tester);
        await pump(tester, near, dark: dark, strings: strings);
        await walk(tester);
      });
    }

    testWidgets('pictures of every page in $name', (tester) async {
      Future<void> picture(String what, Widget page, {double h = 844}) async {
        await pump(tester, page, dark: dark, scale: 1, width: 390, height: h);
        // Once every block has arrived.
        await tester.pump(const Duration(milliseconds: 1400));
        expect(tester.takeException(), isNull);
        await shoot(tester, 'events_${what}_$name');
      }

      await picture('list', list(), h: 1100);
      await picture('detail', detail, h: 1300);
      await picture('organise_pass', const OrganisePage());
      events.organiser = true;
      await picture('organise_form', const OrganisePage());
      await picture('nearby_off', near);
      await tester.tap(find.byType(Switch));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1600));
      await shoot(tester, 'events_nearby_sweep_$name');
      await tester.pump(const Duration(seconds: 6));
      await shoot(tester, 'events_nearby_on_$name');
      events.one = _event('e2', 'Open mic for shy people', day: 14);
      await picture('detail_no_photo', detail);
      events.events = const [];
      await picture('empty', list());
    });
  }

  testWidgets('a programme row fits a narrow box of any height', (
    tester,
  ) async {
    await pump(
      tester,
      Scaffold(
        body: ListView(
          children: [
            for (final e in events.events)
              EventMiniCard(event: e, seed: 0, onTap: () {}),
          ],
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.text(AppStrings.english.events.free), findsOneWidget);
    expect(find.text(AppStrings.english.events.spotsLeft(4)), findsOneWidget);
  });

  testWidgets('inside Explore the list has no title of its own', (
    tester,
  ) async {
    await pump(tester, list(showHeader: false));
    expect(find.text(AppStrings.english.events.title), findsNothing);
    expect(find.text('Slow jazz on the rooftop'), findsOneWidget);
  });

  testWidgets('opening an event remembers it; heart and share work', (
    tester,
  ) async {
    await pump(tester, detail);
    expect(shelf.opened.single.id, 'e1');
    expect(shelf.opened.single.kind, PlaceKind.event);

    await tester.tap(find.byKey(const Key('save_event_e1')));
    // The bloc was made outside the test's clock.
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    expect(shelf.shelf.isSaved(PlaceKind.event, 'e1'), isTrue);

    await tester.tap(find.byKey(const Key('place_share')));
    await tester.pump();
    expect(actions.shares.single, contains('Slow jazz on the rooftop'));
    expect(actions.shares.single, contains('Sat 12 Jan, 7:30 PM'));
  });

  testWidgets('more tickets raise the price in the bar', (tester) async {
    await pump(tester, detail, height: 1600, scale: 1);
    expect(find.text('₹499'), findsOneWidget);
    await tester.tap(find.byKey(const Key('event_more')));
    await tester.pump();
    expect(find.text('₹998'), findsOneWidget);
    expect(find.text(AppStrings.english.events.ticketCount(2)), findsOneWidget);
  });

  testWidgets('a full event says so and cannot be booked', (tester) async {
    events.one = _event('e1', 'Full house', sold: 80);
    await pump(tester, detail);
    final button = tester.widget<PrimaryButton>(
      find.byKey(const Key('event_book')),
    );
    expect(button.label, AppStrings.english.events.soldOut);
    expect(button.onPressed, isNull);
  });

  testWidgets('an event that fails to load can be retried', (tester) async {
    events.failure = NetworkFailure();
    await pump(tester, detail);
    expect(find.text(AppStrings.english.common.noInternet), findsOneWidget);
    events.failure = null;
    await tester.tap(find.byKey(const Key('reload_button')));
    await tester.pump();
    await tester.pump();
    expect(find.text('Slow jazz on the rooftop'), findsWidgets);
  });

  testWidgets('Nearby says why it could not turn on, and stays hidden', (
    tester,
  ) async {
    events.failure = ServerFailure(
      errorCode: 'NO_TICKET',
      message: 'You need a ticket for this event',
    );
    await pump(tester, near);
    await tester.tap(find.byType(Switch));
    await tester.pump();
    await tester.pump();
    expect(find.text('You need a ticket for this event'), findsOneWidget);
    expect(find.text(AppStrings.english.events.youAreHidden), findsOneWidget);
  });
}
