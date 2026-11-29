import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/exceptions/api_exceptions.dart';
import 'package:rasa/core/app/failure.dart';

import '../../domain/repositories/profile_media_repository.dart';
import '../datasources/profile_media_remote_data_source.dart';

class ProfileMediaRepositoryImpl implements ProfileMediaRepository {
  ProfileMediaRepositoryImpl({required ProfileMediaRemoteDataSource remote})
    : _remote = remote;
  final ProfileMediaRemoteDataSource _remote;

  @override
  Future<Either<Failure, String>> uploadProfilePhoto({
    required List<int> bytes,
    required String contentType,
  }) async {
    try {
      final ticket = await _remote.createUploadUrl(
        purpose: 'profile_photo',
        contentType: contentType,
      );
      await _remote.putBytes(ticket.uploadUrl, bytes, contentType);
      return Right(ticket.publicUrl);
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          errorCode: e.code,
          message: e.detail ?? 'Could not upload the image.',
          code: e.status,
        ),
      );
    } on ConnectionException {
      return Left(NetworkFailure());
    }
  }
}
