import 'dart:async';

import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/features/notifications/domain/entities/push_message.dart';
import 'package:rasa/features/notifications/domain/repositories/push_repository.dart';

class FakePushRepository implements PushRepository {
  final StreamController<PushMessage> arriving = StreamController.broadcast();
  int enabled = 0;
  int disabled = 0;

  @override
  Future<Either<Failure, bool>> enable() async {
    enabled++;
    return const Right(true);
  }

  @override
  Stream<PushMessage> get messages => arriving.stream;

  @override
  Future<void> disable() async => disabled++;
}
