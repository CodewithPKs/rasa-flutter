import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/exceptions/api_exceptions.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/services/sign_out_hooks.dart';

import '../../domain/entities/auth_session.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/failures/auth_failures.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_data_source.dart';
import '../datasources/auth_remote_data_source.dart';

/// Session sign-in and sign-out; on sign-out it also runs other features'
/// [SignOutHooks] so nothing of the last person stays on the phone.
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required AuthRemoteDataSource remote,
    required AuthLocalDataSource local,
    SignOutHooks? signOutHooks,
  }) : _remote = remote,
       _local = local,
       _signOutHooks = signOutHooks;

  final AuthRemoteDataSource _remote;
  final AuthLocalDataSource _local;

  /// Other features' clean-up on sign-out (e.g. Dost chats on this phone).
  final SignOutHooks? _signOutHooks;

  @override
  Future<Either<Failure, String?>> requestOtp(String phone) async {
    try {
      final devCode = await _remote.requestOtp(phone);
      return Right(devCode);
    } on ServerException catch (e) {
      return Left(_mapServer(e));
    } on ConnectionException {
      return Left(NetworkFailure());
    }
  }

  @override
  Future<Either<Failure, AuthSession>> verifyOtp({
    required String phone,
    required String code,
    required bool ageConfirmed,
  }) async {
    try {
      final model = await _remote.verifyOtp(
        phone: phone,
        code: code,
        ageConfirmed: ageConfirmed,
      );
      await _local.saveSession(model);
      return Right(model.toEntity());
    } on ServerException catch (e) {
      return Left(_mapServer(e));
    } on ConnectionException {
      return Left(NetworkFailure());
    }
  }

  @override
  Future<Either<Failure, AuthUser?>> restoreSession() async {
    try {
      final token = await _local.readAccessToken();
      if (token == null || token.isEmpty) return const Right(null);
      final user = await _local.readUser();
      return Right(user?.toEntity());
    } catch (_) {
      return const Right(null);
    }
  }

  @override
  Future<Either<Failure, Unit>> signOut() async {
    try {
      await _remote.logout();
    } on ServerException {
      // ignore — still clear locally
    } on ConnectionException {
      // ignore — still clear locally
    }
    await _local.clear();
    await _signOutHooks?.runAll();
    return const Right(unit);
  }

  /// Map the API's error codes/status to specific auth failures.
  Failure _mapServer(ServerException e) {
    if (e.status == 429) return OtpRateLimitedFailure();
    if (e.status == 401) return InvalidOtpFailure();
    if (e.status == 400 && (e.detail ?? '').toLowerCase().contains('18')) {
      return AgeConfirmationRequiredFailure();
    }
    return ServerFailure(
      errorCode: e.code,
      message: e.detail ?? 'Something went wrong.',
      code: e.status,
    );
  }
}
