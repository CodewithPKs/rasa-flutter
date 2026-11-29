import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/exceptions/api_exceptions.dart';
import 'package:rasa/core/app/failure.dart';

import '../../domain/entities/spa.dart';
import '../../domain/repositories/spa_repository.dart';
import '../datasources/spa_remote_data_source.dart';

class SpaRepositoryImpl implements SpaRepository {
  SpaRepositoryImpl({required SpaRemoteDataSource remote}) : _remote = remote;
  final SpaRemoteDataSource _remote;

  @override
  Future<Either<Failure, List<Spa>>> browse({
    String? city,
    String? query,
    double? lng,
    double? lat,
  }) async {
    try {
      final models = await _remote.browse(
        city: city,
        query: query,
        lng: lng,
        lat: lat,
      );
      return Right(models.map((m) => m.toEntity()).toList());
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          errorCode: e.code,
          message: e.detail ?? 'Could not load spas.',
          code: e.status,
        ),
      );
    } on ConnectionException {
      return Left(NetworkFailure());
    }
  }
}
