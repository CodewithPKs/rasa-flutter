import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/di/injection_container.dart';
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
  }) async =>
      Left(ServerFailure(errorCode: 'TEST', message: 'not in this test'));
}

class _NoPayments implements PaymentRepository {
  @override
  Future<Either<Failure, CheckoutInfo>> checkout({
    required PaymentPurpose purpose,
    String? referenceId,
    String? plan,
  }) async =>
      Left(ServerFailure(errorCode: 'TEST', message: 'not in this test'));

  @override
  Future<Either<Failure, Unit>> verify({
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  }) async =>
      Left(ServerFailure(errorCode: 'TEST', message: 'not in this test'));
}

void main() {
  setUp(() {
    sl
      ..registerSingleton<SpaDetailRepository>(_FakeSpaDetailRepository())
      ..registerSingleton<PaymentRepository>(_NoPayments())
      ..registerSingleton<PaymentGateway>(FakePaymentGateway())
      ..registerLazySingleton(
        () => PaymentFlow(repository: sl(), gateway: sl()),
      );
    registerSpaFeature();
    sl.registerSingleton<ReviewsRepository>(FakeReviewsRepository());
    registerReviewsFeature();
  });
  tearDown(sl.reset);

  testWidgets('the spa page builds every section without a widget error', (
    tester,
  ) async {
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
        home: BlocProvider.value(
          value: auth,
          child: const SpaDetailPage(spaId: 's1'),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(tester.takeException(), isNull);
    expect(find.text('Opal Spa'), findsOneWidget);
    expect(
      find.text('A calm day spa in Arera Colony, Bhopal.'),
      findsOneWidget,
    );

    // Scroll through the booking part: preference chips, days and slots.
    await tester.scrollUntilVisible(
      find.text('Female'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text('Any'), findsOneWidget);
    expect(find.text('Male'), findsWidgets);
  });
}
