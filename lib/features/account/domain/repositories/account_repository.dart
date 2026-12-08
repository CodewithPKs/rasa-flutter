import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';

import '../entities/deletion_check.dart';

abstract interface class AccountRepository {
  /// What stops deletion, and what would be lost.
  Future<Either<Failure, DeletionCheck>> checkDeletion();

  /// Deletes the account on the server, at once and for good.
  Future<Either<Failure, Unit>> deleteAccount();
}
