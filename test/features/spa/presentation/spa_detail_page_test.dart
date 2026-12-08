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
import 'package:rasa/features/payments/domain/entities/checkout_info.dart';
import 'package:rasa/features/payments/domain/repositories/payment_repository.dart';
import 'package:rasa/features/payments/domain/services/payment_flow.dart';
import 'package:rasa/features/saved/domain/entities/saved_place.dart';
import 'package:rasa/features/spa/domain/entities/booking.dart';
import 'package:rasa/features/spa/domain/entities/spa.dart';
import 'package:rasa/features/spa/domain/entities/spa_detail.dart';
import 'package:rasa/features/spa/domain/repositories/spa_detail_repository.dart';
import 'package:rasa/features/spa/presentation/pages/spa_booking_confirmed_page.dart';
import 'package:rasa/features/spa/presentation/pages/spa_booking_page.dart';
import 'package:rasa/features/spa/presentation/pages/spa_detail_page.dart';
import 'package:rasa/features/reviews/domain/repositories/reviews_repository.dart';

import '../../../helpers/fake_auth_repository.dart';
import '../../../helpers/fake_payment_gateway.dart';
import '../../../helpers/fake_reviews.dart';
import '../../../helpers/fake_safety.dart';
import '../../../helpers/preview.dart';
import '../../../helpers/fake_saved.dart';

final _detail = SpaDetail(
  spa: Spa(
    id: 's1',
    name: 'Opal Spa',
    description: 'A calm day spa in Arera Colony, Bhopal.',
    city: 'Bhopal',
    area: 'Arera Colony',
    addressLine: '1st Floor, Arera Colony, Bhopal',
    photos: ['https://cdn.example.com/a.jpg', 'https://cdn.example.com/b.jpg'],
    homeVisitAvailable: false,
    coupleFriendly: true,
    ratingAvg: 0,
    ratingCount: 0,
    licenceNo: 'L-1',
    amenities: ['Steam', 'Parking'],
    workingHours: List.generate(
      7,
      (d) => SpaHours(weekday: d, open: '10:00', close: '20:00'),
    ),
  ),
  services: [
    SpaService(
      id: 'svc1',
      name: 'Swedish Massage',
      category: 'massage',
      durationMin: 60,
      priceMinor: 149900,
      homeVisitAvailable: false,
      description: 'Long, flowing strokes.',
    ),
    SpaService(
      id: 'svc2',
      name: 'Classic Facial',
      category: 'facial',
      durationMin: 45,
      priceMinor: 119900,
      homeVisitAvailable: false,
    ),
  ],
  therapists: [
    Therapist(
      name: 'Anjali',
      gender: 'female',
      specialities: ['Swedish'],
      experienceYears: 5,
    ),
    Therapist(name: 'Rahul', gender: 'male'),
  ],
);

/// The same spa, longer, rated and checked; only its first service can be
/// done at home.
final _homeVisits = SpaDetail(
  spa: Spa(
    id: 's1',
    name: 'The Banyan House Spa & Wellness',
    description:
        'Four quiet rooms above the old garden, warm oil, and nobody in a '
        'hurry. Come ten minutes early for tea.',
    city: 'Bhopal',
    area: 'Arera Colony',
    addressLine: '1st Floor, E-5, 10 No. Market, Arera Colony',
    photos: const ['https://cdn.example.com/a.jpg', 'https://x.in/b.jpg'],
    homeVisitAvailable: true,
    coupleFriendly: true,
    licenceVerified: true,
    ratingAvg: 4.6,
    ratingCount: 128,
    licenceNo: 'BMC/2024/00871',
    amenities: const ['Steam', 'Parking', 'Shower'],
    workingHours: _detail.spa.workingHours,
  ),
  services: [
    const SpaService(
      id: 'svc1',
      name: 'Swedish Massage',
      category: 'massage',
      durationMin: 60,
      priceMinor: 149900,
      homeVisitAvailable: true,
      description: 'Long, flowing strokes with warm sesame oil.',
    ),
    _detail.services[1],
  ],
  therapists: const [
    Therapist(
      name: 'Anjali',
      gender: 'female',
      photo: 'https://cdn.example.com/p3.jpg',
      specialities: ['Swedish', 'Aromatherapy', 'Facial'],
      languages: ['Hindi', 'English'],
      experienceYears: 12,
    ),
    Therapist(name: 'Rahul', gender: 'male', experienceYears: 4),
  ],
);

const _price = PriceBreakdown(
  base: 149900,
  homeVisitFee: 0,
  plusDiscount: 0,
  coinsUsed: 0,
  taxable: 149900,
  gst: 26982,
  total: 176882,
  gstPercent: 18,
);

class _FakeSpaDetailRepository implements SpaDetailRepository {
  Either<Failure, SpaDetail> detail = Right(_detail);

  /// What a quote answers; a failure when null.
  PriceBreakdown? price = _price;

  /// What was quoted: "service mode".
  final List<String> quoted = [];

  /// The home address the last booking carried.
  String? bookedAddress;

  /// What booking returns; a failure unless a test sets a booking.
  Either<Failure, Booking> booked = Left(
    ServerFailure(errorCode: 'TEST', message: 'not in this test'),
  );

  @override
  Future<Either<Failure, SpaDetail>> getDetail(String spaId) async => detail;

  @override
  Future<Either<Failure, List<SlotInfo>>> availability({
    required String spaId,
    required String dateIso,
    required String serviceId,
  }) async => const Right([
    SlotInfo(time: '10:00', available: true),
    SlotInfo(time: '10:30', available: false),
    SlotInfo(time: '11:00', available: true),
    SlotInfo(time: '11:30', available: true),
    SlotInfo(time: '14:00', available: true),
    SlotInfo(time: '18:30', available: true),
  ]);

  @override
  Future<Either<Failure, BookingQuote>> quote({
    required String spaId,
    required String serviceId,
    required String mode,
  }) async {
    quoted.add('$serviceId $mode');
    final price = this.price;
    if (price == null) return Left(NetworkFailure());
    return Right(
      BookingQuote(
        serviceName: 'Swedish Massage',
        durationMin: 60,
        price: price,
      ),
    );
  }

  @override
  Future<Either<Failure, Booking>> createBooking({
    required String spaId,
    required String serviceId,
    required String mode,
    required String therapistPref,
    required String scheduledAtIso,
    String? addressLine,
    String? specialRequests,
  }) async {
    bookedAddress = addressLine;
    return booked;
  }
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
      amountMinor: 176882,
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

void main() {
  late _FakeSpaDetailRepository repo;
  late FakePaymentGateway gateway;
  late FakeExternalActions actions;
  late FakeSavedRepository saved;

  setUp(() {
    repo = _FakeSpaDetailRepository();
    gateway = FakePaymentGateway();
    actions = FakeExternalActions();
    saved = FakeSavedRepository();
    sl
      ..registerSingleton<ExternalActions>(actions)
      ..registerSingleton<SpaDetailRepository>(repo)
      ..registerSingleton<PaymentRepository>(_LivePayments())
      ..registerSingleton<PaymentGateway>(gateway)
      ..registerLazySingleton(
        () => PaymentFlow(repository: sl(), gateway: sl()),
      );
    registerSpaFeature();
    sl.registerSingleton<ReviewsRepository>(FakeReviewsRepository());
    registerReviewsFeature();
  });
  tearDown(sl.reset);

  /// The spa page on a phone-sized screen, English unless [strings] is given.
  /// The app-wide blocs sit above the navigator, as they do in the app.
  Future<void> pump(
    WidgetTester tester, {
    AppStrings? strings,
    String? serviceName,
    ThemeData? theme,
    double width = 390,
    double textScale = 1,
  }) async {
    usePhone(tester, width: width);
    await preparePreview(tester);
    final authRepo = FakeAuthRepository();
    final auth = AuthBloc(
      requestOtp: RequestOtp(authRepo),
      verifyOtp: VerifyOtp(authRepo),
      restoreSession: RestoreSession(authRepo),
      signOut: SignOut(authRepo),
    );
    addTearDown(auth.close);
    final savedBloc = saved.bloc();
    addTearDown(savedBloc.close);

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: auth),
          BlocProvider.value(value: savedBloc),
        ],
        child: MaterialApp(
          theme: theme ?? AppTheme.dark,
          debugShowCheckedModeBanner: false,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(textScale)),
            child: AppStringsScope(
              strings: strings ?? AppStrings.english,
              child: child!,
            ),
          ),
          home: const Scaffold(body: Text('the list')),
        ),
      ),
    );
    tester
        .state<NavigatorState>(find.byType(Navigator))
        .push(
          MaterialPageRoute<void>(
            builder: (_) =>
                SpaDetailPage(spaId: 's1', initialServiceName: serviceName),
          ),
        );
    await tester.pumpAndSettle();
  }

  Future<void> tapKey(WidgetTester tester, String key) async {
    await Scrollable.ensureVisible(
      tester.element(find.byKey(Key(key))),
      alignment: 0.5,
    );
    await tester.pump();
    await tester.tap(find.byKey(Key(key)));
    await tester.pumpAndSettle();
  }

  /// From the spa page to the last step, with the 10:00 time picked.
  Future<void> toReview(WidgetTester tester) async {
    await tapKey(tester, 'spaDetail_book');
    await tapKey(tester, 'spaBooking_next');
    await tapKey(tester, 'spaBooking_next');
    await tapKey(tester, 'spaBooking_slot_10:00');
    await tapKey(tester, 'spaBooking_next');
  }

  const booking = Booking(
    id: 'b1',
    code: 'RS-1',
    status: 'pending_payment',
    totalMinor: 176882,
  );

  bool enabled(WidgetTester tester, String key) =>
      tester.widget<PrimaryButton>(find.byKey(Key(key))).onPressed != null;

  testWidgets('the spa page builds every section without a widget error', (
    tester,
  ) async {
    final en = AppStrings.english.spa;
    await pump(tester);

    expect(tester.takeException(), isNull);
    expect(find.text('Opal Spa'), findsOneWidget);
    expect(
      find.text('A calm day spa in Arera Colony, Bhopal.'),
      findsOneWidget,
    );
    expect(find.text('Swedish Massage'), findsOneWidget);
    expect(find.text('₹1,499'), findsOneWidget);
    expect(find.text(en.meetTheTeam), findsOneWidget);
    expect(find.text('Steam'), findsOneWidget);
    expect(find.text(en.whenAndWhere), findsOneWidget);
    // The bar has the price to pay, GST included.
    expect(find.text('₹1,769'), findsOneWidget);
    expect(find.text(en.withGst('Swedish Massage')), findsOneWidget);
  });

  testWidgets('the spa page and the booking steps in Hinglish', (tester) async {
    final hi = AppStrings.hinglish.spa;
    await pump(tester, strings: AppStrings.hinglish);

    expect(tester.takeException(), isNull);
    expect(find.text('Kab aur kahan'), findsOneWidget);
    expect(find.text(hi.whatYouGet), findsOneWidget);
    expect(find.text(hi.meetTheTeam), findsOneWidget);
    expect(find.text(hi.coupleRoom), findsOneWidget);
    expect(find.text(hi.ratingNew), findsOneWidget);

    await tapKey(tester, 'spaDetail_book');
    expect(find.text(hi.askService), findsOneWidget);
    await tapKey(tester, 'spaBooking_next');
    expect(find.text(hi.atTheSpa), findsOneWidget);
    expect(find.text(hi.homeVisitNotOffered), findsOneWidget);
    expect(find.text(hi.anyTherapist), findsOneWidget);
    await tapKey(tester, 'spaBooking_next');
    expect(find.text(hi.today), findsOneWidget);
    // No slot picked yet.
    expect(find.text(AppStrings.hinglish.common.selectTime), findsOneWidget);
    expect(enabled(tester, 'spaBooking_next'), isFalse);
    await tapKey(tester, 'spaBooking_slot_10:00');
    await tapKey(tester, 'spaBooking_next');
    expect(find.text(hi.total), findsOneWidget);
    expect(find.text(hi.bookAndPay), findsOneWidget);
  });

  testWidgets('opening a spa remembers it, and the heart saves it', (
    tester,
  ) async {
    await pump(tester);
    expect(saved.shelf.recent.single.title, 'Opal Spa');
    expect(saved.shelf.recent.single.place, 'Arera Colony, Bhopal');
    await tester.tap(find.byKey(const Key('save_spa_s1')));
    await tester.pumpAndSettle();
    expect(saved.shelf.isSaved(PlaceKind.spa, 's1'), isTrue);
  });

  testWidgets('the share button sends the spa’s name and place', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.byKey(const Key('spaDetail_share')));
    await tester.pump();
    expect(actions.shares, [
      'Found this spa on Relaxxify: Opal Spa, Arera Colony, Bhopal',
    ]);
  });

  testWidgets('when maps won’t open, directions say so', (tester) async {
    actions.ok = false;
    await pump(tester);
    await tapKey(tester, 'spaInfo_directions');
    expect(find.text(AppStrings.english.spa.mapsFailed), findsOneWidget);
  });

  testWidgets('scrolled down, the header shows the spa’s name', (tester) async {
    await pump(tester);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -900));
    await tester.pumpAndSettle();
    final bar = find.byType(SliverAppBar);
    expect(
      find.descendant(of: bar, matching: find.text('Opal Spa')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('spaDetail_back')), findsOneWidget);
  });

  testWidgets('a spa that didn’t load can be tried again', (tester) async {
    repo.detail = Left(NetworkFailure());
    await pump(tester);
    expect(find.text(AppStrings.english.common.noInternet), findsOneWidget);
    repo.detail = Right(_detail);
    await tapKey(tester, 'reload_button');
    expect(find.text('Opal Spa'), findsOneWidget);
  });

  testWidgets('booking again starts on the same service', (tester) async {
    await pump(tester, serviceName: ' classic facial');
    final en = AppStrings.english.spa;
    expect(find.text(en.withGst('Classic Facial')), findsOneWidget);
    expect(repo.quoted.last, 'svc2 at_spa');
  });

  testWidgets('a tap on a service opens the next step with it picked', (
    tester,
  ) async {
    await pump(tester);
    await tapKey(tester, 'spaDetail_service_1');
    final en = AppStrings.english.spa;
    expect(find.text(en.askPlace), findsOneWidget);
    expect(find.text(en.withGst('Classic Facial')), findsOneWidget);

    // Back goes a step back, then out.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text(en.askService), findsOneWidget);
    await tapKey(tester, 'spaBooking_back');
    expect(find.byType(SpaBookingPage), findsNothing);
    expect(find.byType(SpaDetailPage), findsOneWidget);
  });

  testWidgets('a home visit falls back when the new service has none', (
    tester,
  ) async {
    repo.detail = Right(_homeVisits);
    await pump(tester);
    await tapKey(tester, 'spaDetail_service_0');
    await tapKey(tester, 'spaBooking_mode_at_home');
    expect(repo.quoted.last, 'svc1 at_home');
    await tapKey(tester, 'spaBooking_back');
    await tapKey(tester, 'spaBooking_service_1');
    expect(repo.quoted.last, 'svc2 at_spa');
  });

  testWidgets('a home visit asks for the address and sends it', (tester) async {
    repo.detail = Right(_homeVisits);
    await pump(tester, textScale: 1.3, width: 360);
    await tapKey(tester, 'spaDetail_book');
    await tapKey(tester, 'spaBooking_next');
    expect(find.byKey(const Key('spaBooking_addressField')), findsNothing);
    await tapKey(tester, 'spaBooking_mode_at_home');
    PrimaryButton next() =>
        tester.widget(find.byKey(const Key('spaBooking_next')));
    expect(next().onPressed, isNull);

    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('spaBooking_addressField')),
        matching: find.byType(EditableText),
      ),
      ' 12 Lake Road, Bhopal ',
    );
    await tester.pumpAndSettle();
    await shoot(tester, 'spa_booking_home_address');
    expect(next().onPressed, isNotNull);
    await tapKey(tester, 'spaBooking_next');
    await tapKey(tester, 'spaBooking_slot_10:00');
    await tapKey(tester, 'spaBooking_next');
    expect(find.text('12 Lake Road, Bhopal'), findsOneWidget);
    await tapKey(tester, 'spaBooking_pay');
    expect(repo.bookedAddress, '12 Lake Road, Bhopal');
    expect(tester.takeException(), isNull);
  });

  testWidgets('every line of the price shows before paying', (tester) async {
    repo.price = const PriceBreakdown(
      base: 149900,
      homeVisitFee: 20000,
      plusDiscount: 14990,
      coinsUsed: 5000,
      taxable: 149910,
      gst: 26984,
      total: 176894,
      gstPercent: 18,
    );
    final en = AppStrings.english.spa;
    await pump(tester);
    await toReview(tester);
    expect(find.text('₹1,499'), findsOneWidget);
    expect(find.text(en.homeVisit), findsOneWidget);
    expect(find.text('₹200'), findsOneWidget);
    expect(find.text('−₹150'), findsOneWidget);
    expect(find.text(en.coinsUsed), findsOneWidget);
    expect(find.text('−₹50'), findsOneWidget);
    expect(find.text(en.gst(18)), findsOneWidget);
    expect(find.text('₹270'), findsOneWidget);
    expect(find.text('₹1,769'), findsNWidgets(2), reason: 'total and bar');
  });

  testWidgets('no price, no paying, until it loads', (tester) async {
    repo.price = null;
    await pump(tester);
    await toReview(tester);
    expect(find.text(AppStrings.english.spa.quoteFailed), findsOneWidget);
    expect(enabled(tester, 'spaBooking_pay'), isFalse);
    repo.price = _price;
    await tapKey(tester, 'spaBooking_quoteRetry');
    expect(enabled(tester, 'spaBooking_pay'), isTrue);
  });

  testWidgets(
    'booking pays with the code on the payment sheet, then confirms',
    (tester) async {
      repo.booked = const Right(booking);
      await pump(tester);
      await toReview(tester);
      await tapKey(tester, 'spaBooking_pay');

      expect(tester.takeException(), isNull);
      expect(gateway.lastCheckout.description, 'Relaxxify spa booking RS-1');
      expect(find.byType(SpaBookingConfirmedPage), findsOneWidget);
      expect(find.text('RS-1'), findsOneWidget);
      expect(find.textContaining('10:00 AM'), findsOneWidget);
      await tapKey(tester, 'spaConfirmed_share');
      expect(actions.shares.single, contains('Swedish Massage at Opal Spa'));

      // Back leads to the list, not to the spa or the steps.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('the list'), findsOneWidget);
    },
  );

  testWidgets('a cancelled payment says so in plain Hinglish', (tester) async {
    repo.booked = const Right(booking);
    gateway.error = const GatewayPaymentException(
      GatewayPaymentError.cancelled,
    );
    await pump(tester, strings: AppStrings.hinglish);
    await toReview(tester);
    await tapKey(tester, 'spaBooking_pay');

    expect(tester.takeException(), isNull);
    expect(find.text(AppStrings.hinglish.payments.cancelled), findsOneWidget);
    expect(find.byType(SpaBookingPage), findsOneWidget);
  });

  testWidgets('a booking the server refuses shows the server’s words', (
    tester,
  ) async {
    repo.booked = Left(
      ServerFailure(errorCode: 'SLOT_TAKEN', message: 'That slot just went'),
    );
    await pump(tester);
    await toReview(tester);
    await tapKey(tester, 'spaBooking_pay');

    expect(find.text('That slot just went'), findsOneWidget);
    expect(gateway.checkouts, isEmpty);
  });

  for (final (name, theme) in [
    ('light', AppTheme.light),
    ('dark', AppTheme.dark),
  ]) {
    testWidgets('every booking page fits a small phone: $name', (tester) async {
      repo
        ..detail = Right(_homeVisits)
        ..booked = const Right(booking);
      await pump(tester, theme: theme, width: 360, textScale: 1.3);
      await shoot(tester, 'spa_detail_$name');
      final scroll = find.byType(CustomScrollView);
      for (var i = 1; i < 5; i++) {
        await tester.drag(scroll, const Offset(0, -560));
        await tester.pumpAndSettle();
        await shoot(tester, 'spa_detail_${name}_$i');
      }
      await tapKey(tester, 'spaDetail_book');
      await shoot(tester, 'spa_booking_${name}_1');
      await tapKey(tester, 'spaBooking_next');
      await shoot(tester, 'spa_booking_${name}_2');
      await tapKey(tester, 'spaBooking_next');
      await tapKey(tester, 'spaBooking_slot_10:00');
      await shoot(tester, 'spa_booking_${name}_3');
      await tapKey(tester, 'spaBooking_next');
      await shoot(tester, 'spa_booking_${name}_4');
      await tapKey(tester, 'spaBooking_pay');
      await shoot(tester, 'spa_confirmed_$name');
      expect(tester.takeException(), isNull);
      expect(find.byType(SpaBookingConfirmedPage), findsOneWidget);
    });
  }
}
