part of 'auth_bloc.dart';

/// Events are plain classes (never Equatable), per the architecture rules.
sealed class AuthEvent {
  const AuthEvent();
}

/// Fired once at start-up to restore any saved session.
class AuthStatusRequested extends AuthEvent {
  const AuthStatusRequested();
}

/// User entered a phone number and asked for a code.
class AuthOtpRequested extends AuthEvent {
  const AuthOtpRequested(this.phone);
  final String phone;
}

/// Resend the code to the phone already entered.
class AuthOtpResendRequested extends AuthEvent {
  const AuthOtpResendRequested();
}

/// Go back from the code screen to the phone screen.
class AuthCodeBackPressed extends AuthEvent {
  const AuthCodeBackPressed();
}

/// User submitted the OTP (with the 18+ confirmation for new accounts).
class AuthOtpSubmitted extends AuthEvent {
  const AuthOtpSubmitted({required this.code, required this.ageConfirmed});
  final String code;
  final bool ageConfirmed;
}

/// User tapped sign out.
class AuthSignOutRequested extends AuthEvent {
  const AuthSignOutRequested();
}

/// The server rejected the session (e.g. a 401 elsewhere in the app).
class AuthSignedOutByServer extends AuthEvent {
  const AuthSignedOutByServer();
}
