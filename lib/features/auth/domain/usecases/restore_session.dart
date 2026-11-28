import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/usecases/usecase.dart';

import '../entities/auth_user.dart';
import '../repositories/auth_repository.dart';

class RestoreSession implements UseCase<AuthUser?, NoParams> {
  const RestoreSession(this._repository);

  final AuthRepository _repository;

  @override
  Future<Either<Failure, AuthUser?>> call(NoParams params) {
    return _repository.restoreSession();
  }
}
