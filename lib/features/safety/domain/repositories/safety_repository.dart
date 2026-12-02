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

  Future<Either<Failure, PrivacySettings>> privacy();
  Future<Either<Failure, Unit>> setPrivacySwitch(
    PrivacySwitch which, {
    required bool on,
  });

  /// Reads the phone's contacts and hides me from those numbers (the server
  /// keeps only hashes); returns how many. [ContactsPermissionFailure] when
  /// the person declines access.
  Future<Either<Failure, int>> hideFromContacts();

  /// Stop hiding from contacts; returns 0.
  Future<Either<Failure, int>> stopHidingFromContacts();
}
