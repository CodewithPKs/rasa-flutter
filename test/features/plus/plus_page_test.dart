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
import 'package:rasa/features/plus/domain/entities/plus_entities.dart';
import 'package:rasa/features/plus/domain/repositories/plus_repository.dart';
import 'package:rasa/features/plus/presentation/pages/plus_page.dart';

import '../../helpers/fake_auth_repository.dart';
import '../../helpers/fake_payment_gateway.dart';

class _FakePlans implements PlusRepository {
  @override
  Future<Either<Failure, List<PlusPlan>>> plans() async => const Right([
    PlusPlan(
      plan: 'monthly',
      priceMinor: 4900,
      days: 30,
      label: 'Rasa Plus — Monthly',
    ),
    PlusPlan(
      plan: 'yearly',
      priceMinor: 39900,
      days: 365,
      label: 'Rasa Plus — Yearly',
    ),
  ]);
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
      amountMinor: 4900,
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
  late FakePaymentGateway gateway;
  late AuthBloc auth;

  setUp(() {
    gateway = FakePaymentGateway();
    sl
      ..registerSingleton<PlusRepository>(_FakePlans())
      ..registerSingleton<PaymentRepository>(_LivePayments())
      ..registerSingleton<PaymentGateway>(gateway)
      ..registerLazySingleton(
        () => PaymentFlow(repository: sl(), gateway: sl()),
      );
    registerPlusFeature();
    final authRepo = FakeAuthRepository();
    auth = AuthBloc(
      requestOtp: RequestOtp(authRepo),
      verifyOtp: VerifyOtp(authRepo),
      restoreSession: RestoreSession(authRepo),
      signOut: SignOut(authRepo),
    );
  });
  tearDown(() async {
    await auth.close();
    await sl.reset();
  });

  /// English unless [strings] is given.
  Future<void> pump(WidgetTester tester, {AppStrings? strings}) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        builder: strings == null
            ? null
            : (context, child) =>
                  AppStringsScope(strings: strings, child: child!),
        home: BlocProvider.value(value: auth, child: const PlusPage()),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
  }

  Future<void> subscribe(WidgetTester tester, String label) async {
    await tester.tap(find.text(label));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
  }

  testWidgets('plans, perks and a paid subscription', (tester) async {
    final en = AppStrings.english.plus;
    await pump(tester);

    expect(tester.takeException(), isNull);
    expect(find.text('Rasa Plus'), findsOneWidget);
    expect(find.text(en.fromPrice), findsOneWidget);
    for (final perk in en.perks) {
      expect(find.text(perk), findsOneWidget);
    }
    // Plan names come from the server, as they are.
    expect(find.text('Rasa Plus — Yearly'), findsOneWidget);
    expect(find.text(en.perMonth('₹33')), findsOneWidget);

    await subscribe(tester, en.subscribe);
    expect(gateway.lastCheckout.description, 'Rasa Plus monthly');
    expect(find.text(en.activated), findsOneWidget);
    expect(find.text(en.isActive), findsOneWidget);
  });

  testWidgets('Plus in Hinglish, and a closed payment sheet', (tester) async {
    final hi = AppStrings.hinglish.plus;
    gateway.error = const GatewayPaymentException(
      GatewayPaymentError.cancelled,
    );
    await pump(tester, strings: AppStrings.hinglish);

    expect(tester.takeException(), isNull);
    expect(find.text('Rasa Plus'), findsOneWidget);
    expect(find.text(hi.fromPrice), findsOneWidget);
    expect(find.text(hi.cancelAnyTime), findsOneWidget);
    for (final perk in hi.perks) {
      expect(find.text(perk), findsOneWidget);
    }
    expect(find.text(hi.perMonth('₹49')), findsOneWidget);

    await subscribe(tester, hi.subscribe);
    expect(find.text(AppStrings.hinglish.payments.cancelled), findsOneWidget);
    expect(find.text(hi.subscribe), findsOneWidget);
  });
}
