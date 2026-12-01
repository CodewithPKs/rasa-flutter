import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/exceptions/api_exceptions.dart';
import 'package:rasa/core/app/failure.dart';

import '../../domain/entities/verification_entities.dart';
import '../../domain/repositories/verification_repository.dart';
import '../datasources/verification_remote_data_source.dart';

class VerificationRepositoryImpl implements VerificationRepository {
  VerificationRepositoryImpl({required VerificationRemoteDataSource remote})
    : _remote = remote;
  final VerificationRemoteDataSource _remote;

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() run) async {
    try {
      return Right(await run());
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          errorCode: e.code,
          message: e.detail ?? 'Something went wrong.',
          code: e.status,
        ),
      );
    } on ConnectionException {
      return Left(NetworkFailure());
    }
  }

  @override
  Future<Either<Failure, Verification>> status() =>
      _guard(() async => (await _remote.status()).toEntity());

  @override
  Future<Either<Failure, SelfieChallenge>> challenge() =>
      _guard(() async => (await _remote.challenge()).toEntity());

  @override
  Future<Either<Failure, Verification>> submitSelfie({
    required String challengeId,
    required String filePath,
  }) => _guard(
    () async => (await _remote.submitSelfie(challengeId, filePath)).toEntity(),
  );

  @override
  Future<Either<Failure, Verification>> submitId({
    required IdDocType docType,
    required String last4,
    required String filePath,
  }) => _guard(
    () async => (await _remote.submitId(
      docType.apiValue,
      last4.trim().toUpperCase(),
      filePath,
    )).toEntity(),
  );
}
