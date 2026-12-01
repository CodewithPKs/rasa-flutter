import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/usecases/usecase.dart';

import '../entities/verification_entities.dart';
import '../repositories/verification_repository.dart';

class GetVerification implements UseCase<Verification, NoParams> {
  const GetVerification(this._r);
  final VerificationRepository _r;
  @override
  Future<Either<Failure, Verification>> call(NoParams _) => _r.status();
}

class GetSelfieChallenge implements UseCase<SelfieChallenge, NoParams> {
  const GetSelfieChallenge(this._r);
  final VerificationRepository _r;
  @override
  Future<Either<Failure, SelfieChallenge>> call(NoParams _) => _r.challenge();
}

class SubmitSelfie implements UseCase<Verification, SelfieParams> {
  const SubmitSelfie(this._r);
  final VerificationRepository _r;
  @override
  Future<Either<Failure, Verification>> call(SelfieParams p) =>
      _r.submitSelfie(challengeId: p.challengeId, filePath: p.filePath);
}

class SelfieParams {
  const SelfieParams({required this.challengeId, required this.filePath});
  final String challengeId;
  final String filePath;
}

class SubmitIdDocument implements UseCase<Verification, IdParams> {
  const SubmitIdDocument(this._r);
  final VerificationRepository _r;
  @override
  Future<Either<Failure, Verification>> call(IdParams p) =>
      _r.submitId(docType: p.docType, last4: p.last4, filePath: p.filePath);
}

class IdParams {
  const IdParams({
    required this.docType,
    required this.last4,
    required this.filePath,
  });
  final IdDocType docType;
  final String last4;
  final String filePath;
}
