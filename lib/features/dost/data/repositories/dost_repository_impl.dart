import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/exceptions/api_exceptions.dart';
import 'package:rasa/core/app/failure.dart';

import '../../domain/entities/dost_entities.dart';
import '../../domain/failures/dost_failures.dart';
import '../../domain/repositories/dost_repository.dart';
import '../datasources/dost_local_data_source.dart';
import '../datasources/dost_remote_data_source.dart';
import '../models/dost_models.dart';

class DostRepositoryImpl implements DostRepository {
  DostRepositoryImpl({
    required DostRemoteDataSource remote,
    required DostLocalDataSource local,
  }) : _remote = remote,
       _local = local;

  final DostRemoteDataSource _remote;
  final DostLocalDataSource _local;

  /// Dost's refusals are written for people (in the app language, with what
  /// to do next), so their failures carry the server's own words.
  Failure _failureFrom(ServerException e) {
    final detail = e.detail?.trim();
    final message = detail == null || detail.isEmpty ? null : detail;
    switch (e.code) {
      case 'DOST_LIMIT':
        return DostLimitFailure(message: message, code: e.status);
      case 'DOST_RESTING':
      case 'AI_BUSY':
      case 'AI_ERROR':
        return DostBusyFailure(message: message, code: e.status);
      case 'DOST_OFF':
        return DostOffFailure(message: message, code: e.status);
      default:
        return ServerFailure(
          errorCode: e.code,
          message: message ?? 'Something went wrong.',
          code: e.status,
        );
    }
  }

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() run) async {
    try {
      return Right(await run());
    } on ServerException catch (e) {
      return Left(_failureFrom(e));
    } on ConnectionException {
      return Left(NetworkFailure());
    }
  }

  @override
  Future<Either<Failure, DostStatus>> status() =>
      _guard(() async => (await _remote.status()).toEntity());

  @override
  Future<Either<Failure, DostReply>> send(
    String personaId,
    List<DostMessage> history,
    String text,
  ) => _guard(
    () async =>
        (await _remote.chat(dostChatBody(personaId, history, text))).toEntity(),
  );

  @override
  Future<Either<Failure, Unit>> report(
    String personaId,
    List<DostMessage> turns, {
    String? reason,
  }) => _guard(() async {
    await _remote.report(dostReportBody(personaId, turns, reason: reason));
    return unit;
  });

  @override
  Future<Either<Failure, List<DostMessage>>> loadChat(String personaId) async =>
      Right([for (final m in await _local.loadChat(personaId)) m.toEntity()]);

  @override
  Future<Either<Failure, Unit>> saveChat(
    String personaId,
    List<DostMessage> messages,
  ) async {
    await _local.saveChat(personaId, [
      for (final m in messages) DostMessageModel.fromEntity(m),
    ]);
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> clearChat(String personaId) async {
    await _local.clearChat(personaId);
    return const Right(unit);
  }

  @override
  Future<Either<Failure, bool>> consent() async => Right(_local.consent());

  @override
  Future<Either<Failure, Unit>> giveConsent() async {
    await _local.giveConsent();
    return const Right(unit);
  }
}
