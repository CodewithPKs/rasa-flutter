import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/usecases/usecase.dart';

import '../../domain/entities/auth_user.dart';
import '../../domain/usecases/request_otp.dart';
import '../../domain/usecases/restore_session.dart';
import '../../domain/usecases/sign_out.dart';
import '../../domain/usecases/verify_otp.dart';

part 'auth_event.dart';
part 'auth_state.dart';

/// App-wide authentication: restores the session at start-up, runs the OTP
/// sign-in flow, and holds the signed-in user. Screens report to it; the
/// router redirect reads its [AuthStatus].
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({
    required RequestOtp requestOtp,
    required VerifyOtp verifyOtp,
    required RestoreSession restoreSession,
    required SignOut signOut,
  }) : _requestOtp = requestOtp,
       _verifyOtp = verifyOtp,
       _restoreSession = restoreSession,
       _signOut = signOut,
       super(const AuthState()) {
    on<AuthStatusRequested>(_onStatusRequested);
    on<AuthOtpRequested>(_onOtpRequested);
    on<AuthOtpResendRequested>(_onResend);
    on<AuthCodeBackPressed>(_onCodeBack);
    on<AuthOtpSubmitted>(_onOtpSubmitted);
    on<AuthSignOutRequested>(_onSignOut);
    on<AuthSignedOutByServer>(_onSignedOutByServer);
  }

  final RequestOtp _requestOtp;
  final VerifyOtp _verifyOtp;
  final RestoreSession _restoreSession;
  final SignOut _signOut;

  Future<void> _onStatusRequested(
    AuthStatusRequested event,
    Emitter<AuthState> emit,
  ) async {
    final result = await _restoreSession(const NoParams());
    result.match(
      (_) => emit(state.copyWith(status: AuthStatus.unauthenticated)),
      (user) => emit(
        user == null
            ? state.copyWith(status: AuthStatus.unauthenticated)
            : state.copyWith(
                status: AuthStatus.authenticated,
                user: () => user,
              ),
      ),
    );
  }

  Future<void> _onOtpRequested(
    AuthOtpRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(submitting: true, phone: event.phone));
    final result = await _requestOtp(RequestOtpParams(phone: event.phone));
    result.match(
      (failure) =>
          emit(_withFailure(state.copyWith(submitting: false), failure)),
      (devCode) => emit(
        state.copyWith(
          submitting: false,
          stage: OtpStage.code,
          devCode: () => devCode,
        ),
      ),
    );
  }

  Future<void> _onResend(
    AuthOtpResendRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (state.phone.isEmpty) return;
    add(AuthOtpRequested(state.phone));
  }

  void _onCodeBack(AuthCodeBackPressed event, Emitter<AuthState> emit) {
    emit(state.copyWith(stage: OtpStage.phone, devCode: () => null));
  }

  Future<void> _onOtpSubmitted(
    AuthOtpSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(submitting: true));
    final result = await _verifyOtp(
      VerifyOtpParams(
        phone: state.phone,
        code: event.code,
        ageConfirmed: event.ageConfirmed,
      ),
    );
    result.match(
      (failure) =>
          emit(_withFailure(state.copyWith(submitting: false), failure)),
      (session) => emit(
        state.copyWith(
          submitting: false,
          status: AuthStatus.authenticated,
          user: () => session.user,
          isNewUser: session.isNewUser,
        ),
      ),
    );
  }

  Future<void> _onSignOut(
    AuthSignOutRequested event,
    Emitter<AuthState> emit,
  ) async {
    await _signOut(const NoParams());
    emit(const AuthState(status: AuthStatus.unauthenticated));
  }

  /// The refresh token is dead (expired/revoked): drop the stale tokens so the
  /// next launch doesn't restore a session that can't work, then go to login.
  Future<void> _onSignedOutByServer(
    AuthSignedOutByServer event,
    Emitter<AuthState> emit,
  ) async {
    if (state.status == AuthStatus.unauthenticated) return;
    await _signOut(const NoParams());
    emit(const AuthState(status: AuthStatus.unauthenticated));
  }

  AuthState _withFailure(AuthState base, Failure failure) => base.copyWith(
    failure: () => failure,
    notificationId: base.notificationId + 1,
  );
}
