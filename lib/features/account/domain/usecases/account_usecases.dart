import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/usecases/usecase.dart';

import '../entities/deletion_check.dart';
import '../repositories/account_repository.dart';

class CheckDeletion implements UseCase<DeletionCheck, NoParams> {
  const CheckDeletion(this._repository);
  final AccountRepository _repository;
  @override
  Future<Either<Failure, DeletionCheck>> call(NoParams params) =>
      _repository.checkDeletion();
}

class DeleteAccount implements UseCase<Unit, NoParams> {
  const DeleteAccount(this._repository);
  final AccountRepository _repository;
  @override
  Future<Either<Failure, Unit>> call(NoParams params) =>
      _repository.deleteAccount();
}
