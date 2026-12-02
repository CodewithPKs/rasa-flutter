import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/exceptions/api_exceptions.dart';
import 'package:rasa/core/app/failure.dart';

import '../../domain/entities/review_entities.dart';
import '../../domain/repositories/reviews_repository.dart';
import '../datasources/reviews_remote_data_source.dart';
import '../models/review_models.dart';

class ReviewsRepositoryImpl implements ReviewsRepository {
  ReviewsRepositoryImpl({required ReviewsRemoteDataSource remote})
    : _remote = remote;
  final ReviewsRemoteDataSource _remote;

  /// Review screens show the server's own message (it is written for people).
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
  Future<Either<Failure, ReviewPage>> placeReviews(
    ReviewPlace place,
    String id, {
    int page = 1,
  }) => _guard(
    () async => (await _remote.placeReviews(place, id, page)).toEntity(),
  );

  @override
  Future<Either<Failure, Review>> submit(
    ReviewTarget target,
    String id,
    ReviewDraft draft,
  ) => _guard(
    () async =>
        (await _remote.submit(target, id, reviewBody(draft))).toEntity(),
  );
}
