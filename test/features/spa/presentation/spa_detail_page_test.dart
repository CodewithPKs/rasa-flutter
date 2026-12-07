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
import 'package:rasa/features/auth/domain/usecases/request_otp.dart';
import 'package:rasa/features/auth/domain/usecases/restore_session.dart';
import 'package:rasa/features/auth/domain/usecases/sign_out.dart';
import 'package:rasa/features/auth/domain/usecases/verify_otp.dart';
import 'package:rasa/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rasa/features/payments/domain/entities/checkout_info.dart';
import 'package:rasa/features/payments/domain/repositories/payment_repository.dart';
import 'package:rasa/features/payments/domain/services/payment_flow.dart';
import 'package:rasa/features/spa/domain/entities/booking.dart';
import 'package:rasa/features/spa/domain/entities/spa.dart';
import 'package:rasa/features/spa/domain/entities/spa_detail.dart';
import 'package:rasa/features/spa/domain/repositories/spa_detail_repository.dart';
import 'package:rasa/features/spa/presentation/pages/spa_detail_page.dart';
import 'package:rasa/features/reviews/domain/repositories/reviews_repository.dart';

import '../../../helpers/fake_auth_repository.dart';
import '../../../helpers/fake_payment_gateway.dart';
import '../../../helpers/fake_reviews.dart';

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

class _FakeSpaDetailRepository implements SpaDetailRepository {
  /// What booking returns; a failure unless a test sets a booking.
  Either<Failure, Booking> booked = Left(
    ServerFailure(errorCode: 'TEST', message: 'not in this test'),
  );

  @override
  Future<Either<Failure, SpaDetail>> getDetail(String spaId) async =>
      Right(_detail);

  @override
  Future<Either<Failure, List<SlotInfo>>> availability({
    required String spaId,
    required String dateIso,
    required String serviceId,
  }) async => const Right([
    SlotInfo(time: '10:00', available: true),
    SlotInfo(time: '10:30', available: false),
    SlotInfo(time: '11:00', available: true),
  ]);

  @override
  Future<Either<Failure, BookingQuote>> quote({
    required String spaId,
    required String serviceId,
    required String mode,
  }) async => const Right(
    BookingQuote(
      serviceName: 'Swedish Massage',
      durationMin: 60,
      price: PriceBreakdown(
        base: 149900,
        homeVisitFee: 0,
        plusDiscount: 0,
        coinsUsed: 0,
        taxable: 149900,
        gst: 26982,
        total: 176882,
        gstPercent: 18,
      ),
    ),
  );

  @override
  Future<Either<Failure, Booking>> createBooking({
    required String spaId,
    required String serviceId,
    required String mode,
    required String therapistPref,
    required String scheduledAtIso,
    String? addressLine,
    String? specialRequests,
  }) async => booked;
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

  setUp(() {
    repo = _FakeSpaDetailRepository();
    gateway = FakePaymentGateway();
    sl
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
  Future<void> pump(WidgetTester tester, {AppStrings? strings}) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final authRepo = FakeAuthRepository();
    final auth = AuthBloc(
      requestOtp: RequestOtp(authRepo),
      verifyOtp: VerifyOtp(authRepo),
      restoreSession: RestoreSession(authRepo),
      signOut: SignOut(authRepo),
    );
    addTearDown(auth.close);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        builder: strings == null
            ? null
            : (context, child) =>
                  AppStringsScope(strings: strings, child: child!),
        home: BlocProvider.value(
          value: auth,
          child: const SpaDetailPage(spaId: 's1'),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  }

  /// Picks the 10:00 slot and presses "Book & pay".
  Future<void> book(WidgetTester tester, String bookLabel) async {
    final page = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('10:00 AM'),
      300,
      scrollable: page,
    );
    // Lift the slot clear of the sticky bottom bar before tapping it.
    await tester.drag(page, const Offset(0, -200));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('10:00 AM'));
    await tester.pump();
    await tester.tap(find.text(bookLabel));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  }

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

    // Scroll through the booking part: preference chips, days and slots.
    await tester.scrollUntilVisible(
      find.text(en.female),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text(en.anyTherapist), findsOneWidget);
    expect(find.text(en.male), findsWidgets);
    expect(find.text(en.today), findsOneWidget);
    expect(find.text(en.gst(18)), findsOneWidget);
    expect(find.text(en.bookAndPay), findsOneWidget);
  });

  testWidgets('the spa page in Hinglish', (tester) async {
    final hi = AppStrings.hinglish.spa;
    await pump(tester, strings: AppStrings.hinglish);

    expect(tester.takeException(), isNull);
    // Section titles are shown in capitals.
    expect(find.text('KAB AUR KAHAN 📍'), findsOneWidget);
    expect(find.text(hi.whatYouGet.toUpperCase()), findsOneWidget);
    expect(find.text(hi.meetTheTeam.toUpperCase()), findsOneWidget);
    expect(find.text(hi.coupleRoom), findsOneWidget);
    expect(find.text(hi.ratingNew), findsOneWidget);
    expect(find.text(hi.atTheSpa), findsOneWidget);
    expect(find.text(hi.homeVisitNotOffered), findsOneWidget);
    expect(find.text(hi.anyTherapist), findsOneWidget);
    expect(find.text(hi.today), findsOneWidget);
    expect(find.text(hi.total), findsOneWidget);
    expect(find.text(hi.bookAndPay), findsOneWidget);
    // No slot picked yet.
    expect(find.text(AppStrings.hinglish.common.selectTime), findsOneWidget);
  });

  testWidgets('booking pays with the booking code on the payment sheet', (
    tester,
  ) async {
    repo.booked = const Right(
      Booking(id: 'b1', code: 'RS-1', status: 'pending_payment', totalMinor: 1),
    );
    await pump(tester);
    await book(tester, AppStrings.english.spa.bookAndPay);

    expect(tester.takeException(), isNull);
    expect(gateway.lastCheckout.description, 'Rasa spa booking RS-1');
  });

  testWidgets('a cancelled payment says so in plain Hinglish', (tester) async {
    repo.booked = const Right(
      Booking(id: 'b1', code: 'RS-1', status: 'pending_payment', totalMinor: 1),
    );
    gateway.error = const GatewayPaymentException(
      GatewayPaymentError.cancelled,
    );
    await pump(tester, strings: AppStrings.hinglish);
    await book(tester, AppStrings.hinglish.spa.bookAndPay);

    expect(tester.takeException(), isNull);
    expect(find.text(AppStrings.hinglish.payments.cancelled), findsOneWidget);
  });

  testWidgets('a booking the server refuses shows the server’s words', (
    tester,
  ) async {
    repo.booked = Left(
      ServerFailure(errorCode: 'SLOT_TAKEN', message: 'That slot just went'),
    );
    await pump(tester);
    await book(tester, AppStrings.english.spa.bookAndPay);

    expect(find.text('That slot just went'), findsOneWidget);
    expect(gateway.checkouts, isEmpty);
  });
}
