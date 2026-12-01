import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';

import '../entities/verification_entities.dart';

abstract interface class VerificationRepository {
  Future<Either<Failure, Verification>> status();
  Future<Either<Failure, SelfieChallenge>> challenge();
  Future<Either<Failure, Verification>> submitSelfie({
    required String challengeId,
    required String filePath,
  });
  Future<Either<Failure, Verification>> submitId({
    required IdDocType docType,
    required String last4,
    required String filePath,
  });
}
