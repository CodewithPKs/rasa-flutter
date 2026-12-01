import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/exceptions/api_exceptions.dart';
import 'package:rasa/core/app/failure.dart';

import '../../domain/entities/dating_entities.dart';
import '../../domain/repositories/dating_repository.dart';
import '../datasources/dating_remote_data_source.dart';

class DatingRepositoryImpl implements DatingRepository {
  DatingRepositoryImpl({required DatingRemoteDataSource remote})
    : _remote = remote;
  final DatingRemoteDataSource _remote;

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
  Future<Either<Failure, List<DiscoverProfile>>> feed({String? city}) =>
      _guard(() => _remote.feed(city: city));

  @override
  Future<Either<Failure, MatchResult>> swipe({
    required String toUser,
    required String type,
  }) => _guard(() => _remote.swipe(toUser: toUser, type: type));

  @override
  Future<Either<Failure, List<MatchSummary>>> matches() =>
      _guard(_remote.matches);

  @override
  Future<Either<Failure, List<DatingConversation>>> conversations() =>
      _guard(_remote.conversations);

  @override
  Future<Either<Failure, List<DatingMessage>>> messages(
    String conversationId,
    String myUserId,
  ) => _guard(() => _remote.messages(conversationId, myUserId));

  @override
  Future<Either<Failure, DatingMessage>> sendMessage(
    String conversationId,
    String text,
  ) => _guard(() => _remote.sendMessage(conversationId, text));

  @override
  Future<Either<Failure, Unit>> markRead(String conversationId) =>
      _guard(() async {
        await _remote.markRead(conversationId);
        return unit;
      });

  @override
  Future<Either<Failure, List<DiscoverProfile>>> likedMe() =>
      _guard(_remote.likedMe);

  @override
  Future<Either<Failure, DiscoverProfile?>> rewind() => _guard(_remote.rewind);

  @override
  Future<Either<Failure, SwipeLimits>> limits() => _guard(_remote.limits);
}
