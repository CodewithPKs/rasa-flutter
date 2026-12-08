import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/l10n/app_strings.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/features/auth/domain/failures/auth_failures.dart';
import 'package:rasa/features/auth/domain/usecases/request_otp.dart';
import 'package:rasa/features/auth/domain/usecases/restore_session.dart';
import 'package:rasa/features/auth/domain/usecases/sign_out.dart';
import 'package:rasa/features/auth/domain/usecases/verify_otp.dart';
import 'package:rasa/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rasa/features/auth/presentation/login/pages/login_page.dart';
import 'package:rasa/features/auth/presentation/login/utils/auth_failure_message.dart';

import '../../../helpers/fake_auth_repository.dart';
import '../../profile/look.dart';

void main() {
  late FakeAuthRepository repo;

  setUp(() => repo = FakeAuthRepository());

  /// The login page the way `App` shows it, in English unless [strings] is
  /// given. The bloc is made inside the test so its work runs on the test's
  /// clock.
  Future<void> pumpLogin(WidgetTester tester, {AppStrings? strings}) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final bloc = AuthBloc(
      requestOtp: RequestOtp(repo),
      verifyOtp: VerifyOtp(repo),
      restoreSession: RestoreSession(repo),
      signOut: SignOut(repo),
    );
    addTearDown(bloc.close);
    await tester.pumpWidget(
      BlocProvider.value(
        value: bloc,
        child: MaterialApp(
          theme: AppTheme.dark,
          builder: (context, child) => AppStringsScope(
            strings: strings ?? AppStrings.english,
            child: child!,
          ),
          home: const LoginPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> sendOtp(WidgetTester tester) async {
    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('login_phoneField')),
        matching: find.byType(TextField),
      ),
      '9425876738',
    );
    await tester.tap(find.byKey(const Key('login_sendOtpButton')));
    await tester.pumpAndSettle();
  }

  testWidgets('English by default: phone step, then the code step', (
    tester,
  ) async {
    await pumpLogin(tester);
    final words = AppStrings.english.auth;

    expect(tester.takeException(), isNull);
    expect(find.text('Relaxxify'), findsOneWidget);
    expect(find.text(words.tagline), findsOneWidget);
    expect(find.text(words.sendOtp), findsOneWidget);

    await sendOtp(tester);

    expect(repo.requestedPhones.single, '919425876738');
    expect(find.text(words.codeSentTo('+919425876738')), findsOneWidget);
    expect(find.text(words.devCode('123456')), findsOneWidget);
    expect(find.text(words.ageConfirm), findsOneWidget);
    expect(find.text(words.verify), findsOneWidget);
    expect(find.text(words.resend), findsOneWidget);
  });

  testWidgets('speaks Hinglish when the user picked it', (tester) async {
    await pumpLogin(tester, strings: AppStrings.hinglish);

    expect(find.text(AppStrings.hinglish.auth.tagline), findsOneWidget);
    expect(find.text('OTP bhejo'), findsOneWidget);

    await sendOtp(tester);

    expect(
      find.text('WhatsApp pe code bheja hai +919425876738 pe'),
      findsOneWidget,
    );
    expect(find.text('Verify kar, chalo'), findsOneWidget);
    expect(find.text('Code nahi aaya? Dobara bhejo'), findsOneWidget);
    expect(find.text('Meri umar 18 saal ya usse zyada hai.'), findsOneWidget);
  });

  testWidgets('a wrong number or a short code is caught on the phone', (
    tester,
  ) async {
    await pumpLogin(tester);
    final invalid = find.text(AppStrings.english.common.phoneInvalid);
    final phone = find.descendant(
      of: find.byKey(const Key('login_phoneField')),
      matching: find.byType(TextField),
    );
    for (final bad in ['', '98765', '1234567890']) {
      await tester.enterText(phone, bad);
      await tester.tap(find.byKey(const Key('login_sendOtpButton')));
      await tester.pumpAndSettle();
      expect(invalid, findsOneWidget, reason: bad);
    }
    expect(repo.requestedPhones, isEmpty);

    await tester.enterText(phone, '+91 94258 76738');
    await tester.pump();
    expect(invalid, findsNothing);
    await tester.tap(find.byKey(const Key('login_sendOtpButton')));
    await tester.pumpAndSettle();
    expect(repo.requestedPhones.single, '919425876738');

    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('login_otpField')),
        matching: find.byType(TextField),
      ),
      '12ab3',
    );
    await tester.tap(find.byKey(const Key('login_ageCheckbox')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('login_verifyButton')));
    await tester.pump();
    expect(find.text(AppStrings.english.auth.codeIncomplete), findsOneWidget);
    expect(repo.verifiedCodes, isEmpty);
  });

  testWidgets('a wrong code says so plainly', (tester) async {
    repo.verifyOtpResult = Left(InvalidOtpFailure());
    await pumpLogin(tester);
    await sendOtp(tester);

    await tester.tap(find.byKey(const Key('login_ageCheckbox')));
    await tester.pump();
    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('login_otpField')),
        matching: find.byType(TextField),
      ),
      '000000',
    );
    await tester.pumpAndSettle();

    expect(repo.verifiedCodes.single, '000000');
    expect(
      find.text(AppStrings.english.auth.codeWrongOrExpired),
      findsOneWidget,
    );
  });

  testWidgets('with the keyboard open on a small phone the field and the '
      'button are both in reach', (tester) async {
    await pumpLogin(tester);
    tester.view.physicalSize = const Size(360 * 3, 640 * 3);
    tester.view.viewInsets = const FakeViewPadding(bottom: 280 * 3);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.byKey(const Key('login_sendOtpButton')));
    await tester.pumpAndSettle();
    final bottom = tester
        .getRect(find.byKey(const Key('login_sendOtpButton')))
        .bottom;
    expect(bottom, lessThanOrEqualTo(360));
    expect(
      tester.getRect(find.byKey(const Key('login_phoneField'))).top,
      greaterThanOrEqualTo(0),
    );
  });

  Widget withAuth(Widget app) => BlocProvider(
    create: (_) => AuthBloc(
      requestOtp: RequestOtp(repo),
      verifyOtp: VerifyOtp(repo),
      restoreSession: RestoreSession(repo),
      signOut: SignOut(repo),
    ),
    child: app,
  );
  lookTest('auth_phone', LoginPage.new, wrap: withAuth);
  lookTest(
    'auth_phone_keyboard',
    LoginPage.new,
    wrap: withAuth,
    act: (tester, _) async {
      tester.view.viewInsets = FakeViewPadding(
        bottom: 300 * tester.view.devicePixelRatio,
      );
      addTearDown(tester.view.resetViewInsets);
      await settle(tester);
      expect(find.text('Relaxxify').hitTestable(), findsOneWidget);
    },
  );
  lookTest(
    'auth_code',
    LoginPage.new,
    wrap: withAuth,
    act: (tester, _) async {
      await sendOtp(tester);
      await settle(tester);
    },
  );

  group('authFailureMessage', () {
    final en = AppStrings.english;
    final hi = AppStrings.hinglish;

    test('our own failures get our words, in both languages', () {
      expect(
        authFailureMessage(InvalidOtpFailure(), en),
        en.auth.codeWrongOrExpired,
      );
      expect(
        authFailureMessage(InvalidOtpFailure(), hi),
        'Ye code galat hai ya expire ho gaya hai.',
      );
      expect(
        authFailureMessage(AgeConfirmationRequiredFailure(), en),
        en.auth.confirmAgeFirst,
      );
      expect(
        authFailureMessage(OtpRateLimitedFailure(), hi),
        hi.auth.tooManyAttempts,
      );
      expect(authFailureMessage(NetworkFailure(), hi), hi.common.noInternet);
    });

    test('a server message is shown as it is', () {
      final failure = ServerFailure(
        errorCode: 'BLOCKED',
        message: 'This number is blocked.',
      );
      expect(authFailureMessage(failure, en), 'This number is blocked.');
      expect(authFailureMessage(failure, hi), 'This number is blocked.');
    });

    test('no server message: the shared "something broke" line', () {
      expect(
        authFailureMessage(
          ServerFailure(errorCode: 'INVALID_RESPONSE', code: 0),
          hi,
        ),
        hi.common.somethingBroke,
      );
      expect(
        authFailureMessage(ServerFailure(errorCode: 'X', message: ' '), en),
        en.common.somethingBroke,
      );
    });
  });
}
