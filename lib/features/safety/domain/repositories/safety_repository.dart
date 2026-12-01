import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';

import '../entities/safety_entities.dart';

abstract interface class SafetyRepository {
  Future<Either<Failure, Unit>> report({
    required String targetUserId,
    required ReportReason reason,
    required ReportContext context,
    String details,
    String? contextId,
    bool alsoBlock,
  });

  Future<Either<Failure, Unit>> block(String userId);
  Future<Either<Failure, Unit>> unblock(String userId);
  Future<Either<Failure, List<BlockedUser>>> blocked();

  Future<Either<Failure, List<TrustedContact>>> trustedContacts();
  Future<Either<Failure, List<TrustedContact>>> saveTrustedContacts(
    List<TrustedContact> contacts,
  );

  /// The phone's position for an SOS; Right(null) when it can't be had.
  Future<Either<Failure, SosLocation?>> sosLocation();

  Future<Either<Failure, SosReceipt>> raiseSos({
    SosLocation? location,
    String context,
    String? contextId,
  });
}
