import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/exceptions/api_exceptions.dart';
import 'package:rasa/core/app/failure.dart';

import '../../domain/entities/my_profile.dart';
import '../../domain/repositories/my_profile_repository.dart';
import '../datasources/my_profile_remote_data_source.dart';

class MyProfileRepositoryImpl implements MyProfileRepository {
  MyProfileRepositoryImpl({required MyProfileRemoteDataSource remote})
    : _remote = remote;
  final MyProfileRemoteDataSource _remote;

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
  Future<Either<Failure, MyProfile?>> mine() => _guard(_remote.mine);

  @override
  Future<Either<Failure, MyProfile>> save(MyProfile profile) =>
      _guard(() => _remote.save(profile));
}
