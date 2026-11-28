import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';

import '../entities/auth_session.dart';
import '../entities/auth_user.dart';

/// The auth boundary. Implementations handle OTP delivery, token storage and
/// session restore; callers above only see entities and failures.
abstract interface class AuthRepository {
  /// Ask the backend to send an OTP. On success returns the dev echo code when
  /// the server is in dev mode (`null` in production).
  Future<Either<Failure, String?>> requestOtp(String phone);

  /// Verify the code; on success the tokens + user are persisted and returned.
  Future<Either<Failure, AuthSession>> verifyOtp({
    required String phone,
    required String code,
    required bool ageConfirmed,
  });

  /// The locally saved user if a session exists, else `null`.
  Future<Either<Failure, AuthUser?>> restoreSession();

  /// Revoke the session on the server (best effort) and clear local tokens.
  Future<Either<Failure, Unit>> signOut();
}
