import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/exceptions/api_exceptions.dart';
import 'package:rasa/core/app/failure.dart';

import '../../domain/entities/plus_entities.dart';
import '../../domain/repositories/plus_repository.dart';
import '../datasources/plus_remote_data_source.dart';

class PlusRepositoryImpl implements PlusRepository {
  PlusRepositoryImpl({required PlusRemoteDataSource remote}) : _remote = remote;
  final PlusRemoteDataSource _remote;

  @override
  Future<Either<Failure, List<PlusPlan>>> plans() async {
    try {
      return Right(await _remote.plans());
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          errorCode: e.code,
          message: e.detail ?? 'Could not load plans.',
          code: e.status,
        ),
      );
    } on ConnectionException {
      return Left(NetworkFailure());
    }
  }
}
