import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/services/payments/payment_gateway.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/web/web_scope.dart';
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
import 'package:rasa/features/location/domain/entities/user_location.dart';
import 'package:rasa/features/location/domain/repositories/location_repository.dart';
import 'package:rasa/features/location/domain/usecases/location_usecases.dart';
import 'package:rasa/features/location/presentation/bloc/location_bloc.dart';
import 'package:rasa/features/payments/domain/entities/checkout_info.dart';
import 'package:rasa/features/payments/domain/repositories/payment_repository.dart';
import 'package:rasa/features/payments/domain/services/payment_flow.dart';

import '../../helpers/fake_auth_repository.dart';
import '../../helpers/fake_payment_gateway.dart';
import '../../helpers/preview.dart';

final _garba = Event(
  id: 'e1',
  title: 'Garba night',
  description: '',
  city: 'Bhopal',
  venue: 'Lal Parade Ground',
  lng: 77.4,
  lat: 23.2,
  startAt: DateTime(2030, 1, 5, 19, 30),
  priceMinor: 39900,
  capacity: 80,
  ticketsSold: 64,
  photos: const [],
  houseRules: const ['No outside food'],
  minAge: 18,
  maxAge: 30,
  nearbyEnabled: true,
);

class _FakeEvents implements EventsRepository {
  List<Event> events = [_garba];
  bool organiser = false;
  List<NearbyPerson> people = const [
    NearbyPerson(name: '', distanceMeters: 120),
  ];

  @override
  Future<Either<Failure, List<Event>>> browse({
    String? city,
    double? lng,
    double? lat,
  }) async => Right(events);

  @override
  Future<Either<Failure, Event>> getById(String id) async => Right(one);

  /// What an event page opens.
  Event one = _garba;

  @override
  Future<Either<Failure, Ticket>> buyTicket({
    required String eventId,
    required int quantity,
  }) async => const Right(
    Ticket(id: 't1', code: 'EV-9', status: 'pending_payment', totalMinor: 1),
  );

  @override
  Future<Either<Failure, List<NearbyPerson>>> nearby(String eventId) async =>
      Right(people);

  @override
  Future<Either<Failure, Unit>> enableNearby({
    required String eventId,
    required double lng,
    required double lat,
  }) async => const Right(unit);

  @override
  Future<Either<Failure, Unit>> disableNearby(String eventId) async =>
      const Right(unit);

  @override
  Future<Either<Failure, bool>> organiserStatus() async => Right(organiser);

  @override
  Future<Either<Failure, Event>> createEvent({
    required String title,
    required String venue,
    required String city,
    required double lng,
    required double lat,
    required String startAtIso,
    required int priceMinor,
    required int capacity,
  }) async => Right(_garba);
}

/// A live checkout, so the payment sheet (the fake gateway) opens.
class _LivePayments implements PaymentRepository {
  @override
  Future<Either<Failure, CheckoutInfo>> checkout({
    required PaymentPurpose purpose,
    String? referenceId,
    String? plan,
  }) async => const Right(
    CheckoutInfo(
      razorpayOrderId: 'order_01',
      amountMinor: 900,
      currency: 'INR',
      keyId: 'rzp_test_key',
      live: true,
    ),
  );

  @override
  Future<Either<Failure, Unit>> verify({
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  }) async => const Right(unit);
}

class _NoPlace implements LocationRepository {
  @override
  Future<UserLocation?> saved() async => null;
  @override
  Future<Either<Failure, UserLocation>> detect() async =>
      Left(Failure(message: 'no gps'));
  @override
  Future<Either<Failure, UserLocation>> save(UserLocation location) async =>
      Right(location);
}

void main() {
  late _FakeEvents events;
  late FakePaymentGateway gateway;
  late LocationBloc location;
  late AuthBloc auth;

  setUp(() {
    events = _FakeEvents();
    gateway = FakePaymentGateway();
    sl
      ..registerSingleton<EventsRepository>(events)
      ..registerSingleton<PaymentRepository>(_LivePayments())
      ..registerSingleton<PaymentGateway>(gateway)
      ..registerLazySingleton(
        () => PaymentFlow(repository: sl(), gateway: sl()),
      );
    registerEventsFeature();
    final places = _NoPlace();
    location = LocationBloc(
      getSaved: GetSavedLocation(places),
      detect: DetectLocation(places),
      save: SaveLocation(places),
    );
    final authRepo = FakeAuthRepository();
    auth = AuthBloc(
      requestOtp: RequestOtp(authRepo),
      verifyOtp: VerifyOtp(authRepo),
      restoreSession: RestoreSession(authRepo),
      signOut: SignOut(authRepo),
    );
  });
  tearDown(() async {
    await location.close();
    await auth.close();
    await sl.reset();
  });

  /// [page] on a phone-sized screen; English unless [strings] is given.
  Future<void> pump(
    WidgetTester tester,
    Widget page, {
    AppStrings? strings,
    double height = 844,
    bool inBrowser = false,
  }) async {
    usePhone(tester, height: height);
    await tester.pumpWidget(
      WebScope(
        inBrowser: inBrowser,
        child: MaterialApp(
          theme: AppTheme.dark,
          builder: strings == null
              ? null
              : (context, child) =>
                    AppStringsScope(strings: strings, child: child!),
          home: MultiBlocProvider(
            providers: [
              BlocProvider.value(value: location),
              BlocProvider.value(value: auth),
            ],
            child: Scaffold(body: page),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
  }

  group('events list', () {
    testWidgets('lists events with the city chips', (tester) async {
      final en = AppStrings.english.events;
      await pump(tester, const EventsPage());

      expect(tester.takeException(), isNull);
      expect(find.text(en.title), findsOneWidget);
      expect(find.text(en.allCities), findsOneWidget);
      expect(find.text('Garba night'), findsOneWidget);
      expect(find.text('05'), findsOneWidget);
      expect(find.text('Jan'), findsOneWidget);
      expect(find.text('Saturday, 7:30 PM'), findsOneWidget);
      expect(find.text('Lal Parade Ground, Bhopal'), findsOneWidget);
      expect(find.text('₹399'), findsOneWidget);
      expect(find.text('${en.going(64)} · ${en.nearby}'), findsOneWidget);
    });

    testWidgets('empty: in the city, then everywhere', (tester) async {
      final en = AppStrings.english.events;
      events.events = const [];
      await pump(tester, const EventsPage());
      final city = location.state.city;
      expect(find.text(en.noneIn(city)), findsOneWidget);

      await tester.tap(find.text(en.allCities));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text(en.noneAnywhere), findsOneWidget);
    });

    testWidgets('the events list in Hinglish', (tester) async {
      final hi = AppStrings.hinglish.events;
      await pump(tester, const EventsPage(), strings: AppStrings.hinglish);

      expect(tester.takeException(), isNull);
      expect(find.text(hi.title), findsOneWidget);
      expect(
        find.text(
          'Licensed venues pe meetups aur parties. Entry pe photo ID check '
          'hota hai.',
        ),
        findsOneWidget,
      );
      expect(find.text('Apna event host karo'), findsOneWidget);
      expect(find.text(hi.hostForNine), findsOneWidget);
      expect(find.text('Sab'), findsOneWidget);
      expect(find.text('${hi.going(64)} · ${hi.nearby}'), findsOneWidget);
    });
  });

  group('event page', () {
    testWidgets('booking puts the ticket code on the payment sheet', (
      tester,
    ) async {
      final en = AppStrings.english.events;
      await pump(tester, const EventDetailPage(eventId: 'e1'));

      expect(tester.takeException(), isNull);
      expect(find.text('Saturday, 5 January'), findsOneWidget);
      expect(
        find.text('${en.going(64)} · ${en.spotsRemaining(16)}'),
        findsOneWidget,
      );
      expect(find.text(en.ageRange(18, 30)), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('No outside food'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text(en.houseRules), findsOneWidget);
      expect(find.text(en.ticketCount(1)), findsOneWidget);

      await tester.tap(find.text(en.book));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(gateway.lastCheckout.description, 'Relaxxify event ticket EV-9');
      expect(find.text(en.ticketBooked), findsOneWidget);
    });

    testWidgets('the website sends the ticket payment to the app', (
      tester,
    ) async {
      await pump(tester, const EventDetailPage(eventId: 'e1'), inBrowser: true);
      await tester.tap(find.text(AppStrings.english.events.book));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text(AppStrings.english.web.paymentTitle), findsOneWidget);
      expect(gateway.checkouts, isEmpty);
    });

    testWidgets('the event page in Hinglish, and a failed payment', (
      tester,
    ) async {
      final hi = AppStrings.hinglish.events;
      gateway.error = const GatewayPaymentException(
        GatewayPaymentError.cardDeclined,
      );
      await pump(
        tester,
        const EventDetailPage(eventId: 'e1'),
        strings: AppStrings.hinglish,
      );

      expect(tester.takeException(), isNull);
      expect(
        find.text('${hi.going(64)} · ${hi.spotsRemaining(16)}'),
        findsOneWidget,
      );
      expect(find.text('Umar 18–30 · balanced guest list'), findsOneWidget);
      expect(find.text(hi.photoIdAtDoor), findsOneWidget);
      expect(find.text(hi.nameMustMatch), findsOneWidget);
      expect(find.text(hi.nearbyWorksHere), findsOneWidget);
      expect(find.text(hi.ticketCount(1)), findsOneWidget);

      await tester.tap(find.text(hi.book));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text(AppStrings.hinglish.payments.failed), findsOneWidget);
    });
  });

  group('organiser pass', () {
    testWidgets('the ₹9 pass in Hinglish, paid with its own description', (
      tester,
    ) async {
      final hi = AppStrings.hinglish.events;
      await pump(
        tester,
        const OrganisePage(),
        strings: AppStrings.hinglish,
        height: 1200,
      );

      expect(tester.takeException(), isNull);
      expect(find.text(hi.organiseTitle), findsOneWidget);
      expect(find.text(hi.passTitle), findsOneWidget);
      expect(find.text(hi.passBody), findsOneWidget);
      for (final perk in hi.passPerks) {
        expect(find.text(perk), findsOneWidget);
      }

      await tester.ensureVisible(find.text(hi.becomeOrganiser));
      await tester.tap(find.text(hi.becomeOrganiser));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(
        gateway.lastCheckout.description,
        'Relaxxify event organiser pass',
      );
      expect(find.text(hi.passActive), findsOneWidget);
      // The form, now that the pass is active.
      expect(find.text(hi.eventTitle), findsOneWidget);
      expect(find.text(hi.pickDateTime), findsOneWidget);
    });

    testWidgets('publishing with empty fields asks for everything', (
      tester,
    ) async {
      events.organiser = true;
      final en = AppStrings.english.events;
      await pump(tester, const OrganisePage());

      expect(find.text(en.eventTitleHint), findsOneWidget);
      await tester.ensureVisible(find.text(en.publish));
      await tester.tap(find.text(en.publish));
      await tester.pump();
      expect(find.text(en.fillEverything), findsOneWidget);
      // Each empty field says what it needs.
      final common = AppStrings.english.common;
      expect(find.text(common.tooShort(3)), findsNWidgets(2));
      expect(find.text(common.required), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('Nearby', () {
    testWidgets('how it works, then someone nearby with no name', (
      tester,
    ) async {
      final hi = AppStrings.hinglish.events;
      await pump(
        tester,
        const NearbyPage(eventId: 'e1', lng: 77.4, lat: 23.2, eventTitle: 'G'),
        strings: AppStrings.hinglish,
        height: 1200,
      );

      expect(tester.takeException(), isNull);
      expect(find.text(hi.youAreHidden), findsOneWidget);
      for (final rule in hi.nearbyRules) {
        expect(find.text(rule), findsOneWidget);
      }

      await tester.tap(find.byType(Switch));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text(hi.youAreVisible), findsOneWidget);
      expect(find.text(hi.someone), findsOneWidget);
      expect(find.text(hi.metresAway(120)), findsOneWidget);
      expect(find.text(hi.distancesRounded), findsOneWidget);
    });
  });
}
