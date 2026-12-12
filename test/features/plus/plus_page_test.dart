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
import 'package:rasa/features/payments/domain/entities/checkout_info.dart';
import 'package:rasa/features/payments/domain/repositories/payment_repository.dart';
import 'package:rasa/features/payments/domain/services/payment_flow.dart';
import 'package:rasa/features/plus/domain/entities/plus_entities.dart';
import 'package:rasa/features/plus/domain/repositories/plus_repository.dart';
import 'package:rasa/features/plus/presentation/pages/plus_page.dart';
import 'package:rasa/features/plus/presentation/utils/plus_price.dart';

import '../../helpers/fake_auth_repository.dart';
import '../../helpers/fake_payment_gateway.dart';
import '../profile/look.dart';

class _FakePlans implements PlusRepository {
  Failure? failure;

  @override
  Future<Either<Failure, List<PlusPlan>>> plans() async =>
      failure == null ? const Right(_plans) : Left(failure!);

  static const _plans = [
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
  ];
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
  late _FakePlans plans;

  setUp(() {
    gateway = FakePaymentGateway();
    plans = _FakePlans();
    sl
      ..registerSingleton<PlusRepository>(plans)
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
  Future<void> pump(
    WidgetTester tester, {
    AppStrings? strings,
    bool inBrowser = false,
  }) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      WebScope(
        inBrowser: inBrowser,
        child: MaterialApp(
          theme: AppTheme.dark,
          builder: strings == null
              ? null
              : (context, child) =>
                    AppStringsScope(strings: strings, child: child!),
          home: BlocProvider.value(value: auth, child: const PlusPage()),
        ),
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
    expect(find.text('Relaxxify Plus'), findsOneWidget);
    expect(find.text(en.fromPrice), findsOneWidget);
    for (final perk in en.perks) {
      expect(find.text(perk), findsOneWidget);
    }
    // Plan names come from the server, as they are.
    expect(find.text('Rasa Plus — Yearly'), findsOneWidget);
    expect(find.text(en.perMonth('₹33')), findsOneWidget);

    await subscribe(tester, en.subscribe);
    expect(gateway.lastCheckout.description, 'Relaxxify Plus monthly');
    expect(find.text(en.activated), findsOneWidget);
    expect(find.text(en.isActive), findsOneWidget);
  });

  testWidgets('the website sends the payment to the app', (tester) async {
    await pump(tester, inBrowser: true);
    await subscribe(tester, AppStrings.english.plus.subscribe);
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text(AppStrings.english.web.paymentTitle), findsOneWidget);
    expect(gateway.checkouts, isEmpty);
  });

  testWidgets('Plus in Hinglish, and a closed payment sheet', (tester) async {
    final hi = AppStrings.hinglish.plus;
    gateway.error = const GatewayPaymentException(
      GatewayPaymentError.cancelled,
    );
    await pump(tester, strings: AppStrings.hinglish);

    expect(tester.takeException(), isNull);
    expect(find.text('Relaxxify Plus'), findsOneWidget);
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

  testWidgets('plans did not load: says so, and a retry brings them', (
    tester,
  ) async {
    plans.failure = NetworkFailure();
    await pump(tester);
    expect(find.text(AppStrings.english.common.noInternet), findsOneWidget);
    expect(find.text(AppStrings.english.plus.subscribe), findsNothing);

    plans.failure = null;
    await tester.tap(find.byTooltip(AppStrings.english.common.retry));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('Rasa Plus — Yearly'), findsOneWidget);
    expect(find.text(AppStrings.english.plus.subscribe), findsOneWidget);
  });

  test('the saving on a plan is real and never rounded up', () {
    PlusPlan plan(int price, int days) =>
        PlusPlan(plan: '', priceMinor: price, days: days, label: '');
    final all = [plan(900, 7), plan(4900, 30), plan(39900, 365)];
    expect([for (final p in all) plusSaving(p, all)], [0, 0, 33]);
    expect(plusSaving(plan(4900, 30), [plan(4900, 30)]), 0);
  });

  testWidgets('a tap picks a plan and the bar shows its price', (tester) async {
    await pump(tester);
    await tester.pump(const Duration(seconds: 2));
    final en = AppStrings.english.plus;
    expect(find.text(en.saving(33)), findsOneWidget);
    await tester.ensureVisible(find.text('Rasa Plus — Yearly'));
    await tester.tap(find.text('Rasa Plus — Yearly'));
    await tester.pumpAndSettle();
    expect(find.text('₹399'), findsNWidgets(2), reason: 'the plan and the bar');
  });

  lookTest(
    'plus_page',
    () => BlocProvider.value(value: auth, child: const PlusPage()),
  );
}
