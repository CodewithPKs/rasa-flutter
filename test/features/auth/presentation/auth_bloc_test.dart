import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:rasa/features/auth/domain/failures/auth_failures.dart';
import 'package:rasa/features/auth/domain/usecases/request_otp.dart';
import 'package:rasa/features/auth/domain/usecases/restore_session.dart';
import 'package:rasa/features/auth/domain/usecases/sign_out.dart';
import 'package:rasa/features/auth/domain/usecases/verify_otp.dart';
import 'package:rasa/features/auth/presentation/bloc/auth_bloc.dart';

import '../../../helpers/fake_auth_repository.dart';

AuthBloc buildBloc(FakeAuthRepository repo) => AuthBloc(
  requestOtp: RequestOtp(repo),
  verifyOtp: VerifyOtp(repo),
  restoreSession: RestoreSession(repo),
  signOut: SignOut(repo),
);

void main() {
  group('AuthBloc', () {
    test('restore with no session → unauthenticated', () async {
      final repo = FakeAuthRepository()..restoreResult = const Right(null);
      final bloc = buildBloc(repo);
      bloc.add(const AuthStatusRequested());
      await expectLater(
        bloc.stream,
        emits(
          predicate<AuthState>((s) => s.status == AuthStatus.unauthenticated),
        ),
      );
    });

    test('restore with a saved user → authenticated', () async {
      final repo = FakeAuthRepository()
        ..restoreResult = const Right(FakeAuthRepository.sampleUser);
      final bloc = buildBloc(repo);
      bloc.add(const AuthStatusRequested());
      await expectLater(
        bloc.stream,
        emits(
          predicate<AuthState>(
            (s) =>
                s.status == AuthStatus.authenticated &&
                s.user == FakeAuthRepository.sampleUser,
          ),
        ),
      );
    });

    test('requesting OTP moves to the code stage with the dev code', () async {
      final repo = FakeAuthRepository()
        ..requestOtpResult = const Right('999111');
      final bloc = buildBloc(repo);
      bloc.add(const AuthOtpRequested('919425876738'));
      await expectLater(
        bloc.stream,
        emitsThrough(
          predicate<AuthState>(
            (s) =>
                s.stage == OtpStage.code &&
                s.devCode == '999111' &&
                !s.submitting,
          ),
        ),
      );
      expect(repo.requestedPhones.single, '919425876738');
    });

    test('verifying a correct OTP authenticates', () async {
      final repo = FakeAuthRepository();
      final bloc = buildBloc(repo);
      bloc
        ..add(const AuthOtpRequested('919425876738'))
        ..add(const AuthOtpSubmitted(code: '123456', ageConfirmed: true));
      await expectLater(
        bloc.stream,
        emitsThrough(
          predicate<AuthState>((s) => s.status == AuthStatus.authenticated),
        ),
      );
      expect(repo.verifiedCodes.single, '123456');
    });

    test('a wrong OTP surfaces a failure with a new notificationId', () async {
      final repo = FakeAuthRepository()
        ..verifyOtpResult = Left(InvalidOtpFailure());
      final bloc = buildBloc(repo);
      bloc
        ..add(const AuthOtpRequested('919425876738'))
        ..add(const AuthOtpSubmitted(code: '000000', ageConfirmed: true));
      await expectLater(
        bloc.stream,
        emitsThrough(
          predicate<AuthState>(
            (s) =>
                s.failure is InvalidOtpFailure &&
                s.notificationId > 0 &&
                s.status != AuthStatus.authenticated,
          ),
        ),
      );
    });

    test('sign out clears to unauthenticated', () async {
      final repo = FakeAuthRepository();
      final bloc = buildBloc(repo);
      bloc.add(const AuthSignOutRequested());
      await expectLater(
        bloc.stream,
        emits(
          predicate<AuthState>((s) => s.status == AuthStatus.unauthenticated),
        ),
      );
      expect(repo.signOutCount, 1);
    });
  });
}
