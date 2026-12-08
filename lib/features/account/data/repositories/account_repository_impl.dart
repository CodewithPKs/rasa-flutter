import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/exceptions/api_exceptions.dart';
import 'package:rasa/core/app/failure.dart';

import '../../domain/entities/deletion_check.dart';
import '../../domain/failures/account_failures.dart';
import '../../domain/repositories/account_repository.dart';
import '../datasources/account_remote_data_source.dart';

class AccountRepositoryImpl implements AccountRepository {
  AccountRepositoryImpl({required AccountRemoteDataSource remote})
    : _remote = remote;
  final AccountRemoteDataSource _remote;

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() run) async {
    try {
      return Right(await run());
    } on ServerException catch (e) {
      if (e.code == 'DELETION_BLOCKED') return Left(DeletionBlockedFailure());
      return Left(
        ServerFailure(
          errorCode: e.code,
          message: e.detail ?? '',
          code: e.status,
        ),
      );
    } on ConnectionException {
      return Left(NetworkFailure());
    }
  }

  @override
  Future<Either<Failure, DeletionCheck>> checkDeletion() =>
      _guard(_remote.checkDeletion);

  @override
  Future<Either<Failure, Unit>> deleteAccount() => _guard(() async {
    await _remote.deleteAccount();
    return unit;
  });
}
