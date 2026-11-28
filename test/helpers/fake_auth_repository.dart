import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/features/auth/domain/entities/auth_session.dart';
import 'package:rasa/features/auth/domain/entities/auth_user.dart';
import 'package:rasa/features/auth/domain/repositories/auth_repository.dart';

/// In-memory [AuthRepository] for bloc tests. Set the `*Result` fields to steer
/// each call; calls are recorded for assertions.
class FakeAuthRepository implements AuthRepository {
  Either<Failure, String?> requestOtpResult = const Right('123456');
  Either<Failure, AuthSession>? verifyOtpResult;
  Either<Failure, AuthUser?> restoreResult = const Right(null);
  Either<Failure, Unit> signOutResult = const Right(unit);

  final List<String> requestedPhones = [];
  final List<String> verifiedCodes = [];
  int signOutCount = 0;

  static const AuthUser sampleUser = AuthUser(
    id: 'u1',
    phone: '919425876738',
    roles: ['user'],
  );

  @override
  Future<Either<Failure, String?>> requestOtp(String phone) async {
    requestedPhones.add(phone);
    return requestOtpResult;
  }

  @override
  Future<Either<Failure, AuthSession>> verifyOtp({
    required String phone,
    required String code,
    required bool ageConfirmed,
  }) async {
    verifiedCodes.add(code);
    return verifyOtpResult ??
        Right(
          const AuthSession(
            accessToken: 'a',
            refreshToken: 'r',
            user: sampleUser,
            isNewUser: false,
          ),
        );
  }

  @override
  Future<Either<Failure, AuthUser?>> restoreSession() async => restoreResult;

  @override
  Future<Either<Failure, Unit>> signOut() async {
    signOutCount++;
    return signOutResult;
  }
}
