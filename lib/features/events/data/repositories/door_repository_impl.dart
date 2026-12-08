import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/exceptions/api_exceptions.dart';
import 'package:rasa/core/app/failure.dart';

import '../../domain/entities/door_entities.dart';
import '../../domain/failures/door_failures.dart';
import '../../domain/repositories/door_repository.dart';
import '../datasources/door_remote_data_source.dart';

class DoorRepositoryImpl implements DoorRepository {
  DoorRepositoryImpl({required DoorRemoteDataSource remote}) : _remote = remote;
  final DoorRemoteDataSource _remote;

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() run) async {
    try {
      return Right(await run());
    } on ServerException catch (e) {
      for (final p in TicketProblem.values) {
        if (p.code == e.code) return Left(TicketRefusedFailure(p));
      }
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
  Future<Either<Failure, List<HostedEvent>>> hostedEvents() =>
      _guard(_remote.hostedEvents);

  @override
  Future<Either<Failure, Admission>> checkIn({
    required String eventId,
    required String code,
  }) => _guard(() => _remote.checkIn(eventId: eventId, code: code));
}
