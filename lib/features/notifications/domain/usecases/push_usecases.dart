import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/usecases/usecase.dart';

import '../entities/push_message.dart';
import '../repositories/push_repository.dart';

class EnablePush implements UseCase<bool, NoParams> {
  const EnablePush(this._repository);
  final PushRepository _repository;
  @override
  Future<Either<Failure, bool>> call(NoParams params) => _repository.enable();
}

class WatchPush {
  const WatchPush(this._repository);
  final PushRepository _repository;
  Stream<PushMessage> call() => _repository.messages;
}

class DisablePush {
  const DisablePush(this._repository);
  final PushRepository _repository;
  Future<void> call() => _repository.disable();
}
