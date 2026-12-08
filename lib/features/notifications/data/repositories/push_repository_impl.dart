import 'dart:async';
import 'dart:developer';

import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/exceptions/api_exceptions.dart';
import 'package:rasa/core/app/failure.dart';

import '../../domain/entities/push_message.dart';
import '../../domain/repositories/push_repository.dart';
import '../datasources/device_push_source.dart';
import '../datasources/push_remote_data_source.dart';

class PushRepositoryImpl implements PushRepository {
  PushRepositoryImpl({
    required DevicePushSource device,
    required PushRemoteDataSource remote,
  }) : _device = device,
       _remote = remote;

  final DevicePushSource _device;
  final PushRemoteDataSource _remote;
  StreamSubscription<String>? _changes;

  @override
  Stream<PushMessage> get messages => _device.messages;

  @override
  Future<Either<Failure, bool>> enable() async {
    try {
      final token = await _device.token();
      if (token == null) return const Right(false);
      await _remote.register(token);
      await _changes?.cancel();
      _changes = _device.tokenChanges.listen(_registerQuietly);
      return const Right(true);
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          errorCode: e.code,
          message: e.detail ?? '',
          code: e.status,
        ),
      );
    } on ConnectionException {
      return Left(NetworkFailure());
    } catch (e) {
      // No Google services on this phone, for example.
      log('[push] off: $e');
      return const Right(false);
    }
  }

  Future<void> _registerQuietly(String token) async {
    try {
      await _remote.register(token);
    } catch (e) {
      log('[push] new token not registered: $e');
    }
  }

  @override
  Future<void> disable() async {
    await _changes?.cancel();
    _changes = null;
    try {
      await _device.forget();
    } catch (e) {
      // Tried again at the next start while signed out.
      log('[push] token not deleted: $e');
    }
  }
}
